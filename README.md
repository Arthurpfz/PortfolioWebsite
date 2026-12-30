# arthurpfz.com

My website: what I build, how it works, and notes on the books I read. Live at [arthurpfz.com](https://arthurpfz.com).

It's a static site with a drifting dune background and a "Click" button in the menu that switches the whole look:

- **Night Archer:** a starry sky and an archer who shoots an arrow of light across the page.
- **Pile:** every build and book falls down the page as a pill and piles up at the bottom. You can throw them around.
- **Horizon:** a neon landscape with a bike riding out of the sun.

## Stack

- [Astro](https://astro.build) and [Tailwind CSS](https://tailwindcss.com)
- WebGL for the backgrounds, [Matter.js](https://brm.io/matter-js/) for the pile
- Articles and feed items in Markdown
- Hosted on Netlify, deployed on every push to `master`

## Run it locally

Needs Node 22.12 or newer.

```bash
npm install
npm run dev
```

`npm run build` builds the site into `dist/`, `npm run test:unit` runs the tests.

## Where things are

| Path | What's there |
|---|---|
| `src/content/articles/` | Articles and book summaries |
| `src/content/feed/` | Cards on the home page |
| `src/data/builds.ts` | The list of builds |
| `src/components/` | Navigation, backgrounds and themes |
| `src/styles/design-tokens.css` | Colours, type and spacing |

## License

The code is [MIT](LICENSE).
