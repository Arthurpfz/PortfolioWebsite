#version 300 es
// Horizon theme: the bike and rider as a 3D shape, drawn by render.mjs. Not shipped to the site.
precision highp float;
uniform vec2 uRes, uOff; uniform float uYaw, uPitch, uZoom, uRot, uRoll, uSpin; float gRot=0.; uniform vec2 uCenter; uniform int uAA, uEm;
out vec4 o;
const vec3 P=vec3(.6,.27,1.), G=vec3(.08,.94,.58);
#define rot(a) mat2(cos(a),-sin(a),sin(a),cos(a))
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float smin(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
float smax(float a,float b,float k){return -smin(-a,-b,k);}
float cap(vec3 p,vec3 a,vec3 b,float r){vec3 q=p-a,d=b-a;return length(q-d*clamp(dot(q,d)/dot(d,d),0.,1.))-r;}
float cone(vec3 p,vec3 a,vec3 b,float r1,float r2){vec3 q=p-a,d=b-a;float h=clamp(dot(q,d)/dot(d,d),0.,1.);return length(q-d*h)-mix(r1,r2,h);}
float box(vec3 p,vec3 b,float r){vec3 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.)-r;}
float cylZ(vec3 p,float r,float h,float e){vec2 d=vec2(length(p.xy)-r,abs(p.z)-h)+e;return min(max(d.x,d.y),0.)+length(max(d,0.))-e;}
float ell(vec3 p,vec3 r){float a=length(p/r),b=length(p/(r*r));return a*(a-1.)/b;}
float ext(float d,float z,float h,float e){vec2 w=vec2(d,abs(z)-h)+e;return min(max(w.x,w.y),0.)+length(max(w,0.))-e;}
// cylinder from a to b with a length coordinate, for springs, fins and hoses
vec2 rod(vec3 p,vec3 a,vec3 b){vec3 q=p-a,d=b-a;float L=length(d),h=dot(q,d)/L;return vec2(length(q-d/L*h),h-L*.5);}
float rodD(vec3 p,vec3 a,vec3 b,float r,float e){vec2 q=rod(p,a,b);vec2 d=vec2(q.x-r,abs(q.y)-length(b-a)*.5)+e;return min(max(d.x,d.y),0.)+length(max(d,0.))-e;}
#define POLY(N) float poly(vec2 p,vec2 v[N]){float d=dot(p-v[0],p-v[0]),s=1.;for(int i=0,j=N-1;i<N;j=i,i++){vec2 e=v[j]-v[i],w=p-v[i],b=w-e*clamp(dot(w,e)/dot(e,e),0.,1.);d=min(d,dot(b,b));bvec3 c=bvec3(p.y>=v[i].y,p.y<v[j].y,e.x*w.y>e.y*w.x);if(all(c)||all(not(c)))s=-s;}return s*sqrt(d);}
POLY(4) POLY(5) POLY(6) POLY(7) POLY(8)
void U(inout vec2 r,float d,float m){if(d<r.x)r=vec2(d,m);}

// materials: 0 rubber 1 gloss paint 2 steel 3 leather 4 visor 5 head light 6 tail light 7 light strip 8 dark cast metal
// 9 matte armour 10 dark cloth 11 scarf 12 white suit 13 white panel 14 denim 15 glass
float n3(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
  #define H3(a) fract(sin(dot(i+a,vec3(127.1,311.7,74.7)))*43758.5453)
  return mix(mix(mix(H3(vec3(0,0,0)),H3(vec3(1,0,0)),f.x),mix(H3(vec3(0,1,0)),H3(vec3(1,1,0)),f.x),f.y),mix(mix(H3(vec3(0,0,1)),H3(vec3(1,0,1)),f.x),mix(H3(vec3(0,1,1)),H3(vec3(1,1,1)),f.x),f.y),f.z);}
float folds(vec3 p,float a){return a*(abs(n3(p*vec3(9.,17.,11.))-.5)+.5*abs(n3(p*vec3(23.,31.,19.)+7.)-.5));}
void tyre(inout vec2 res,vec3 p,float R,float hw,float th,float kind){
  float r=length(p.xy),a=atan(p.y,p.x)+gRot,z=p.z,crown=(kind>1.5&&kind<2.5?3.2:1.25)*z*z;
  vec2 w=abs(vec2(r-(R-th)+crown,z))-vec2(th,hw)+min(th,hw)*.62;float t=length(max(w,0.))+min(max(w.x,w.y),0.)-min(th,hw)*.62;
  float top=smoothstep(R-th*.9,R-th*.4,r+crown),n=kind<.5?34.:kind<1.5?26.:kind<2.5?16.:20.,cell=kind<.5?hw/4.2:kind<1.5?hw/2.6:hw*4.;
  float row=z/cell,u=a/6.28318*n+(kind>1.5?abs(z)/hw*.8:.5*mod(floor(row+.5),2.));
  vec2 g=abs(fract(vec2(u,row+.5))-.5);float gr=kind>1.5?smoothstep(.36,.44,g.x):smoothstep(kind<.5?.36:.28,kind<.5?.45:.38,max(g.x,g.y));
  t+=(kind<.5?.014:kind<1.5?.02:kind<2.5?.005:.024)*gr*top;
  t+=.002*smoothstep(.3,.5,abs(fract((R-r)*75.)-.5))*step(r,R-th*.75);
  U(res,t*.75,0.);
}
float body(vec3 p,vec3 hip,vec3 neck,vec3 sh,vec3 el,vec3 ha,vec3 kn,vec3 an,float puff){
  // one straight line up the back; the front narrows from chest to throat, and the shoulders run into the arms
  vec3 q=p*vec3(1.,1.,.68),d=normalize(neck-hip),che=mix(hip,neck,.76);
  float b=smin(cone(q,hip,che,.086,.1),cone(q,che,neck+d*.03+vec3(-d.y,d.x,0.)*.047,.1,.053),.02)/1.12;
  b=smin(b,cone(p,che+vec3(.035,-.05,.05),sh,.055,.056),.06);
  float arm=smin(cone(p,sh,el,.06,.047),cone(p,el,ha,.051,.036),.02);
  float leg=smin(cone(p,vec3(hip.xy+vec2(.012,-.014),.085),kn,.086,.066),cone(p,kn,an,.067,.046),.022);
  return smin(smin(b,arm,.075),leg,.04)-puff;
}
void glove(inout vec2 r,vec3 p,vec3 el,vec3 ha,vec3 bar,float m){
  vec3 d=normalize(ha-el);float g=cone(p,ha-d*.05,ha+d*.012,.047,.041);float palm=ell(p-ha-d*.05,vec3(.05,.036,.042));
  for(int i=0;i<4;i++){vec3 c=ha+d*.075+vec3(.01,.006,-.034+.022*float(i));palm=smin(palm,cap(p,c+vec3(-.02,.018,0.),c+vec3(.012,-.022,0.),.0125),.008);}
  U(r,smin(g,palm,.02),m);U(r,cone(p,ha-d*.062,ha-d*.05,.051,.051),8.);
}
void boot(inout vec2 r,vec3 p,vec3 kn,vec3 an,float tilt,float m){
  vec3 q=p-an;q.xy*=rot(tilt);float b=cap(q,vec3(0.,.12,0.),vec3(-.005,.0,0.),.056);b=smin(b,cone(q,vec3(-.012,-.035,0.),vec3(.135,-.05,.008),.047,.036),.04);b=max(b,-(q.y+.078));
  b+=.003*smoothstep(.006,0.,abs(q.y-.03))+.003*smoothstep(.006,0.,abs(q.y-.075));U(r,b,m);
  U(r,box(q-vec3(.052,-.083,.004),vec3(.118,.011,.043),.009)+.003*step(.5,fract(q.x*30.)),0.);U(r,box(q-vec3(.0,.052,.056),vec3(.03,.008,.008),.003),2.);
}
void twin(inout vec2 r,vec3 p,vec3 c,float s,float tilt){ // V-twin engine with fins, covers and bolts
  p=(p-c)/s;vec2 e=vec2(1e3,0.);float b=box(p-vec3(.02,0.,0.),vec3(.18,.08,.1),.03);b=smin(b,cylZ(p-vec3(-.07,.01,0.),.09,.125,.012),.02);b=smin(b,cylZ(p-vec3(.11,0.,0.),.068,.12,.012),.02);U(e,b,8.);
  U(e,cylZ(p-vec3(-.07,.01,.13),.064,.01,.004),2.);U(e,cylZ(p-vec3(.11,0.,.123),.044,.009,.004),2.);
  for(int i=0;i<6;i++){float a=float(i)*1.0472;U(e,cylZ(p-vec3(-.07+.055*cos(a),.01+.055*sin(a),.141),.007,.004,.001),8.);}
  for(int i=0;i<2;i++){vec3 q=p-(i==0?vec3(-.09,.15,0.):vec3(.12,.14,0.));q.xy*=rot(i==0?-tilt:tilt);float f=box(q,vec3(.062,.09,.09),.014);f=max(f,-max(abs(mod(q.y,.021)-.0105)-.0045,-box(q,vec3(.046,.11,.072),.01)));U(e,f*.85,2.);U(e,box(q-vec3(0.,.1,0.),vec3(.066,.022,.092),.01),8.);U(e,cylZ(q-vec3(0.,.1,.092),.014,.008,.003),2.);}
  e.x*=s;U(r,e.x,e.y);
}


// 16 gloss paint, main colour 17 gloss black 18 seat leather
// bevelled armour panel cut from a side outline
float pan(float d2,float z,float hz,float ch,float e){float d=ext(d2,z,hz,e);d=smax(d,(d2+abs(z)-hz+ch)*.7071,.012);return smax(d,(d2*.3+abs(z)-hz+ch*.25)*.957,.02);}
float lineAt(vec2 p,vec2 a,vec2 b){vec2 q=p-a,d=b-a;return length(q-d*clamp(dot(q,d)/dot(d,d),0.,1.));}
// covered wheel: slick tyre, broad light ring, swirling turbine disc
void neon(inout vec2 r,vec3 p,float R,float hw,float kind,float ringW){
  float l=length(p.xy);if(max(l-R,abs(p.z)-hw)>.15){U(r,max(l-R,abs(p.z)-hw)-.05,0.);return;}
  float a=atan(p.y,p.x)+gRot,z=abs(p.z);tyre(r,p,R,hw,.115,kind);
  float R2=R-.15;U(r,max(abs(l-R2)-ringW,abs(z-hw-.002)-.012)-.002,7.);U(r,max(abs(l-R2+ringW+.012)-.008,abs(z-hw*.95)-.018)-.002,8.);
  float sw=fract(a/6.28318*9.+l*5.);U(r,max(l-(R2-ringW-.01),z-(hw*.52+.05*sw*smoothstep(.03,.12,l)))*.55,17.);
  U(r,cylZ(p,.06,hw*.92,.012),8.);U(r,length(vec2(l-.045,z-hw*.93))-.007,7.);
}

// the bike and its rider; x forward, y up, mirrored in z; wheels stand on y = 0
const vec3 BC=vec3(0.,.63,0.),BH=vec3(1.56,.67,.44);
vec2 map(vec3 s){
  vec3 p=vec3(s.xy,abs(s.z));float z=p.z;vec2 r=vec2(1e3,0.),FW=vec2(1.03,.45),RW=vec2(-1.03,.47);
  neon(r,p-vec3(FW,0.),.45,.175,2.,.024);neon(r,p-vec3(RW,0.),.47,.215,2.,.026);
  float fA=-(length(p.xy-FW)-.485),rA=-(length(p.xy-RW)-.51);
  // front cowl: tall wedge ending in a beak over the wheel
  float hz=.225-.17*clamp(p.x-.5,0.,1.)-.10*clamp(p.y-.72,0.,1.);
  float d2=poly(p.xy,vec2[8](vec2(.2,.27),vec2(.12,.62),vec2(.25,.96),vec2(.44,1.035),vec2(.84,1.0),vec2(1.3,.93),vec2(.85,.7),vec2(.56,.24)));
  float c=smax(pan(d2,z,hz,.055,.012),fA,.012);
  float gr=min(abs(lineAt(p.xy,vec2(.17,.66),vec2(.62,.62))),abs(lineAt(p.xy,vec2(.62,.62),vec2(.76,1.0))));c+=.007*smoothstep(.007,0.,gr);
  c=smax(c,-(pan(poly(p.xy,vec2[4](vec2(.1,.8),vec2(.1,1.1),vec2(.36,1.1),vec2(.36,.9))),z,.15,.02,.01)),.01); // cockpit
  // stickers: bolt, stripes
  float bolt=poly(p.xy-vec2(.36,.755),vec2[6](vec2(-.12,.055),vec2(.03,.065),vec2(.012,.018),vec2(.13,.03),vec2(-.04,-.075),vec2(-.012,-.012)));
  float str=abs(fract((p.x+p.y*.55-.62)*9.)-.5);bool strI=p.x+p.y*.55>.93&&p.x+p.y*.55<1.15&&p.y<.94;
  U(r,c,z>.05&&bolt<0.?19.:(strI&&str<.24&&z>.03)?13.:16.);
  // head light: one wide slit under the beak, plus a round lamp each side
  U(r,box(p-vec3(1.25,.921,0.),vec3(.035,.012,.07),.006),5.);
  // screen
  float sc=poly(p.xy,vec2[5](vec2(.41,1.2),vec2(.47,1.2),vec2(1.1,.965),vec2(.7,1.),vec2(.47,1.01)));vec3 q;
  U(r,max(pan(sc,z,.17-.2*clamp(p.y-1.,0.,.3),.06,.01),-pan(sc+.012,z,.155-.2*clamp(p.y-1.,0.,.3),.05,.01)),15.);U(r,pan(poly(p.xy,vec2[4](vec2(.395,1.207),vec2(.41,1.215),vec2(.48,1.01),vec2(.46,1.))),z,.172-.2*clamp(p.y-1.,0.,.3),.05,.003),19.);
  // belly and three engine pods with light between them
  d2=poly(p.xy,vec2[6](vec2(-.62,.13),vec2(-.7,.3),vec2(-.42,.44),vec2(.3,.44),vec2(.62,.3),vec2(.55,.12)));U(r,smax(smax(pan(d2,z,.2,.04,.01),fA,.01),rA,.01),17.);
  for(int i=0;i<3;i++){vec3 o=p-vec3(-.33+.27*float(i),.26,0.);o.x+=o.y*.45;U(r,pan(max(abs(o.x)-.118,abs(o.y)-.098)-.0,z,.265,.035,.02),16.);U(r,box(o-vec3(0.,.02,.262),vec3(.07,.012,.008),.004),17.);U(r,box(o-vec3(0.,-.02,.262),vec3(.07,.012,.008),.004),17.);}
  U(r,box(p-vec3(-.06,.26,0.),vec3(.36,.07,.212),.01),7.);
  // hub arms
  d2=poly(p.xy,vec2[7](vec2(.44,.21),vec2(.47,.47),vec2(.76,.61),vec2(1.06,.565),vec2(1.17,.45),vec2(1.06,.335),vec2(.72,.18)));c=pan(d2,z-.215,.032,.022,.01);c+=.005*smoothstep(.006,0.,abs(p.x-.76+.35*(p.y-.35)));U(r,c,16.);
  U(r,cylZ(p-vec3(FW,.247),.062,.016,.006),2.);U(r,length(vec2(length(p.xy-FW)-.045,z-.262))-.007,7.);U(r,cylZ(p-vec3(.6,.4,.245),.04,.016,.005),8.);U(r,cylZ(p-vec3(.6,.4,.257),.029,.01,.003),5.);
  d2=poly(p.xy,vec2[7](vec2(-.4,.21),vec2(-.46,.48),vec2(-.76,.64),vec2(-1.07,.6),vec2(-1.19,.47),vec2(-1.07,.345),vec2(-.7,.18)));c=pan(d2,z-.255,.034,.022,.01);c+=.005*smoothstep(.006,0.,abs(p.x+.76-.35*(p.y-.35)))+.005*smoothstep(.006,0.,abs(p.x+.62-.35*(p.y-.35)));vec2 m=p.xy-vec2(-.87,.475);U(r,c,max(length(m)-.058,-(length(m-vec2(.02,.024))-.045))<0.?19.:16.); // a crescent, or a croissant
  U(r,cylZ(p-vec3(RW,.29),.07,.016,.006),2.);U(r,length(vec2(length(p.xy-RW)-.05,z-.305))-.007,7.);
  // bucket seat in quilted leather, tail behind it
  float se=poly(p.xy,vec2[7](vec2(.14,.44),vec2(.14,.54),vec2(-.12,.5),vec2(-.38,.52),vec2(-.6,.9),vec2(-.7,.9),vec2(-.56,.38)));c=pan(se,z,.165,.05,.02);c+=.009*smoothstep(.012,0.,min(abs(fract((p.x-p.y*.6)*6.5)-.5)/6.5,abs(z-.055)));U(r,c*.9,18.);
  d2=poly(p.xy,vec2[8](vec2(-.5,.36),vec2(-.6,.88),vec2(-.68,.99),vec2(-.9,1.02),vec2(-1.36,1.1),vec2(-1.35,1.05),vec2(-1.05,.95),vec2(-.68,.36)));hz=.2-.12*clamp(-p.x-.8,0.,1.);c=smax(pan(d2,z,hz,.05,.012),rA,.012);c+=.007*smoothstep(.007,0.,abs(lineAt(p.xy,vec2(-.66,.86),vec2(-1.3,1.065))));
  U(r,c,(abs(p.x+.97+.5*(p.y-1.))<.022||abs(p.x+1.04+.5*(p.y-1.))<.011)?13.:16.);
  U(r,box(p-vec3(-1.35,1.078,.0),vec3(.014,.014,.1),.004),6.);
  for(int i=0;i<2;i++){vec3 o=vec3(0.,-.075*float(i),0.);U(r,rodD(p,vec3(-.48,.67,.235)+o,vec3(-.83,.8,.275)+o,.033,.007),2.);U(r,max(rod(p,vec3(-.77,.778,.268)+o,vec3(-.838,.803,.276)+o).x-.024,abs(p.x+.832)-.007),7.);}
  // rider: sleek suit with lines of light, one straight line from hip to helmet
  vec3 hip=vec3(-.34,.675,0.),nk=vec3(.1,.985,0.),sh=vec3(.05,.9,.165),el=vec3(.145,.72,.285),ha=vec3(.32,.905,.225),kn=vec3(.06,.625,.285),an=vec3(-.13,.315,.32);
  U(r,cap(p,vec3(.4,.92,.1),vec3(.3,.91,.31),.014),8.);U(r,cap(p,vec3(-.1,.21,.2),vec3(-.1,.21,.37),.013),2.);
  float b=body(p,hip,nk,sh,el,ha,kn,an,-.003);
  b+=folds(p*.8,.001);U(r,b*.9,3.);
  U(r,cap(p,hip+vec3(0.,.045,.155),hip+(nk-hip)*.8+vec3(-.02,.02,.15),.0075),20.);
  U(r,cap(p,mix(sh,el,.25)+vec3(-.01,.012,.058),mix(sh,el,.5)+vec3(-.012,.012,.056),.0075),19.);U(r,cap(p,mix(sh,el,.5)+vec3(-.012,.012,.056),el+vec3(-.02,.0,.047),.0075),19.);U(r,cap(p,el+vec3(-.02,.0,.047),el+vec3(.03,-.02,.047),.007),19.);U(r,cap(p,el+vec3(.03,-.02,.047),ha+vec3(-.05,-.05,.04),.007),19.);
  U(r,cap(p,hip+vec3(0.,.045,.155),kn+vec3(.0,.035,.058),.0075),20.);U(r,cap(p,kn+vec3(.0,.035,.058),kn+vec3(.02,-.045,.058),.0075),20.);U(r,cap(p,kn+vec3(.02,-.045,.058),an+vec3(.055,.07,.04),.007),20.);
  glove(r,p,el,ha,vec3(0),3.);boot(r,p,kn,an,-.15,3.);
  q=p-vec3(.205,1.06,0.);q.xy*=rot(.04);float h=ell(q,vec3(.14,.12,.106));h=smin(h,ell(q-vec3(.075,-.06,0.),vec3(.08,.045,.066)),.045);h=smax(h,-(q.y+.1),.03);
  float vz=max(abs(q.y-.002+.1*q.x)-.045+.14*max(.05-q.x,0.),-(q.x+.02));float hs=h+.005*smoothstep(.007,0.,abs(vz));U(r,hs,vz<0.?4.:(abs(abs(vz)-.012)<.0045&&q.x<.13?19.:17.));
  return r;
}
vec3 nor(vec3 p){vec2 e=vec2(.0007,-.0007);return normalize(e.xyy*map(p+e.xyy).x+e.yyx*map(p+e.yyx).x+e.yxy*map(p+e.yxy).x+e.xxx*map(p+e.xxx).x);}
// what the bike reflects: dark sky, purple glow on the left, green on the right, soft strip lights above
vec3 env(vec3 d,float ro){
  float s=mix(.03,.4,ro),lr=smoothstep(-.7,.7,d.x);
  vec3 c=vec3(.012,.008,.03)+mix(P,G,lr)*.22*exp(-abs(d.y)/(.1+ro*.5));
  c+=mix(P,G,lr)*1.5*smoothstep(s+.03,.0,abs(d.y-.01))*mix(1.,.35,ro);
  float strip=smoothstep(.16+s,.05,abs(d.y-.62))*smoothstep(.95,.5,abs(d.x))*(.55+.45*smoothstep(-.2,.2,sin(d.x*16.)*(1.-ro)));
  c+=mix(vec3(.78,.66,1.),vec3(.7,1.,.9),lr)*strip*1.15*mix(1.,.45,ro);
  if(d.y<0.)c+=mix(P,G,lr)*.06;
  return c;
}
float ao(vec3 p,vec3 n){float a=0.,w=1.;for(int i=1;i<6;i++){float h=.012*float(i*i)*.5+.004;a+=(h-map(p+n*h).x)*w;w*=.72;}return clamp(1.-3.2*a,0.,1.);}
float shadow(vec3 p,vec3 d){float t=.02,s=1.;for(int i=0;i<28;i++){float h=map(p+d*t).x;s=min(s,9.*h/t);t+=clamp(h,.012,.08);if(s<.01||t>1.1)break;}return clamp(s,0.,1.);}
vec3 light(vec3 p,vec3 n,vec3 v,vec3 l,vec3 c,vec3 alb,vec3 f0,float ro){float nl=max(dot(n,l),0.);vec3 h=normalize(l+v);float a=ro*ro,nh=max(dot(n,h),0.),d=nh*nh*(a*a-1.)+1.,D=a*a/(3.14*d*d);vec3 F=f0+(1.-f0)*pow(1.-max(dot(h,v),0.),5.);return (alb+min(D*F*.3,vec3(4.)))*c*nl;}
vec4 shade(vec2 uv){
  vec3 ta=vec3(uCenter.x,uCenter.y,0.),cd=vec3(sin(uYaw)*cos(uPitch),sin(uPitch),cos(uYaw)*cos(uPitch)),ro=ta+cd*7.;
  vec3 f=-cd,rt=normalize(cross(f,vec3(0,1,0))),up=cross(rt,f);vec3 rd=normalize(f*7.+(uv.x*rt+uv.y*up)*uZoom);ro.yz*=rot(uRoll);rd.yz*=rot(uRoll);
  vec3 bc=BC,bh=BH,iv=1./rd,b1=(bc-bh-ro)*iv,b2=(bc+bh-ro)*iv,mn=min(b1,b2),mx=max(b1,b2);float t=max(mn.x,max(mn.y,mn.z)),te=min(mx.x,min(mx.y,mx.z));if(t>te)return vec4(0.);vec2 h;bool hit=false;for(int i=0;i<160;i++){h=map(ro+rd*t);if(h.x<.0006){hit=true;break;}t+=h.x*.78;if(t>te)break;}
  if(!hit)return vec4(0.);
  vec3 p=ro+rd*t,n=nor(p),v=-rd;float m=h.y;
  vec3 alb=vec3(.03),f0=vec3(.04),em=vec3(0.);float rough=.5;float lr=smoothstep(-.9,.9,p.x);vec3 pg=mix(P,G,lr);
  float cx=clamp((map(p-n*.014).x+.014)*70.,0.,1.); // sharp outer edges catch the light and show bare metal
  float grit=n3(p*60.);
  if(m<.5){alb=vec3(.016,.013,.022);rough=.68;}
  else if(m<1.5){alb=vec3(.02,.008,.05);f0=vec3(.09,.07,.15);rough=.16;}
  else if(m<2.5){alb=vec3(.04,.036,.055);f0=vec3(.5,.47,.58);rough=.27+.03*grit;}
  else if(m<3.5){alb=vec3(.017,.012,.022);f0=vec3(.05);rough=.42+.12*grit;}
  else if(m<4.5){alb=vec3(0.,.03,.02);f0=vec3(.22,.5,.4);rough=.06;em=vec3(.004,.8,.32)*.35;}
  else if(m<5.5){float lens=pow(max(dot(n,v),0.),4.);em=mix(G*.35,vec3(.85,1.,.95)*2.2,lens)*(.75+.25*sin(p.y*260.));f0=vec3(.2);rough=.08;}
  else if(m<6.5)em=vec3(.45,.09,1.)*1.8;
  else if(m<7.5)em=mix(vec3(.3,.04,1.),vec3(.004,.9,.2),smoothstep(-.12,.12,p.x))*1.7;
  else if(m<8.5){alb=vec3(.02,.017,.028);f0=vec3(.17,.15,.21);rough=.42+.12*grit;}
  else if(m<9.5){float w=smoothstep(.55,1.,cx)*(.5+.5*grit);alb=mix(vec3(.016,.012,.026),vec3(.06,.055,.08),w);f0=mix(vec3(.06,.05,.085),vec3(.42,.4,.5),w);rough=mix(.5,.32,w)+.08*grit;}
  else if(m<10.5){alb=vec3(.02,.013,.034);f0=vec3(.03);rough=.8;}
  else if(m<11.5){vec3 e=mix(P,G,smoothstep(-.95,-.05,p.x));alb=e*e*.42;em=e*e*.11;f0=vec3(.03);rough=.8;}
  else if(m<12.5){alb=vec3(.2,.185,.25);f0=vec3(.04);rough=.75;}
  else if(m<13.5){alb=vec3(.19,.175,.24);f0=vec3(.07);rough=.28;}
  else if(m<14.5){alb=vec3(.035,.03,.075);f0=vec3(.03);rough=.85;}
  else if(m<15.5){alb=vec3(.02,.01,.04);f0=vec3(.12,.12,.22);rough=.04;}
  else if(m<16.5){alb=vec3(.2,.03,.62);f0=vec3(.07);rough=.13;}
  else if(m<17.5){alb=vec3(.012,.008,.022);f0=vec3(.1,.085,.14);rough=.14;}
  else if(m<18.5){alb=vec3(.05,.012,.085);f0=vec3(.05);rough=.4;}
  else if(m<19.5)em=vec3(.004,.9,.2)*1.5;
  else em=vec3(.34,.04,1.)*1.6;
  if(uEm==1){em*=m>4.5||m<3.5?1.:.35;return vec4(pow(em/(1.+em*.25),vec3(1./1.95)),1.);}
  float A=ao(p,n);
  vec3 K=normalize(vec3(-.25,.85,.65)),L1=normalize(vec3(-.72,.55,-.42)),L2=normalize(vec3(.75,.5,-.42));
  vec3 c=light(p,n,v,K,(m>15.5&&m<16.5?vec3(1.,.9,1.)*1.9:vec3(.8,.7,1.)*1.35),alb,f0,rough)*shadow(p,K);
  c+=light(p,n,v,L1,P*P*vec3(14.,14.,12.),alb,f0,rough)*mix(shadow(p,L1),1.,.15);
  c+=light(p,n,v,L2,G*vec3(4.,8.,7.),alb,f0,rough)*mix(shadow(p,L2),1.,.15);
  vec3 R=reflect(rd,n);float fr=pow(1.-max(dot(n,v),0.),5.);
  c+=env(R,rough)*(f0+(1.-f0)*fr*(1.-rough*.7))*A*1.5;
  c+=alb*(.35+.5*max(-n.y,0.))*pg*1.3*A;
  c+=pg*pg*.9*pow(1.-max(dot(n,v),0.),3.5)*A*(1.-.5*rough); // edge light, keeps the shape readable on a dark sky
  c=c*mix(.55,1.,A)+em;
  c=c/(1.+c*.25);c=pow(c,vec3(1./1.95));c=mix(c,c*c*(3.-2.*c),.35);
  return vec4(c,1.);
}
void main(){vec4 s=vec4(0.);for(int i=0;i<uAA;i++)for(int j=0;j<uAA;j++){gRot=uRot+uSpin*(float(i*uAA+j)+hash(gl_FragCoord.xy+uOff))/float(uAA*uAA);vec2 px=gl_FragCoord.xy+uOff+(vec2(i,j)+.5)/float(uAA)-.5;s+=shade((px-.5*uRes)/uRes.y);}s/=float(uAA*uAA);o=s;}
