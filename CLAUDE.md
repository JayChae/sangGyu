# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Personal website of the artist Park Sang Gyu. Static site: no build step, no
framework, no dependencies. Deployed on Cloudflare Pages with `public/` as the
output directory — files are served exactly as committed.

## Commands

```
./serve.sh [port]                 # local preview → http://localhost:8000
python3 scripts/check-links.py    # the test suite (exit 1 on failure)
scripts/build-images.sh           # source photos (arts/<work>/) → WebP in public/img/ (needs cwebp + jpegtran: brew install webp; pdftoppm for a PDF work: brew install poppler)
scripts/build-icons.sh            # the app icon → public/icon-{192,512}.png (needs Chrome)
python3 scripts/build-qr.py [--mm N] [--clear] [/path ...]   # print-ready QR for any page → print/qr-<path>.{svg,png} (default: the exhibition page, 50 mm square, black; --clear = no white behind the PNG)
```

- `check-links.py` asserts three things: every internal `href`/`src`/`srcset`
  resolves; every page's `canonical`, `og:url`, `hreflang` alternates and
  language toggle point at itself and its counterpart (absolute, on `ORIGIN`),
  its `og:image` exists, and `sitemap.xml` lists exactly the indexable pages;
  and the works on disk are exactly `WORKS.md`'s, walked in its order by both
  list pages (its pinned works taken out and hung first), each work page
  tagging the themes `WORKS.md` marks it with (links to their notes) and
  leading back to the list and nowhere else (no `rel=prev/next`), the notes
  page drawing the themes as `WORKS.md`'s tree, and each theme's page
  hanging exactly the works `WORKS.md` marks with it. Run it after adding,
  moving, renaming or reordering anything. There is no other lint/test
  tooling.
- `scripts/pages.py` holds the one model of how Cloudflare Pages maps a URL to
  a file (clean URLs, `index.html`, case-sensitivity) and the site's `ORIGIN`
  (`https://sanggyu.pages.dev`). Both `check-links.py` and `serve.py` import
  it — do not re-implement that routing in either.
- Plain `python3 -m http.server` 404s on the clean `…/ko` URLs (the `.html`
  resolution is Cloudflare's job in production); `serve.sh` wraps
  `scripts/serve.py`, which adds the same fallback locally.
  `npx wrangler pages dev public` also works and additionally emulates
  `_headers`.

## Principles (non-negotiable)

- **Simple is best.** If a feature can be dropped, drop it.
- **Mobile first.** Design and test at phone width before desktop.
- **Clean, simple code.** No abstractions that a static site does not need.
- **Speed matters.** Every page must be fast on a slow phone at a gallery.
- **CSS stays minimal.** One shared stylesheet (`public/css/site.css`). Each
  exhibition mini-site is self-contained: everything specific to it, including
  its stylesheet and any script, lives inside its own folder and is named
  after it (`public/exhibitions/origin-seoul-2026/origin-seoul-2026.css`,
  `…/origin-seoul-2026.js`). A page may add its own `<style>` block of at most
  ~40 lines for page-specific character.
- **A (very simple) design system** lives in `DESIGN.md`. Follow it.
- **English and Korean.** English is the default. Korean is a `ko.html` file
  next to each page's `index.html`, served at a clean `…/ko` URL by Cloudflare
  Pages (`/works/ecology/` ↔ `/works/ecology/ko`; the Korean landing is
  `/ko`). This layout is the owner's choice — do not restructure it into a
  `/ko/` directory tree. Every page links its counterpart (`hreflang`
  alternates + the header language toggle) and carries a self-referencing
  `rel=canonical` and `og:url`, absolute on `ORIGIN`. `og:image` is the page's
  own hero at the 1200 tier; pages without one (landing, list, CV, the notes
  and each theme's note) use the first work on the list, the exhibition page
  its first featured work.
  `sitemap.xml` is hand-written like everything else — add both URLs of a new
  page to it (`check-links.py` refuses to pass otherwise).
- **Hypermedia philosophy.** HATEOAS: every page reachable by links, navigation
  is plain `<a>`. Semantic HTML5 (`<article>`, `<figure>`, `<time>`, `<nav>`).
  Schema.org via Microdata (`VisualArtwork`, `Person`,
  `ExhibitionEvent`).
- **Use HTML to the fullest.** Prefer an HTML element or attribute over CSS,
  and CSS over JS. JS is a progressive enhancement only (the arrows and dots
  on the exhibition's phone photo strip — which swipes on its own, in CSS; the
  site works without it). The list page has none: no search, no filter (the
  artist, 2026-11-10). The way from a theme to its works is a plain page:
  the theme's note, its works hung under it (2026-11-27).
- **Images are always WebP**, responsive (`srcset` 480/640/960/1200/1600) with
  explicit `width`/`height` (no layout shift), `loading="lazy"` below the fold
  — and on the list, on *every* card, the pinned rows included. The columns
  are filled one after another, so source order is not screen order there:
  the card at the top of the second column sits in the middle of the HTML.
  Marking the first few eager therefore preloads photos below the fold and
  leaves the ones a reader actually sees to the lazy queue. Let the browser
  decide instead.
  `sizes` must state the *rendered* width, gutters subtracted — an overstated
  `sizes` silently ships the next tier up to every phone. When bytes need
  cutting, add a tier that fits rather than lowering quality: a retina desktop
  paints the 1600 file at roughly 1:1, so compression artefacts there are not
  hidden by downscaling. Quality stays at 82 — except a page of a document
  work (a PDF), which is drawn from the vector at each width and kept
  lossless: a few KB, where lossy turns its small type to noise.
- **HTTP caching** is configured in `public/_headers`: immutable for a year on
  `/img/*`, a month for icons, an hour for CSS/JS, revalidate for HTML.
  Filenames are not fingerprinted, so the year on images is a promise —
  **replacing an artwork photo means a new filename**; the full warning lives
  in `scripts/build-images.sh`, where the replacing is done.
- **Web performance**: no webfonts (system stack), no external requests, tiny
  CSS/JS — with one deliberate exception: Cloudflare Web Analytics' beacon
  (`static.cloudflareinsights.com`, ~6 KB, `defer`), which counts visitors
  without cookies. It is not in these files and must not be added to them: it
  is a toggle on the Pages project (Metrics → Web Analytics) and Cloudflare
  injects it at the edge on every deployment. Present in the served HTML,
  absent from the source — that gap is the design, not a bug to fix.
  `fetchpriority="high"` on a single hero image only — never on the masonry
  list, where the columns rebalance and no one item is the hero.
- **Installable, and no more than that.** A manifest and two PNG icons let a
  phone keep the site on its home screen and open it without browser chrome.
  That is the whole feature: no service worker, no offline cache, no JS — the
  site stays a set of pages the browser happens to be able to hold on to. There
  are two manifests for the same reason every page has a counterpart:
  installing from `/works/ko` must open at `/ko`, not at the English landing,
  so `ko.html` links `manifest.ko.webmanifest` and everything else links
  `manifest.webmanifest`. `theme_color`/`background_color` are the `--bg`
  token, matching each page's `theme-color` meta — except the landing's,
  which is the drawing's ceiling (`#ededeb`), the colour that meets the
  browser bar there.

## Structure

```
public/                          ← Cloudflare Pages output directory
  index.html, ko.html            landing (EN/KO) — only the centered name on the artist's
                                 vanishing-point drawing, linking to /works/
  works/index.html, ko.html      gallery list — the CV and notes as bars, then the artist's
                                 pinned works in justified rows, then the masonry
  works/<slug>/index.html, ko.html   one hand-made page per artwork
  cv/index.html, ko.html         the artist's CV (EN / the artist's own KO) — the first bar on the list;
                                 its group exhibitions link the ORIGIN SEOUL 2026 page
  notes/index.html, ko.html      the artist's themes as their tree + thesis title and its PDF — the second bar
  notes/<theme>/index.html, ko.html   one page per theme: the artist's note, then the works marked with it
  exhibitions/<name>/            self-contained exhibition mini-sites (see WORKS.md)
  css/site.css                   shared styles (design system)
  img/<slug>/{480,640,960,1200,1600}.webp  one folder per artwork (extra views: <slug>/view2-*.webp;
                                 a replaced photo carries a version, <slug>/v2-*.webp for a hero and
                                 <slug>/view2-v2-*.webp for a view; ko-* a Korean-lettered picture,
                                 page<N>-* a document's page. A name says what a file is, not where it
                                 hangs — see build-images.sh)
  manifest.webmanifest, manifest.ko.webmanifest   home-screen install (EN/KO)
  favicon.svg, icon-{192,512}.png   tab icon · app icon (scripts/build-icons.sh)
  vanishing-point.svg            the landing's background: the artist's drawing (its own
                                 comment says what was changed from the artist's file)
  sitemap.xml, robots.txt        every indexable page (EN + KO) with hreflang alternates
  _headers                       Cache-Control rules
  _redirects                     old notes' URLs → the notes that replaced them
scripts/                         pages.py (URL model) · build-images.sh · build-icons.sh · build-qr.py · serve.py · check-links.py
plans/                           not served — plans for work outside the site, one folder each (rusting-plate: 녹스는 철판, in Korean)
print/                           not served — QR codes for print (scripts/build-qr.py; SVG for print, PNG at 600 dpi, both 50 mm; -clear.png has no background)
```

## Content rules

- `WORKS.md` is the single source of truth for the works: slugs, titles,
  years, media, sizes, the artist's themes (the work pages' tags, the notes)
  and the curated order (= list-page order). It also documents the ORIGIN
  SEOUL 2026 exhibition mini-site.
- A work page says title, year, medium, size — **no descriptions**, by the
  artist's request (they live on Instagram) — plus its themes as links to the
  notes. **Never invent a year, a title or a dimension**: the artist's
  Instagram captions are the source. A work not on Instagram takes what the
  artist sent (folder name, message, sheet); an English title made up to fill
  the gap is a draft, marked as one in `WORKS.md` and `TODO.md` until the
  artist confirms it.
- `/notes/` is the artist's own text, as they sent it in both languages;
  only plain misspellings are corrected, anything less certain goes to
  `TODO.md` for the artist.
  Open items waiting on the owner live in `TODO.md` (kept in Korean,
  deliberately).
- Source photos live in `arts/`, git-ignored (the repo is public), one folder per
  work named by the artist in Korean; the CV PDF, the thesis PDF and the sheet
  *작품들의 연결성* are there too. `_old-2026-07/` holds the first photo set.
  `discord/` is git-ignored too: the bot's token, the artist's requests and
  files. Neither is backed up by git — never run `git clean` here.

## Gotchas

- Desktop Chrome (including headless on this machine) enforces a ~500px
  minimum window width: a "390px mobile" screenshot silently renders a 500px
  viewport and can fake horizontal-overflow bugs. To verify real phone widths,
  load the page in a same-origin `<iframe>` of the target width instead.
