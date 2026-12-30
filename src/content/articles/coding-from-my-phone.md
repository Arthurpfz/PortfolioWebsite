---
title: "Coding from my phone"
date: 2026-12-30
description: "How I build and fix my side projects from my phone, with Claude Code and Codex running on my own server."
categories: ["Build"]
tags: ["Claude Code", "Codex", "Agents", "Self-hosting"]
draft: false
---

Two days before Christmas I was in Châtel for skiing, and I wanted a GPS for the pistes. So I sent this from my phone (translated from French):

> I'm in Châtel. Build me an app that helps me find my way around the Portes du Soleil: a GPS on the resort map. I want to put a point on a lift and have the app draw the route, with all the pistes and lifts I need to take to get there.
>
> Keep the code simple. Ask me if you want to add another feature. Web app.

Eleven minutes later I had a link. The next day I skied with it. That app is now [Croissant Snow](/archive/croissant-snow/).

I'm a product manager, not a developer. Claude writes the code. My part is knowing what I want, trying it, and saying what's wrong with it.

## Why my own server

My projects lived on my laptop, and so did everything Claude had learned about them. With the laptop closed, I couldn't build much.

Since September, Claude Code also runs on a small server I rent, day and night. I open the Claude app on my phone, start a session, and the work happens on the server. I can lock my phone and read the result later.

```
 Claude app        ChatGPT app
  (phone)            (phone)
     │                  │
     ▼                  ▼
 Claude Code ─calls─▶ Codex
     └──── my server ───┘
              ↕
    same notes and rules
              ↕
     ┌──── my laptop ───┐
 Claude Code ─calls─▶ Codex
              │
              ▼
    GitHub → live website
```

## One memory, two machines

The notes matter more than the server. They say how I like to work, how each project runs, and what broke last time. They are plain text files, copied between the server and my laptop in about ten seconds.

When I correct Claude on my phone, it knows on the laptop too. The code itself goes through GitHub, so nothing should stay stuck on one machine.

## A second AI, same notes

I didn't want to depend on one company, so Codex (OpenAI's version of Claude Code) runs on the same server. I reach it from the ChatGPT app.

Both read the same notes and rules. If Claude is down or I hit my limit, I can open Codex and carry on with the same projects.

**I can also call Codex from Claude.** It works in the Claude app on my phone and in Claude Code on my laptop. I name the model and the task, like "use gpt-6-luna to list the 3 most confusing start screen things". Claude starts Codex, waits, and brings back the answer.

That session also shows up in the ChatGPT app, so I can open it and carry on there. I still prefer Claude Code, so it stays in the lead.

## What I use it for

- **Building.** Croissant Snow, from the first message to the GPS fixes on my first day skiing with it.
- **Small additions.** Before a week of travel, I wanted to tell my [triathlon coach bot](/archive/the-coach-that-watches-the-data/) "outdoor runs only, no bike, no pool". It got a new command for that. My last instruction was "merge ?".
- **Fixing.** Something looks off, I send a screenshot, and Claude looks for the cause.
- **Thinking.** I paste a link and ask if there's anything in it for my projects. Often there isn't.

## Letting an AI loose on a server

At some point I asked Claude, from my phone, if our setup was safe. These limits are in place:

- Some commands are blocked, like wiping the disk. So is the code from my day job.
- The important data is backed up, and I get a Telegram message when a job fails.
- If Claude itself is down, I can restart it from Telegram. That's a separate bot with a fixed list of commands.
- Codex has the same blocks, and it can't read Claude's login.

It isn't bulletproof. Claude can still break things there, which is why the backups matter.

## Caveats

- It takes some server setup before the first session.
- Adding things is now very easy. Doing less takes more prompts.

## Changelog

- **2026-12-30:** Published. Old sessions are searchable.
- **2026-12-29:** Codex on the server too. The server updates itself every week.
- **2026-09-27:** Set up.
