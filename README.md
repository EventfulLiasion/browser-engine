# Titan Browser

Titan has two separate versions. The Windows desktop app uses WebView2 (Chromium) and is the version intended for YouTube and other modern websites. The TypeScript demo is a from-scratch learning project and cannot run all modern sites, including YouTube reliably.

## Run the Windows desktop app

Download the latest [Titan Windows x64 ZIP](https://github.com/EventfulLiasion/browser-engine/releases/tag/titan-windows-latest), extract it, and double-click **Start Titan.bat**. The ZIP includes the .NET runtime, so you do not need to install the .NET SDK or Node.js. Windows needs the Microsoft Edge WebView2 Runtime, which is already present on most Windows 10 and 11 PCs. If it is missing, install Microsoft's [Evergreen WebView2 Runtime](https://developer.microsoft.com/microsoft-edge/webview2/).

GitHub builds and refreshes this ZIP when changes are pushed to the main branch. If a new build is still running, wait for the release asset to appear.

## Run the TypeScript demo

From the extracted source folder, double-click **Run-TitanWeb.bat**. On first launch it downloads a project-local Node.js runtime and installs the small npm dependency set. Keep the launcher window open and visit `http://127.0.0.1:3000`. No global Node installation is needed. This demo is for exploring Titan's custom parser, layout, and JavaScript engine; it is not a replacement for Chromium and won't reliably display YouTube.

## Build the desktop app from source

Building from source requires the **.NET 10 SDK** and internet access for NuGet restore. Run **Start Titan.bat** from the project folder. The packaged ZIP above is the easier option if you only want to use Titan.

## TypeScript engine overview

The custom engine includes an HTML parser, CSS cascade, block/flex/grid layout, JavaScript interpreter, DOM bindings, event loop, tabs/history, canvas rasterizer, and developer tools. It is intentionally a learning project and implements a subset of browser standards.

Key files:

- `src/html.ts` — HTML tokenizer and tree builder
- `src/css.ts` — CSS parser, selectors, cascade, and variables
- `src/layout.ts` — block, flex, and grid layout
- `src/js.ts` — JavaScript lexer, parser, and interpreter
- `src/browser.ts` — tabs, navigation, event loop, and fetch pipeline
- `src/paint.ts` — canvas display-list rasterizer
- `src/main.ts` — demo UI wiring
