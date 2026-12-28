---
title: "Croissant Snow"
date: 2026-12-28
description: "A GPS for skiing. I tap a lift and it shows me which pistes and lifts to take to get there, even without signal."
categories: ["Build"]
tags: ["Skiing", "Maps", "OpenStreetMap", "Offline"]
draft: false
---

I was skiing in the Portes du Soleil just before Christmas. It's a dozen linked resorts across France and Switzerland. The piste map shows every run, but not which ones to take to reach a given lift. One wrong turn and I can end up in the wrong valley.

My phone can guide me across any city, so I wanted the same thing on skis. I built a first version with Claude on the evening of the 23rd and skied with it the next day.

<img src="/images/croissant-snow/morzine-to-les-crosets.webp" alt="Croissant Snow on a phone: the winter map around Morzine, then a route from Morzine to Les Crosets in Switzerland" width="1620" height="1560" loading="lazy" style="filter: none">

## What it does

I tap a lift on the map, or search for it. The app traces the way there from where I'm standing, piste by piste and lift by lift, with a rough time.

- **It gives me a choice.** When several pistes lead down to the next lift, it lists up to four, by colour and name. I like black runs, so I want to see them.
- **It works without signal.** The routes and the whole map are saved on the phone at the first visit, about 6 MB per ski area.
- **It follows me.** If I leave the route, it finds a new one.
- **My position stays on my phone.** There is no server to send it to.

It covers about 350 lifts in two areas: the Portes du Soleil and Les 3 Vallées. On the slopes, the GPS picks the right one.

## How it works

The pistes and lifts come from [OpenStreetMap](https://www.openstreetmap.org), the map anyone can edit. A script turns them into a network of one-way streets: pistes go down, lifts go up. It uses elevation data to check which way is down.

Then it's the same maths as a car GPS: find the fastest path. Each lift gets a speed and a waiting time, for example three minutes for a chairlift. All of it runs on the phone, in a web page.

I drew the winter background from French and Swiss relief data, aerial photos and forests, so it looks like the printed piste map.

## What the slopes taught me

**The GPS can be wrong.** On the first day, my iPhone placed me 4 km away. Now the dot turns grey when the position is old or vague, and the app says why.

**3D was a bad idea.** I tried a tilted 3D map. It looked great and was harder to use, so I went back to a flat one.

**Fewer buttons.** I don't want controls on screen that I don't need while skiing. The switch between ski areas now only shows when I'm away from the slopes.

## Caveats

- It doesn't know which lifts and pistes are closed.
- Times are estimates. It can't see the queue.
- Around one piste kilometre in six has no name in OpenStreetMap (one in nine in Les 3 Vallées). Those show up as "towards" the next lift.
- The app is in French.

Try it at [croissant-snow.netlify.app](https://croissant-snow.netlify.app). Open it once on wifi before you go up.

## Changelog

- **2026-12-28:** Published. Added Les 3 Vallées.
- **2026-12-26:** Winter map, fully offline. New name.
- **2026-12-24:** First day on the slopes, first GPS fixes.
- **2026-12-23:** First version.
