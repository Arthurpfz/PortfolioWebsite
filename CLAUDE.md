# Portfolio Website — arthurpfz.com

## Overview
Personal portfolio for Arthur Pfalzgraf. Deployed on Netlify via GitHub (Arthurpfz/PortfolioWebsite). Push to `master` triggers auto-deploy.

## Tech Stack
- **Astro 6** static site generator with file-based routing
- **Tailwind CSS v4** via `@tailwindcss/vite` plugin
- **Content Collections** for articles and feed items
- Hosted on **Netlify**, domain: arthurpfz.com

## Design System — Nous Research Aesthetic
Single source of truth: `src/styles/design-tokens.css`

- **Primary color:** `#1B3A5C` (deep navy)
- **Background:** `#F0F2F5`
- **Body font:** Inter, self-hosted via `@fontsource/inter` (imported in `BaseLayout.astro`)
- **Nav font:** Inter, 11px, uppercase, bold, 0.18em tracking
- **Mono font:** Courier New, 10px (metadata, dates)
- **Muted text:** `--color-muted` for small meta text, never opacity below ~0.75 on text (WCAG AA contrast)
- **Focus:** one sitewide `:focus-visible` dashed ring in `design-tokens.css`
- **Borders:** Always `1px dashed` — never solid
- **No automatic dark mode** — light by default; other looks are opt-in themes (below). The `color-scheme` tag in `BaseLayout.astro` says `light dark` only so that Safari's Adaptive Dark Mode (27.3+) leaves the colours alone; without it, iPhones in dark mode show navy text on dark grey
- **No shadows** — flat design

Use CSS variables (`--border`, `--color-primary`, `--color-accent`, `--font-mono`, `--space-*`, `--text-meta`) everywhere — never hardcode values in page styles.

### Themes
The "Click" button in the nav cycles themes by setting `data-theme` on `<html>`; the choice is saved in `localStorage` (`theme`) and applied before paint by a one-line script in `BaseLayout.astro` (disclosed on `/privacy`). The new theme spreads from the button in a 0.6s circle (View Transitions API, in `Navigation.astro`), so themes must switch at once: no CSS fades of their own. Older browsers and reduced motion switch instantly.

- **Night Archer** (`archer`): starry black `#05060D`, star-white text, electric-blue dashed lines, gold accent. The background canvas switches from dunes to a procedural starfield (`uTheme` in `DuneBackground.astro`). Arthur's archer (`src/assets/night/`, a cut-out of his own artwork) stands in the left margin via `NightFigures.astro`: one small WebGL canvas, where a shader makes hair, cloth and smoke flow and the bow glow, steered by a motion map (`archer-mask.webp`: R = free to move, G = glow, B = rising smoke). She draws her bow and looses an arrow of light across the page every 9s; her arm, string and bow positions are pixel coordinates in that shader. Nothing downloads or runs until the theme is on.
- **Pile** (`pile`): paper `#F6F5F1`, ink text, mint accent; the dunes fade out. `ThemePile.astro` turns every build (`src/data/builds.ts`, shared with `/builds`) and book summary into a pill that falls down the page and piles up on the footer line, under "Built & read" (Matter.js, loaded only when the theme is on and the pills drop). First time (theme switched on, or arriving from outside the site, read from `document.referrer`, nothing stored): they fall from the top of the page. After that they drop once the end of the page is on screen. Only on the menu pages (Feed, Builds, About; `hasPile` in `BaseLayout.astro`): articles, lists and legal pages get the colours without the pile. The play area is the whole page: a mouse or a finger can throw a pill up over the articles; a click or tap follows the link. A quick swipe on a pill still scrolls when the page can move that way. Physics runs at 120 steps/s with positions blended between steps, x = 0 is the page centre and y = 0 the footer line. Pills are slightly bottom-heavy so most labels land upright. Hitting the end of the page at speed makes the resting pills hop (`jolt()`), higher the faster the scroll; slow scrolls do nothing. On phones, pulling past the end and letting go does the same. Reduced motion: the pile is computed and shown already settled.
- **Horizon** (`horizon`): Solana purple `#9945FF` and green `#14F195` on dark violet `#090416`; no dunes. `ThemeHorizon.astro` draws a fixed landscape behind every page: twinkling stars, a striped sun and a grid floor rolling closer, with the horizon at 77% of the screen height. A bike rides out of the sun towards the reader, turns and leaves on the right, then 2 s of pause: a low purple retro-punk machine with huge tyres and glowing rings, and a rider in a black light-line suit, back dead straight from hips to helmet (own design, no film details). It is a picture sheet (`src/assets/horizon/rider.webp` + `rider.json`), rendered from a 3D shape by `node scripts/horizon-rider/render.mjs` (Mac + Chrome, about 5 minutes); rerun it after changing `model.glsl` or the path. Its lights are turned down while it is behind text and come on in the right margin. Parked with reduced motion. The scene runs at full frame rate only while the bike is on screen. Smooth lines, no pixel art there: Arthur found a pixel scene in the header too busy, and a plain page behind the text odd. On all pages except articles the `h1` becomes a small slanted chrome pixel logo (Press Start 2P, wraps to fit), set as its background image; the real text stays, invisible, and an inline script sets its height before the first paint. The sun is dim on purpose: `--color-muted` text must stay above 4.5:1 over it. Still picture with reduced motion. Menu, titles, dates and tags use VT323 (crisp only at multiples of 8px); paragraphs stay in Inter.
- **Add a theme:** one `html[data-theme="name"]` block of token overrides in `design-tokens.css`, the name in `THEMES` in `Navigation.astro`, and (optional) a background mode in `themeMode()` in `DuneBackground.astro`.

## Site Structure

### Pages
| Route | File | Description |
|---|---|---|
| `/` | `index.astro` | Feed homepage — reverse-chronological activity cards |
| `/builds` | `builds.astro` | Curated portfolio of personal projects |
| `/experience` | `experience.astro` | About page — intro + career history |
| `/book-summaries` | `book-summaries.astro` | List of 13 book summaries |
| `/archive` | `archive/index.astro` | All articles (essays + book summaries) |
| `/archive/[slug]` | `archive/[slug].astro` | Individual article pages |
| `/rss.xml` | `rss.xml.ts` | RSS of feed cards + all articles |
| `/llms.txt`, `/llms-full.txt` | `llms.txt.ts`, `llms-full.txt.ts` | Site index and full build write-ups as markdown, for AI assistants |
| 404 | `404.astro` | Not-found page |

`ArticleList.astro` renders the list on `/book-summaries` and `/archive`. Sitemap comes from `@astrojs/sitemap`; `robots.txt` and the share image `og.png` live in `public/`.

### Navigation (`src/components/Navigation.astro`)
Left: `arthurpfz.com` → `/`
Right: Feed, Builds, About, LinkedIn / GitHub / X logos, Click (theme button)

Links:
- LinkedIn: https://www.linkedin.com/in/apfalzgraf/
- GitHub: https://github.com/Arthurpfz
- X: https://x.com/arthurpfz

### Content Collections (`src/content.config.ts`)

**articles** — `src/content/articles/*.md`
- Schema: title, date, updated (optional; the date of the newest changelog entry when the build or the text really changed, not for typos — drives the UPDATED label, `dateModified` and sitemap `lastmod`), description, categories, tags, draft, image (optional share image; default `og.png`)

**feed** — `src/content/feed/*.md`
- Schema: title, date (the day the project started: the feed shows it and sorts by it), updated (optional, only used by the RSS feed), description, link (optional), icon (optional)
- To add a feed item: create a new `.md` file in `src/content/feed/`

### Layout
- `BaseLayout.astro` — wraps all pages, imports global.css + Inter, sets canonical / Open Graph / Twitter tags and JSON-LD (Person, or BlogPosting on articles; `og.png` unless the article sets `image`), renders Navigation + main slot + `Footer.astro` (LinkedIn/GitHub/X; Impressum/Privacy links appear once those pages exist; `/privacy` covers arthurpfz.com + croissantride.com, live 2026-11-10; `/impressum` added for tips on croissantride.com 2026-11-11: its build stops if the address lines at the top are emptied, see vault `decisions`)
- **Slow pages:** `Skeleton.astro` replaces the page with bouncing text lines when the next page takes more than 0.3s to arrive; Escape or 15s without an answer brings the page back. It reacts to plain clicks on internal links ending in a slash
- **Analytics:** self-hosted Umami (cookieless, no consent banner) at https://stats.arthurpfz.com; one script tag in `BaseLayout.astro`, counting only on `arthurpfz.com` (not localhost or previews)

## Style guide

The model is `src/content/articles/croissant-ride.md`. It opens with the itch, in plain first person: "I was unsatisfied with my indoor training app." Then the fix, without hype: "So I built my own and cut it to the essentials". Then how to use it, in one breath: "Open croissantride.com in Chrome, pair, ride." One joke, and only one: "Yes, there is a cosmic map." A picture or video sits near the top. Features are a list where each bullet starts with the benefit in bold, then says it in a sentence or two, with a real number when there is one: "**Never lose a ride.** Recording is saved every 5 seconds". It ends on the link, then the changelog. Short sentences, everyday words, nothing oversold. The full rules and banned phrases are in the `portfolio-tone` skill.

## New article checklist

When Arthur asks for an article, do all of this without being asked:

1. **Article:** `src/content/articles/<slug>.md`, written with the `portfolio-tone` skill, facts checked against the project's vault page, memory and code.
2. **Feed card:** `src/content/feed/<slug>.md`, with `link: "/archive/<slug>/"` and `icon: "◈"`.
3. **Builds entry** (articles about a build): `src/data/builds.ts`, with `Article` and `Live` links, plus `GitHub` if the repo is public. If the build is already listed, add the `Article` link. Builds keep the order of the feed: by start date, newest first.
4. **Pictures:** in `public/images/<slug>/`. The site tints every `<img>` blue: when colours matter (maps, screenshots), use an `<img>` tag with `style="filter: none"`.
5. **Changelog:** every article ends with `## Changelog`, newest first, one short bullet per date: `- **2026-11-12:** Fixed pairing on Android.` Real dates only (git history, vault). Add a bullet whenever the build or the article changes.
6. **Check:** build, then look at the article on desktop and phone, and click the links on Feed and Builds.
7. **Publish** only after Arthur says yes, then check the live pages.

## Key Patterns

- **Writing copy:** follow the `portfolio-tone` skill (`.claude/skills/portfolio-tone/SKILL.md`) for any article, feed card or Builds tagline
- **Tailwind v4 specificity:** Scoped Astro `<style>` may need `!important` on `display: grid` to override Tailwind resets
- **Reading time:** Calculated from `entry.body` word count / 200 (not Content.toString())
- **Article metadata:** `PUBLISHED YYYY-MM-DD · CATEGORY · N MIN READ` in Courier New mono
- **Related:** each article ends with up to 3 others of the same kind (book summaries vs build write-ups), most shared tags first
- **Titles:** book summaries get `: book summary and notes` appended to the page title (not the h1)
- **Feed cards:** Date (mono) | icon + title + description, clickable if `link` is set

## About Page Content
- Arthur Pfalzgraf — "Ironing things out at MoonPay."
- Roles: Iron by MoonPay (Founding PM → Dir of Product, present), Ultimate (Product, acquired by Jupiter Exchange), Trade Republic (Crypto Custodian Builder), HelloFresh (Product Data Scientist → Product Manager)

## Dev Server
```bash
cd /Users/arthurpfalzgraf/Desktop/Projects/PortfolioWebsite
npm run dev  # runs on localhost:4321
```

## Deploy
```bash
git push origin master
# Netlify auto-deploys from GitHub
```

### Netlify Notes
- **Node 22 required** — set via `NODE_VERSION = "22"` in `netlify.toml` and `.node-version`
- Netlify defaults to Node 18 which breaks Astro 6
- Branch: `master` (not main)
- Internal links end with a trailing slash (Netlify 301s the bare form)
- Cache: `/_astro/*` immutable for a year, `/images/*` and `/croissant-ride/*` for a week — rename a file there when you change it
- Old `/post/*` URLs redirect to `/archive/*` via netlify.toml
- Security headers are set in `netlify.toml`. No CSP: the dune background is an inline script
