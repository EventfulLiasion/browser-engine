# ⚡ Titan Browser

Titan now launches as a Windows desktop browser powered by Microsoft's WebView2 (the Chromium-based Edge engine). YouTube and other modern sites render inside Titan's own window. The original TypeScript browser-engine demo remains available with `powershell -NoProfile -ExecutionPolicy Bypass -File .\Run-TitanWeb.ps1`.

## Run Titan on Windows

Titan's desktop app requires the **.NET 10 SDK**. Node.js is not needed for the desktop app. Install the Windows x64 SDK from [dotnet.microsoft.com](https://dotnet.microsoft.com/download/dotnet/10.0), then open the extracted project folder and double-click `Start Titan.bat`. The first launch needs internet access so .NET can restore the WebView2 package. Windows needs the Microsoft Edge WebView2 Runtime; it is usually already present, and can be installed from Microsoft's [Evergreen Runtime page](https://developer.microsoft.com/microsoft-edge/webview2/).

The desktop app uses WebView2 for modern websites and stores its profile in `%LOCALAPPDATA%\TitanBrowser\WebView2`.

## Run the TypeScript browser engine on Windows

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Run-TitanWeb.ps1
```

Use the launcher command above, or double-click Run-TitanWeb.bat. no global Node install is needed. It downloads and checksum-verifies Node.js into your user profile and installs the project packages on first run. Internet is needed for those initial downloads; later launches reuse the cache. The launcher opens the local URL when the server is ready. This custom engine is a learning project and does not implement Chromium's full web platform; use the desktop app for real websites.

## TypeScript engine

A maximal-complexity, dependency-free browser engine written from scratch:
HTML5 parser · CSS3 cascade · Flexbox/Grid layout engine · JS interpreter ·
DOM bindings · event loop · tabs/history/cache · canvas rasterizer · DevTools.

No Blink/WebKit, no PostCSS, no Babel — every stage is hand-rolled in `src/`.

```
index.html            ← browser chrome (tabs, omnibox, canvas viewport, inspector, console)
src/dom.ts            ← Node/Element/Document, events (capture/bubble), query API
src/html.ts           ← HTML5 tokenizer + tree builder (entities, void, rawtext, error recovery)
src/css.ts            ← CSS parser, selector engine, specificity, cascade, var(), media queries
src/layout.ts         ← box tree + block/inline/flex/grid/float/position, vw/vh/%, min/max
src/js.ts             ← JS lexer + recursive-descent parser + interpreter (closures, classes, try/catch)
src/bindings.ts       ← DOM↔JS bridge (document/window/location/style proxy/events)
src/browser.ts        ← event loop, NetworkCache, Tab pipeline, Browser (tabs/history/bookmarks)
src/paint.ts          ← display list + Canvas2D rasterizer (borders, radius, shadows, images)
src/main.ts           ← chrome wiring: paint loop, click-hit-testing, scroll, console eval
demo-pages/           ← sample pages
```

## Run the visual browser

```powershell
cd browser-engine
npm install
npm run build
npx serve .        # or: python -m http.server 8080
# open http://localhost:3000 (or :8080)/index.html
```

Try in the omnibox: `titan://welcome` · `titan://flex` · `titan://grid` · any `https://` URL.
Click page elements, scroll with the wheel, eval JS in the DevTools console
(e.g. `document.title`, `document.querySelector("h1").textContent = "hacked"`).

> **Real sites (youtube.com etc.):** browsers block cross-origin `fetch()` (CORS),
> so Titan retries automatically: local helper → public proxies, with progress
> in the console. `npm run dev` starts both the app and its local fetch helper.
> Heavy app-sites still render as a sparse shell —
> their content is built at runtime by megabytes of JS, and Titan caps scripts
> per page (count + size + time budget) so one page can't hang the tab.
> Serve over HTTP (`npm run dev`), not `file://`, for best results.
> JS-shell pages (YouTube watch, etc.) get a Titan Reader summary — extracted
> title, channel, views, description and links — since their content only
> exists after running megabytes of JS.

## Headless / tests

```powershell
node --input-type=module -e "import('./dist/html.js').then(m=>console.log(m.parseHTML('<p>hi</p>').toHTML()))"
```

Pipeline: `parseHTML → installMatcher → parseStylesheet → computeStyles →
buildBoxTree → layout → buildDisplayList → Tab.loadHTML → evalJS`.

## Architecture notes

- **HTML**: single-pass tokenizer with `RAW` (script/style/title) handling,
  implied `html/head/body`, `p/li/td` auto-closing, stray-end-tag recovery.
- **CSS**: `parseStylesheet` handles `@media/@font-face/@keyframes`,
  `parseSelectorList` supports `> + ~`, `[attr^=$*=]`, `:nth-child/:not/:hover…`,
  cascade sorts by origin→`!important`→specificity→order, expands
  `margin/padding/border/font/flex` shorthands, resolves `var()` + inheritance.
- **Layout**: block flow with inline-run flushing + word-level line breaking,
  full row flex (grow/shrink/wrap/justify/align/gap), grid tracks with
  `fr/repeat()/span`, absolute/fixed/relative, floats, `box-sizing`, z-index.
- **JS**: subset ES2023 — `let/const`, functions, arrows, classes + extends,
  template literals, try/catch, `for..in/of`, destructuring-lite via objects,
  host `console/Math/JSON/setTimeout/fetch/Promise`.
- **Browser**: virtual-time `EventLoop` (micro/macro/timers/rAF),
  `NetworkCache` (60s TTL, hit/miss stats), per-`Tab` history stack,
  re-render on DOM/style mutation, click hit-testing via `findBoxAt`.
