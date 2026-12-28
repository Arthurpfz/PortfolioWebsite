// Renders the Horizon rider's trip into src/assets/horizon/rider.webp (all frames) and rider.json (where each one goes).
// Only needed when the bike or its path changes: node scripts/horizon-rider/render.mjs  (macOS, Google Chrome, about 5 minutes)
import { spawn } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const here = import.meta.dirname, out = join(here, '../../src/assets/horizon');
const ZOOM = 1.62, CENTER = .63, ASPECT = 2.1, SCALE = .68, LENS = 900, CAMERA = .3; // picture height and middle in bike units; bike units per floor unit

/* ---- the path: out of the sun, towards the reader, a left turn, off to the right ---- */
const ease = (a, b, x) => (x = Math.max(0, Math.min(1, (x - a) / (b - a))), x * x * (3 - 2 * x));
const heading = t => -Math.PI / 2 + ease(4, 6.9, t) * Math.PI / 2, speed = t => 3.9 + 3.1 * Math.max(0, 6.3 - t) ** 1.75;
const T = 8.5, STEPS = 850, path = [];
for (let i = 0, X = 0, Z = 0; i <= STEPS; i++) {
  const t = i / STEPS * T, h = heading(t);
  path.push({ t, X, Z, h, lean: (heading(t + .01) - heading(t - .01)) / .02 * .34 });
  X += Math.cos(h) * speed(t) * T / STEPS; Z += Math.sin(h) * speed(t) * T / STEPS;
}
const end = { ...path.at(-1) };
for (const p of path) { p.X += 11.3 - end.X; p.Z += 7.6 - end.Z; p.yaw = -p.h - Math.atan2(p.X, p.Z); }
// a new frame whenever the bike has turned or grown enough to notice
const shots = [path[0]];
for (const p of path) {
  const q = shots.at(-1);
  if (Math.abs(p.yaw - q.yaw) / .055 + Math.abs(p.lean - q.lean) / .06 + Math.abs(Math.log(q.Z / p.Z)) / .16 >= 1 || p === path.at(-1)) shots.push(p);
}

/* ---- runs in the page ---- */
const page = () => {
  const cv = document.createElement('canvas'), gl = cv.getContext('webgl2', { preserveDrawingBuffer: true }), T = cv.width = cv.height = 48;
  window.init = source => {
    const prog = gl.createProgram();
    for (const [type, src] of [[gl.VERTEX_SHADER, '#version 300 es\nvoid main(){vec2 p=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(p*2.-1.,0,1);}'], [gl.FRAGMENT_SHADER, source]]) {
      const s = gl.createShader(type); gl.shaderSource(s, src); gl.compileShader(s);
      if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) throw Error(gl.getShaderInfoLog(s));
      gl.attachShader(prog, s);
    }
    gl.linkProgram(prog); gl.useProgram(prog); window.u = n => gl.getUniformLocation(prog, n);
  };
  const canvas = (w, h) => { const c = document.createElement('canvas'); c.width = w; c.height = h; return [c, c.getContext('2d', { willReadFrequently: true })]; };
  // small tiles, one sample per pixel, copied straight to memory: a long render never overloads the graphics chip
  const draw = (o, w, h, lights) => {
    const [c, g] = canvas(w, h), im = g.createImageData(w, h), px = new Uint8Array(T * T * 4);
    gl.viewport(0, 0, T, T); gl.uniform2f(u('uRes'), w, h); gl.uniform2f(u('uCenter'), 0, o.center); gl.uniform1i(u('uAA'), 1); gl.uniform1i(u('uEm'), lights);
    for (const [n, v] of [['uYaw', o.yaw], ['uPitch', .04], ['uZoom', o.zoom], ['uRoll', o.lean], ['uSpin', .698]]) gl.uniform1f(u(n), v);
    for (let y = 0; y < h; y += T) for (let x = 0; x < w; x += T) {
      gl.uniform2f(u('uOff'), x, y); gl.drawArrays(gl.TRIANGLES, 0, 3); gl.readPixels(0, 0, T, T, gl.RGBA, gl.UNSIGNED_BYTE, px);
      for (let v = 0; v < T && y + v < h; v++) for (let q = 0; q < T && x + q < w; q++) im.data.set(px.subarray((v * T + q) * 4, (v * T + q) * 4 + 4), ((h - 1 - y - v) * w + x + q) * 4);
    }
    g.putImageData(im, 0, 0); return c;
  };
  const fine = (o, m, lights) => { // drawn larger, then halved until it fits: smooth edges
    let c = draw(o, o.w * m, o.h * m, lights);
    for (; m > 1; m /= 2) { const [d, g] = canvas(o.w * m / 2, o.h * m / 2); g.imageSmoothingQuality = 'high'; g.drawImage(c, 0, 0, d.width, d.height); c = d; }
    return c;
  };
  window.shoot = o => {
    const m = o.h > 150 ? 2 : 4, [c, g] = canvas(o.w, o.h), [k, x] = canvas(o.w, o.h), [l, y] = canvas(o.w, o.h);
    g.drawImage(fine(o, m, 0), 0, 0);
    x.fillStyle = '#000'; x.fillRect(0, 0, o.w, o.h); x.drawImage(fine(o, m, 1), 0, 0);
    y.globalCompositeOperation = 'lighter';
    for (const [blur, a] of [[.006, .55], [.02, .6], [.055, .6]]) { y.filter = `blur(${o.h * blur}px)`; y.globalAlpha = a; y.drawImage(k, 0, 0); }
    // the glow lands around a light, not on it, so purple stays purple and green stays green
    const d = y.getImageData(0, 0, o.w, o.h), s = x.getImageData(0, 0, o.w, o.h).data, v = d.data;
    for (let n = 0; n < v.length; n += 4) { const top = Math.max(v[n], v[n + 1], v[n + 2], 1); v[n + 3] = top * (1 - Math.max(s[n], s[n + 1], s[n + 2]) / 255); for (let j = 0; j < 3; j++) v[n + j] *= 255 / top; }
    y.putImageData(d, 0, 0); g.drawImage(l, 0, 0);
    if (gl.isContextLost()) throw Error('graphics context lost');
    return c.toDataURL('image/png');
  };
  window.pack = async (pictures, rects, w, h) => {
    const [c, g] = canvas(w, h);
    for (let i = 0; i < pictures.length; i++) { const im = new Image(); im.src = pictures[i]; await im.decode(); g.drawImage(im, rects[i][0], rects[i][1]); }
    return c.toDataURL('image/webp', .65);
  };
};

/* ---- a headless Chrome, restarted every few frames ---- */
const wait = ms => new Promise(r => setTimeout(r, ms)), profile = mkdtempSync(join(tmpdir(), 'rider-'));
let chrome, ws, calls, id = 0;
const send = (method, params) => new Promise(r => { calls[++id] = r; ws.send(JSON.stringify({ id, method, params })); });
const run = async expression => {
  const r = await send('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true });
  if (r.exceptionDetails) throw Error(r.exceptionDetails.exception?.description);
  return r.result.value;
};
const stop = async () => { ws?.close(); if (chrome) { const gone = new Promise(r => chrome.once('exit', r)); chrome.kill(); await gone; } };
const start = async () => {
  await stop(); calls = {};
  chrome = spawn('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', ['--headless=new', '--remote-debugging-port=9399', `--user-data-dir=${profile}`, '--no-first-run', '--use-angle=metal', 'about:blank'], { stdio: 'ignore' });
  let tab;
  for (let i = 0; i < 60 && !tab; i++) { await wait(250); try { tab = (await (await fetch('http://127.0.0.1:9399/json')).json()).find(x => x.type === 'page'); } catch {} }
  ws = new WebSocket(tab.webSocketDebuggerUrl); await new Promise(r => { ws.onopen = r; });
  ws.onmessage = m => { const d = JSON.parse(m.data); calls[d.id]?.(d.result); };
  await run(`(${page})()`); await run(`init(${JSON.stringify(readFileSync(join(here, 'model.glsl'), 'utf8'))})`);
};

const pictures = [], rects = [], WIDTH = 2400;
let x = 0, y = 0, row = 0;
for (let i = 0, tries = 0; i < shots.length; i++) {
  if (i % 14 === 0 && !tries) await start();
  const s = shots[i], h = Math.max(12, Math.ceil(ZOOM * SCALE * LENS / s.Z * 2)), w = Math.ceil(h * ASPECT);
  try { pictures[i] = await run(`shoot(${JSON.stringify({ w, h, zoom: ZOOM, center: CENTER, yaw: s.yaw, lean: s.lean })})`); tries = 0; }
  catch (e) { if (++tries > 3) throw e; await start(); i--; continue; }
  if (x + w > WIDTH) { x = 0; y += row; row = 0; }
  rects.push([x, y, w, h]); x += w; row = Math.max(row, h);
}
const sheet = await run(`pack(${JSON.stringify(pictures)}, ${JSON.stringify(rects)}, ${WIDTH}, ${y + row})`);
writeFileSync(join(out, 'rider.webp'), Buffer.from(sheet.split(',')[1], 'base64'));
// per frame: time, sideways position and size on screen (times the lens), tail light (from the ground point, per size), place in the sheet
const round = (n, d) => +n.toFixed(d), rows = shots.map((s, i) => {
  const [lx, ly] = [-1.35, 1.08], up = ly * Math.cos(s.lean), side = -ly * Math.sin(s.lean), near = lx * Math.sin(s.yaw) + side * Math.cos(s.yaw), p = 7 / (7 - near) * SCALE;
  return [round(s.t, 2), round(s.X / s.Z, 4), round(1 / s.Z, 5), round(p * (lx * Math.cos(s.yaw) - side * Math.sin(s.yaw)), 2), round(-(CENTER * SCALE + (up - CENTER) * p), 2), ...rects[i]];
});
writeFileSync(join(out, 'rider.json'), JSON.stringify({ lens: LENS, camera: CAMERA, height: round(ZOOM * SCALE, 4), foot: round(.5 + CENTER / ZOOM, 4), frames: rows }) + '\n');
console.log(`${rows.length} frames, ${Math.round(sheet.length * .75 / 1024)} KB, sheet ${WIDTH}x${y + row}`);
await stop(); rmSync(profile, { recursive: true, force: true });
