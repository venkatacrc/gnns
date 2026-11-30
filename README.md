# GNN Lab: a hands-on course on graph neural networks

A step-by-step course on GNNs for Mac and Android (Pixel), built as an offline-capable web app
in the style of `sloka_words`. 13 modules (orientation through capstone), each with **Learn**
cards, a **Test** quiz with explanations, and an interactive **Lab** that runs entirely in the
browser on synthetic retail and transaction data.

> **Sources.** All course content is built from public papers and benchmarks (see below) plus
> synthetic lab data. Retail and fraud scenarios are generic teaching examples, not descriptions of
> any company's systems.

## Open it

### Mac: native app (like `sloka_words`)

```bash
./scripts/build_app.sh
open build/GNNLab.app
```

A thin SwiftUI + WKWebView shell (`app/`) with the course in `web/` bundled inside the `.app` and
served over a private `gnnlab://` scheme: fully offline, no server, progress saved between
launches. Paper links open in your default browser. Drag `build/GNNLab.app` to `/Applications` to
keep it. Rebuild after changing anything in `web/`. Needs Xcode or the Command Line Tools (Swift 5.9+), macOS 14+.

### Mac or Pixel: installable web app

Live at [venkatacrc.github.io/gnns](https://venkatacrc.github.io/gnns/). `.github/workflows/pages.yml`
runs `npm test` and publishes `web/` on every push to `main` (enable it once under Settings → Pages →
Source: GitHub Actions). To redeploy without a push, use **Actions → Publish course web app → Run
workflow**; re-running an old run fails, because its Pages artifact belongs to the first attempt. To
try local changes first:

```bash
node tools/serve.js          # prints a localhost URL and a phone URL for the same Wi-Fi
```

- **Mac:** open the URL, then install it as an app: Safari **File ▸ Add to Dock** (macOS Sonoma+)
  or Chrome **Install page as app**. It gets its own window and Dock icon.
- **Pixel:** open the phone URL in Chrome, then **Install app** / **Add to Home screen**. It launches
  full screen.
- Both work **offline** after the first load (service worker). Progress is stored locally per device
  and per app. To move it, use ☰ → **Export progress** on one and **Import progress** on the other;
  the file works across the native Mac app, Safari, Chrome and the Pixel.

### With your other apps

- **Simple Pomo:** every module has a **🍅 Focus in Simple Pomo** button. It hands the module over
  as the active task (`ref=gnns:<module>`, category *GNN Lab*, estimate from the module's minutes)
  and starts a focus session: in the Simple Pomo Mac app when it's installed, otherwise its web app.
- **Go deeper:** modules 4, 5, 8 and 10 link to the matching lessons in GPU Kernels and HSTU Cards
  (Sources tab). The links live in `web/js/content/apps.js`.
- **Coach** lists GNN Lab under Technical depth and opens the Mac app or the web app.

The course itself has no build step and no dependencies: vanilla JS, HTML and CSS. Node 18+ is
needed only for the server and tests; Swift only for the native Mac app.

## What's inside

| Module | Topic | Lab |
|---|---|---|
| 0 | Orientation, why graphs | none |
| 1 | Graphs from baskets | Co-purchase graph: counts vs cosine vs lift |
| 2 | Message passing | Aggregators, layers, self-loops, expressivity |
| 3 | Sampling and random walks | Cadence-biased walks, fanout cost |
| 4 | Training a recommender | In-browser dual encoder, masking, negatives |
| 5 | Evaluation | Hit/Recall/Precision/MRR/NDCG, 5-seed baselines |
| 6 | Hybrid ML + LLM labeling | Confidence routing (labeled as a simulation) |
| 7 | Relational deep learning / PQL | Point-in-time training tables and leakage |
| 8 | Graph transformers (RelGT) | Subgraph tokenization and toy attention |
| 9 | Fraud and AML | Pattern detectors vs guilt-by-association |
| 10 | Shipping: real-time signals, serving | Decayed features vs transient edges, latency budget |
| 11 | Graphs meet LLMs | G-Retriever-style PCST retrieval and prompt |
| 12 | Capstone | Pre-registered 5-seed experiment with a verdict |

### Evidence rules

The content separates **peer-reviewed** findings, **vendor-reported** results (e.g. KumoRFM-2,
which is authored by the vendor) and **synthetic** lab results. Lab numbers come from small
synthetic worlds and are never presented as production performance. Paper metrics are treated as
hypotheses to re-test, not universal targets. Where a synthetic world makes something
unrealistically easy (e.g. Lab 9's amount filter), the lab says so.

Papers drawn on: RDL (2312.04615), PyG 2.0 (2507.16991), RelGT (2505.10960), KumoRFM-2 (2604.12596),
RelBench v2 (2602.12606), PluRel (2602.04029), PQL (2602.09572), G-Retriever (2402.07630), plus
PinSage, Pixie, GraphSAGE, GIN, node2vec, ID-GNN, TGN, GLNN, Elliptic, AMLworld and Multi-GNN.
The in-app bibliography (Sources on each module) has full citations and links.

## Layout

```
web/                 the app (source of truth)
  index.html, app.css, sw.js, manifest.webmanifest, files.js (shell list + cache version)
  js/core/           gnn.js (graph math), retail.js, fraud.js: pure, node-tested
                     ui.js, viz.js: DOM helpers and SVG rendering
  js/content/        m00..m12: cards, quizzes, sources per module; apps.js: links to your other apps
  js/labs/           lab01..lab12
tests/js/            unit tests for the core (node --test)
tests/e2e/smoke.mjs  headless-Chrome smoke test (DevTools protocol, no dependencies)
tools/               serve.js, check_content.js, seed_sweep.js, layout_probe.js, make_icons.js
app/                 native Mac shell: SwiftUI + WKWebView, gnnlab:// scheme handler, --self-test
scripts/             build_app.sh (-> build/GNNLab.app), make_icon.swift (Mac icon from the PWA art)
```

## Checks

```bash
npm test                    # unit tests + content check (sources, labs, CSS vars, shell files)
npm run e2e                 # every tab of every module at Mac and Pixel 7 sizes; runs the long labs,
                            # checks the Simple Pomo and Go deeper links and an export/import round trip
SHOTS=1 npm run e2e         # also saves a full-page screenshot of each lab to .shots/
npm run sweep               # 5-seed recommender comparison behind Module 5's numbers
./build/GNNLab.app/Contents/MacOS/GNNLab --self-test [--snapshot out.png]
                            # native app: boots the bundled course, checks modules load with no JS
                            # errors, the export bridge is wired and localStorage persists (run twice),
                            # optional page snapshot
```

After changing any shipped file, bump `COURSE_VERSION` in `web/files.js` so installed copies update.
