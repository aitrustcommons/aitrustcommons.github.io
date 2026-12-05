# AI Trust Commons website

The public site at aitrustcommons.org. Rebuilt in Nov 2026 under task #624. The build spec and the review behind it live in the private repo ns-2026-the-big-push, under ai-trust-commons/site-redesign/.

## Stack

- Astro 7, static output, every version pinned exactly in package.json, lockfile committed.
- Hosted on Cloudflare (Worker `aitrustcommons`, files only) since Dec 5, 2026. A push publishes nothing: after pushing, run `scripts/publish.sh`, which builds the last commit and uploads `dist/` (config in `wrangler.jsonc`, key in `~/.secrets/cloudflare/websites.env`). The old GitHub Pages workflow (`.github/workflows/deploy.yml`) is disabled, and this repo no longer claims aitrustcommons.org on GitHub. GitHub doesn't allow turning Pages off for an org's `.github.io` repo, so the last GitHub build (Nov 26) may still show at aitrustcommons.github.io until it is unpublished in Settings, Pages; its canonical tags point to aitrustcommons.org.
- `public/_headers` sets the https-only header and UTF-8 labels for the text and Markdown copies. `public/.assetsignore` keeps `CNAME` off the site.
- No CSS library. `src/styles/global.css` holds the colors as tokens taken from the governance picture.
- Fonts (Inter, Space Grotesk) are self-hosted through Astro's Fonts API.

## Where things are

- `src/content/posts/`: the six posts, byte for byte as first published. Never edit them. Anything the design needs from them happens at build time in `src/markdown/`:
  - `remark-post-header.mjs` lifts each post's H1, series line and hero image into the page header.
  - `remark-post-links.mjs` maps links to `.md` post files onto post addresses.
  - `rehype-mermaid.mjs` keeps diagram source as text for the browser to draw.
- `src/data/picture.json`: the poster's text. It is generated, so never edit it by hand. Run `ai-trust-commons/site-redesign/make_web_assets.sh` in the private repo, which also cuts the close-ups into `src/assets/picture/` and makes the poster PNG and PDF in `public/`.
- `src/data/pieces.json`: the five pieces. The text is Nikhil's writing. The production build refuses to run while any text is empty.
- `src/data/home.json`: the overview paragraphs, the contents labels and the version line.
- `src/data/identity-graph.json`: the Person, Organization and WebSite structured data, the same @id graph as nikhilsinghal.com.
- `src/lib/posts.ts`: post addresses and dates. Dates are always read in UTC.
- `golden/`: the old site's pages, saved Nov 24, 2026. `scripts/verify.mjs` compares post titles against them.
- `brand/`: `make_logo.py` made the mark and icons. `make_card.py` makes the link-preview card.

## Rules

- Post addresses never change: /blog/YYYY/MM/DD/slug/.
- Trademark: `/blog/` keeps the title "From Instinct to Intent™", and `/blog/category/from-instinct-to-intent-series/` stays a real page. USPTO application 99690685 cites both. Never redirect or retitle them.
- No em dashes and no double hyphens in new text. Use ™ on the first "From Instinct to Intent" per page.
- No open-source claim anywhere. The writing is licensed CC BY 4.0.
- No folded or collapsed sections on the home page.
- Every fact in visible HTML text. No content written by JavaScript.

## Commands

```bash
npm ci                              # install the pinned versions
npm run build                       # build into dist/
scripts/preview-server.sh start     # serve dist/ at http://localhost:4321/ (stop with "stop")
node scripts/verify.mjs             # check the local build; add a URL to check the live site
node scripts/verify.mjs --screens   # also save 390-wide phone screenshots to .preview/screens/
```

## Publishing

Only on Nikhil's go.

1. `npm run build` and `node scripts/verify.mjs` locally, then commit and push.
2. `scripts/publish.sh`.
3. `node scripts/verify.mjs https://aitrustcommons.org`.

The production build refuses to run while a piece has no text or `reviewed` is false (home.json, about.astro).

## The HIP Charter (moved here from hipcharter.com, Nov 25, 2026)

- The words: `src/content/hip/charter.md` and `story.md`. The pages: `src/pages/hip-charter/`. The plain-text copy: `src/pages/hip-charter.md.js`. Images: `public/hip-charter/images/`.
- Section names from the old site are link targets that must not change. `scripts/verify.mjs` lists them (HIP_ANCHORS).
- hipcharter.com forwards here with true 301s, through Cloudflare Single Redirects on the hipcharter.com zone (proxied). Images, robots.txt, sitemap.xml and the IndexNow key still come from the hipcharter.com repo's `forwards/` folder on GitHub Pages. That repo's README has its rollback.
- To undo the Cloudflare part: delete the redirect rules in the zone's dynamic redirect ruleset, then set the four A records and the www CNAME back to DNS only. The forward pages then take over by themselves.
- Google Search Console: a Change of Address from hipcharter.com to aitrustcommons.org started on Nov 25, 2026. Keep hipcharter.com registered and redirecting for at least a year.

## Rollback (for the first month)

1. Disable the deploy workflow first (`gh workflow disable deploy.yml`), so a push to main can't put the new site back.
2. Switch the Pages source back to "Deploy from a branch: gh-pages, root". That branch still holds the old MkDocs site and nothing rebuilds it.
3. If no "pages build and deployment" run starts, run `gh api -X POST repos/aitrustcommons/aitrustcommons.github.io/pages/builds`.
4. Check cname and HTTPS as in step 6 above.
5. Don't push to gh-pages during the month.
