#!/usr/bin/env node

import { spawn } from "node:child_process";
import fs from "node:fs/promises";
import path from "node:path";
import process from "node:process";
import { fileURLToPath } from "node:url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const ROOT = path.resolve(__dirname, "..");
const CATALOG_PATH = path.join(ROOT, "game/data/block_catalog.json");
const REFERENCE_IMAGE = path.join(ROOT, "concept/generated/concept_final.webp");
const OUTPUT_ROOT = path.join(ROOT, "game/assets/generated/block_candidates");
const CANDIDATES_ROOT = path.join(OUTPUT_ROOT, "candidates");
const SELECTED_ROOT = path.join(OUTPUT_ROOT, "selected");
const REVIEW_HTML_PATH = path.join(OUTPUT_ROOT, "review.html");
const REVIEW_DATA_PATH = path.join(OUTPUT_ROOT, "review-data.json");
const DEFAULT_COUNT = 8;
const DEFAULT_CONCURRENCY = 6;

const CANDIDATE_VARIANTS = [
  "Push a clean competition-ready pass with a centered core, four clear corner anchors, and crisp top-plane highlights.",
  "Use a segmented face with horizontal energy bands and thin luminous gutters while keeping the silhouette perfectly square.",
  "Favor an inset-frame design with a floating inner plate, deeper bevels, and slightly chunkier material separation.",
  "Build around one strong central emblem or aperture that matches the material identity while the outer frame stays restrained.",
  "Introduce asymmetry inside the face pattern only, but keep the outside silhouette square, centered, and tightly framed.",
  "Lean industrial: thicker outer housing, compact inner window, and bolder material contrast with less fine detail.",
  "Lean minimalist arcade readability: fewer face cuts, stronger value separation, and a simpler hero silhouette.",
  "Push a premium hero variant with layered panel depth and richer reflections, but keep it readable at small gameplay size."
];

function usage() {
  console.log(
    [
      "Usage:",
      "  ./scripts/generate_block_candidates.sh [options]",
      "",
      "Options:",
      "  --count <n>          Number of candidates per block (default: 8)",
      "  --concurrency <n>    Concurrent KT jobs (default: 6)",
      "  --only <ids>         Comma-separated block ids or symbols to generate",
      "  --force              Regenerate even when output files already exist",
      "  --review-only        Skip KT generation and rebuild the review UI from existing files",
      "  --help               Show this message",
    ].join("\n"),
  );
}

function parseArgs(argv) {
  const options = {
    count: DEFAULT_COUNT,
    concurrency: DEFAULT_CONCURRENCY,
    only: [],
    force: false,
    reviewOnly: false,
  };

  for (let index = 0; index < argv.length; index += 1) {
    const arg = argv[index];
    switch (arg) {
      case "--count":
        options.count = Number.parseInt(argv[index + 1] ?? `${DEFAULT_COUNT}`, 10);
        index += 1;
        break;
      case "--concurrency":
        options.concurrency = Number.parseInt(argv[index + 1] ?? `${DEFAULT_CONCURRENCY}`, 10);
        index += 1;
        break;
      case "--only":
        options.only = String(argv[index + 1] ?? "")
          .split(",")
          .map((entry) => entry.trim().toLowerCase())
          .filter(Boolean);
        index += 1;
        break;
      case "--force":
        options.force = true;
        break;
      case "--review-only":
        options.reviewOnly = true;
        break;
      case "--help":
      case "-h":
        options.help = true;
        break;
      default:
        throw new Error(`Unknown option: ${arg}`);
    }
  }

  if (!Number.isInteger(options.count) || options.count <= 0 || options.count > CANDIDATE_VARIANTS.length) {
    throw new Error(`--count must be an integer between 1 and ${CANDIDATE_VARIANTS.length}.`);
  }
  if (!Number.isInteger(options.concurrency) || options.concurrency <= 0) {
    throw new Error("--concurrency must be a positive integer.");
  }

  return options;
}

async function loadCatalog() {
  return JSON.parse(await fs.readFile(CATALOG_PATH, "utf8"));
}

function normalizeSlashes(value) {
  return value.split(path.sep).join("/");
}

function relativeToRoot(filePath) {
  return normalizeSlashes(path.relative(ROOT, filePath));
}

function relativeToReview(filePath) {
  return `./${normalizeSlashes(path.relative(OUTPUT_ROOT, filePath))}`;
}

function candidateStem(spec, candidateIndex) {
  return `${spec.id}_c${String(candidateIndex + 1).padStart(2, "0")}`;
}

function candidatePaths(spec, candidateIndex) {
  const stem = candidateStem(spec, candidateIndex);
  const dir = path.join(CANDIDATES_ROOT, spec.id);
  return {
    dir,
    stem,
    imagePath: path.join(dir, `${stem}.png`),
    manifestPath: path.join(dir, `${stem}-manifest.json`),
  };
}

function selectedPath(spec) {
  return path.join(SELECTED_ROOT, `${spec.id}.png`);
}

function buildPrompt(spec, candidateIndex) {
  const basePrompt = [
    "Create a single front-facing orthographic square brick sprite for a premium neon arcade brick breaker.",
    "Show one centered 1:1 tile only.",
    "The silhouette must clearly read as a square block, not a rectangle.",
    "Use the referenced rainy alley concept art for palette, lighting, gloss, and overall arcade material language.",
    `Design identity: ${spec.promptBrief}`,
    `Palette and materials: ${spec.palette}.`,
    `Gameplay read: ${spec.propertyLabel}. ${spec.propertySummary}`,
    `Variant direction: ${CANDIDATE_VARIANTS[candidateIndex]}`,
    "Keep bold readability at gameplay size with crisp bevels, strong value separation, and clean edges.",
    "No perspective, no side faces, no stacked blocks, no wall patterns, no extra props, no text, and no scenery.",
    "Put the area outside the tile on a flat solid chroma-green background for clean keying and transparency cleanup."
  ];

  if (spec.id === "quartz_shell") {
    basePrompt.splice(
      8,
      0,
      "Important: the face must be opaque and continuous, not translucent, not fragmented, and not partially invisible.",
      "Use a darker titanium perimeter frame and darker corner clamps so the tile silhouette stays separated from the matte background.",
    );
  }

  return basePrompt.join(" ");
}

async function exists(filePath) {
  try {
    await fs.access(filePath);
    return true;
  } catch {
    return false;
  }
}

async function readJsonIfPresent(filePath) {
  if (!(await exists(filePath))) {
    return null;
  }
  return JSON.parse(await fs.readFile(filePath, "utf8"));
}

async function runCommand(command, args, options = {}) {
  return await new Promise((resolve, reject) => {
    let stdout = "";
    let stderr = "";
    const child = spawn(command, args, {
      cwd: options.cwd ?? ROOT,
      env: options.env ?? process.env,
      stdio: ["ignore", "pipe", "pipe"],
    });

    child.stdout.on("data", (chunk) => {
      stdout += String(chunk);
    });
    child.stderr.on("data", (chunk) => {
      stderr += String(chunk);
    });
    child.on("error", reject);
    child.on("exit", (code) => {
      if (code === 0) {
        resolve({ stdout, stderr });
        return;
      }
      reject(new Error(`${command} exited with code ${code}: ${stderr || stdout}`));
    });
  });
}

async function generateCandidate(spec, candidateIndex, options, progress, totalTasks) {
  const paths = candidatePaths(spec, candidateIndex);
  await fs.mkdir(paths.dir, { recursive: true });

  const alreadyGenerated = (await exists(paths.imagePath)) && (await exists(paths.manifestPath));
  if (alreadyGenerated && !options.force) {
    console.log(`[${progress}/${totalTasks}] skip ${spec.id} ${candidateIndex + 1}/${options.count}`);
    return;
  }

  console.log(`[${progress}/${totalTasks}] generate ${spec.id} ${candidateIndex + 1}/${options.count}`);
  await runCommand(
    path.join(ROOT, "scripts/generate_media.sh"),
    [
      "--type",
      "sprite",
      "--prompt",
      buildPrompt(spec, candidateIndex),
      "--reference",
      REFERENCE_IMAGE,
      "--out",
      paths.dir,
      "--name",
      `${paths.stem}.png`,
      "--width",
      "512",
      "--height",
      "512",
      "--timeout-seconds",
      "1500"
    ],
    {
      env: {
        ...process.env,
        KILLATAMATA_USE_MOCK: "false",
        ...(spec.id === "quartz_shell"
          ? {
              POSTPROCESS_BACKGROUND_LUMA_MIN: "232",
              POSTPROCESS_BACKGROUND_CHROMA_MAX: "10",
            }
          : {}),
      },
    },
  );
}

async function runPool(tasks, concurrency, worker) {
  const queue = [...tasks];
  const running = new Set();

  async function schedule() {
    while (queue.length > 0 && running.size < concurrency) {
      const task = queue.shift();
      const promise = worker(task)
        .catch((error) => {
          error.task = task;
          throw error;
        })
        .finally(() => {
          running.delete(promise);
        });
      running.add(promise);
    }

    if (running.size === 0) {
      return;
    }

    await Promise.race(running);
    await schedule();
  }

  await schedule();
  await Promise.all(running);
}

async function ensureDefaultSelections(blocks, candidateCount, force) {
  await fs.mkdir(SELECTED_ROOT, { recursive: true });

  for (const spec of blocks) {
    const target = selectedPath(spec);
    const selectedExists = await exists(target);
    if (selectedExists && !force) {
      continue;
    }

    for (let candidateIndex = 0; candidateIndex < candidateCount; candidateIndex += 1) {
      const candidate = candidatePaths(spec, candidateIndex);
      if (await exists(candidate.imagePath)) {
        await fs.copyFile(candidate.imagePath, target);
        break;
      }
    }
  }
}

function buildSelectionPayload(blocks, selections) {
  const blockSelections = blocks.map((block) => {
    const selected = selections.get(block.id);
    return {
      id: block.id,
      symbol: block.symbol,
      name: block.name,
      kind: block.kind,
      hp: block.hp,
      score: block.score,
      selectedCandidateId: selected?.id ?? "",
      selectedCandidateLabel: selected?.label ?? "",
      selectedImagePath: selected?.repoPath ?? "",
      selectedManifestPath: selected?.manifestRepoPath ?? "",
      propertyLabel: block.propertyLabel,
      propertySummary: block.propertySummary,
    };
  });

  return {
    copiedAt: new Date().toISOString(),
    blockCount: blockSelections.length,
    blocks: blockSelections,
    selectionMap: Object.fromEntries(blockSelections.map((entry) => [entry.id, entry.selectedCandidateId])),
  };
}

async function buildReviewArtifacts(catalog, candidateCount) {
  await fs.mkdir(OUTPUT_ROOT, { recursive: true });

  const blocks = [];
  const selections = new Map();

  for (const spec of catalog.blocks) {
    const candidates = [];
    for (let candidateIndex = 0; candidateIndex < candidateCount; candidateIndex += 1) {
      const paths = candidatePaths(spec, candidateIndex);
      const manifest = await readJsonIfPresent(paths.manifestPath);
      const imageExists = await exists(paths.imagePath);
      const candidate = {
        id: candidateStem(spec, candidateIndex),
        label: `Candidate ${String(candidateIndex + 1).padStart(2, "0")}`,
        index: candidateIndex + 1,
        imageExists,
        imageSrc: relativeToReview(paths.imagePath),
        imageAbsolutePath: paths.imagePath,
        repoPath: relativeToRoot(paths.imagePath),
        manifestSrc: relativeToReview(paths.manifestPath),
        manifestRepoPath: relativeToRoot(paths.manifestPath),
        prompt: manifest?.prompt ?? buildPrompt(spec, candidateIndex),
        jobId: manifest?.jobId ?? "",
        alphaCleanup: Boolean(manifest?.download?.alphaCleanup),
      };
      candidates.push(candidate);
    }

    const defaultSelected = candidates.find((candidate) => candidate.imageExists) ?? candidates[0];
    selections.set(spec.id, defaultSelected);
    blocks.push({
      ...spec,
      selectedImageSrc: relativeToReview(selectedPath(spec)),
      selectedImagePath: relativeToRoot(selectedPath(spec)),
      candidates,
    });
  }

  const reviewData = {
    generatedAt: new Date().toISOString(),
    title: catalog.title,
    catalogPath: relativeToRoot(CATALOG_PATH),
    referenceImagePath: relativeToRoot(REFERENCE_IMAGE),
    outputRoot: relativeToRoot(OUTPUT_ROOT),
    candidateCount,
    blockCount: blocks.length,
    payloadPreview: buildSelectionPayload(blocks, selections),
    blocks,
  };

  await fs.writeFile(REVIEW_DATA_PATH, `${JSON.stringify(reviewData, null, 2)}\n`, "utf8");
  await fs.writeFile(REVIEW_HTML_PATH, buildReviewHtml(reviewData), "utf8");

  return reviewData;
}

function buildReviewHtml(reviewData) {
  const dataScript = JSON.stringify(reviewData).replace(/</g, "\\u003c");
  return `<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${reviewData.title}</title>
    <style>
      :root {
        --bg: #030711;
        --bg-2: #08111d;
        --panel: rgba(8, 17, 29, 0.82);
        --panel-strong: rgba(11, 23, 39, 0.94);
        --stroke: rgba(124, 215, 255, 0.18);
        --text: #eef7ff;
        --muted: #8ba5bd;
        --accent: #7ce7ff;
        --accent-2: #ffb347;
        --accent-3: #ff4d8d;
        --success: #9ef2c4;
        --shadow: 0 24px 64px rgba(0, 0, 0, 0.4);
      }

      * {
        box-sizing: border-box;
      }

      body {
        margin: 0;
        font-family: "Avenir Next", "Trebuchet MS", sans-serif;
        color: var(--text);
        background:
          radial-gradient(circle at top left, rgba(124, 231, 255, 0.16), transparent 28%),
          radial-gradient(circle at top right, rgba(255, 179, 71, 0.14), transparent 22%),
          linear-gradient(180deg, #07111d 0%, #030711 55%, #08111d 100%);
        min-height: 100vh;
      }

      body::before {
        content: "";
        position: fixed;
        inset: 0;
        pointer-events: none;
        background-image:
          linear-gradient(rgba(255, 255, 255, 0.04) 1px, transparent 1px),
          linear-gradient(90deg, rgba(255, 255, 255, 0.04) 1px, transparent 1px);
        background-size: 42px 42px;
        mask-image: linear-gradient(180deg, rgba(0, 0, 0, 0.8), transparent);
      }

      .shell {
        display: grid;
        grid-template-columns: minmax(0, 1fr) 360px;
        gap: 24px;
        max-width: 1680px;
        margin: 0 auto;
        padding: 24px;
      }

      .main-column {
        display: grid;
        gap: 20px;
      }

      .hero {
        padding: 24px;
        border: 1px solid var(--stroke);
        border-radius: 24px;
        background: linear-gradient(160deg, rgba(9, 18, 32, 0.95), rgba(7, 14, 24, 0.88));
        box-shadow: var(--shadow);
        overflow: hidden;
        position: relative;
      }

      .hero::after {
        content: "";
        position: absolute;
        inset: auto -12% -46% 28%;
        height: 260px;
        background: radial-gradient(circle, rgba(124, 231, 255, 0.28), transparent 64%);
        pointer-events: none;
      }

      .eyebrow {
        display: inline-flex;
        padding: 7px 12px;
        border-radius: 999px;
        background: rgba(124, 231, 255, 0.12);
        color: var(--accent);
        text-transform: uppercase;
        letter-spacing: 0.12em;
        font-size: 11px;
        font-weight: 700;
      }

      h1 {
        margin: 14px 0 10px;
        font-size: clamp(32px, 4vw, 48px);
        line-height: 1;
      }

      .hero p {
        margin: 0;
        color: var(--muted);
        max-width: 880px;
        line-height: 1.5;
      }

      .hero-meta {
        margin-top: 18px;
        display: flex;
        flex-wrap: wrap;
        gap: 10px;
      }

      .meta-chip {
        padding: 8px 12px;
        border-radius: 999px;
        border: 1px solid rgba(255, 255, 255, 0.08);
        background: rgba(255, 255, 255, 0.04);
        color: var(--text);
        font-size: 13px;
      }

      .block-panel {
        padding: 18px 18px 22px;
        border-radius: 22px;
        border: 1px solid var(--stroke);
        background: var(--panel);
        box-shadow: var(--shadow);
      }

      .block-header {
        display: flex;
        justify-content: space-between;
        gap: 16px;
        align-items: flex-start;
        margin-bottom: 16px;
      }

      .block-title {
        margin: 0;
        font-size: 28px;
        line-height: 1.05;
      }

      .block-subtitle {
        margin: 8px 0 0;
        color: var(--muted);
        line-height: 1.45;
        max-width: 860px;
      }

      .block-stats {
        display: flex;
        flex-wrap: wrap;
        gap: 8px;
        justify-content: flex-end;
      }

      .stat-pill {
        padding: 8px 10px;
        border-radius: 999px;
        background: rgba(255, 255, 255, 0.05);
        border: 1px solid rgba(255, 255, 255, 0.08);
        font-size: 12px;
        color: var(--muted);
      }

      .candidate-grid {
        display: grid;
        grid-template-columns: repeat(4, minmax(0, 1fr));
        gap: 14px;
      }

      .candidate-card {
        position: relative;
        border: 1px solid rgba(255, 255, 255, 0.08);
        border-radius: 18px;
        padding: 10px;
        background: rgba(255, 255, 255, 0.03);
        color: inherit;
        cursor: pointer;
        text-align: left;
        transition:
          transform 140ms ease,
          border-color 140ms ease,
          box-shadow 140ms ease,
          background 140ms ease;
      }

      .candidate-card:hover {
        transform: translateY(-2px);
        border-color: rgba(124, 231, 255, 0.4);
        box-shadow: 0 18px 32px rgba(0, 0, 0, 0.32);
      }

      .candidate-card.is-selected {
        border-color: rgba(124, 231, 255, 0.7);
        background:
          linear-gradient(180deg, rgba(124, 231, 255, 0.14), rgba(255, 255, 255, 0.03));
        box-shadow: 0 0 0 1px rgba(124, 231, 255, 0.25), 0 18px 32px rgba(0, 0, 0, 0.32);
      }

      .candidate-card.is-missing {
        opacity: 0.55;
        cursor: not-allowed;
      }

      .candidate-image-wrap {
        aspect-ratio: 1 / 1;
        border-radius: 14px;
        overflow: hidden;
        display: grid;
        place-items: center;
        background:
          linear-gradient(135deg, rgba(124, 231, 255, 0.08), rgba(255, 179, 71, 0.08)),
          linear-gradient(180deg, rgba(255, 255, 255, 0.04), rgba(255, 255, 255, 0.01));
      }

      .candidate-image-wrap img {
        width: 100%;
        height: 100%;
        object-fit: contain;
      }

      .missing-art {
        padding: 12px;
        color: var(--muted);
        font-size: 13px;
        text-align: center;
      }

      .candidate-meta {
        margin-top: 10px;
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 10px;
      }

      .candidate-label {
        font-weight: 700;
        font-size: 14px;
      }

      .candidate-flags {
        display: inline-flex;
        align-items: center;
        gap: 6px;
        color: var(--muted);
        font-size: 11px;
      }

      .selected-badge {
        position: absolute;
        top: 14px;
        right: 14px;
        padding: 5px 9px;
        border-radius: 999px;
        background: rgba(7, 17, 29, 0.78);
        border: 1px solid rgba(124, 231, 255, 0.4);
        color: var(--accent);
        font-size: 11px;
        font-weight: 700;
        letter-spacing: 0.08em;
        text-transform: uppercase;
      }

      .sidebar {
        position: sticky;
        top: 24px;
        align-self: start;
        padding: 18px;
        border-radius: 22px;
        border: 1px solid var(--stroke);
        background: var(--panel-strong);
        box-shadow: var(--shadow);
      }

      .sidebar h2 {
        margin: 0 0 8px;
        font-size: 24px;
      }

      .sidebar p {
        margin: 0 0 14px;
        color: var(--muted);
        line-height: 1.45;
      }

      .toolbar {
        display: grid;
        gap: 10px;
      }

      .copy-button {
        appearance: none;
        border: 0;
        border-radius: 14px;
        padding: 14px 16px;
        background: linear-gradient(135deg, var(--accent), #5ec7ff);
        color: #07111d;
        font-size: 15px;
        font-weight: 800;
        cursor: pointer;
        transition: transform 120ms ease, filter 120ms ease;
      }

      .copy-button:hover {
        transform: translateY(-1px);
        filter: brightness(1.04);
      }

      .ghost-button {
        appearance: none;
        border: 1px solid rgba(255, 255, 255, 0.12);
        border-radius: 14px;
        padding: 12px 14px;
        background: rgba(255, 255, 255, 0.04);
        color: var(--text);
        cursor: pointer;
      }

      .status-line {
        min-height: 20px;
        color: var(--success);
        font-size: 13px;
      }

      .selection-summary {
        margin: 16px 0 14px;
        padding: 12px 14px;
        border-radius: 16px;
        background: rgba(255, 255, 255, 0.03);
        border: 1px solid rgba(255, 255, 255, 0.06);
        color: var(--muted);
        line-height: 1.45;
      }

      .preview {
        margin: 0;
        padding: 14px;
        border-radius: 16px;
        background: #02050b;
        border: 1px solid rgba(255, 255, 255, 0.08);
        color: #cce4ff;
        font-family: "SFMono-Regular", "Menlo", monospace;
        font-size: 12px;
        line-height: 1.45;
        overflow: auto;
        max-height: min(70vh, 760px);
      }

      @media (max-width: 1240px) {
        .shell {
          grid-template-columns: 1fr;
        }

        .sidebar {
          position: static;
        }
      }

      @media (max-width: 1040px) {
        .candidate-grid {
          grid-template-columns: repeat(2, minmax(0, 1fr));
        }

        .block-header {
          flex-direction: column;
        }

        .block-stats {
          justify-content: flex-start;
        }
      }

      @media (max-width: 640px) {
        .shell {
          padding: 14px;
        }

        .hero,
        .block-panel,
        .sidebar {
          border-radius: 18px;
        }

        .candidate-grid {
          grid-template-columns: 1fr;
        }
      }
    </style>
  </head>
  <body>
    <div class="shell">
      <main class="main-column">
        <section class="hero">
          <span class="eyebrow">Review Pass</span>
          <h1>Square Block Candidate Wall</h1>
          <p>Select one sprite for each block family. The selection payload updates live in the right rail, and the copy button exports the exact JSON needed to capture your picks. All candidates were generated at 512x512 with no upscale and passed through the repo sprite transparency cleanup.</p>
          <div class="hero-meta">
            <span class="meta-chip">${reviewData.blockCount} block families</span>
            <span class="meta-chip">${reviewData.candidateCount} candidates each</span>
            <span class="meta-chip">Reference: ${reviewData.referenceImagePath}</span>
          </div>
        </section>
        <div id="block-list"></div>
      </main>
      <aside class="sidebar">
        <h2>Selection Payload</h2>
        <p>Every block starts on the first available candidate. Click any card to change the pick, then copy the JSON.</p>
        <div class="toolbar">
          <button class="copy-button" id="copy-selection" type="button">Copy Selection JSON</button>
          <button class="ghost-button" id="reset-selection" type="button">Reset To First Candidate</button>
          <div class="status-line" id="copy-status"></div>
        </div>
        <div class="selection-summary" id="selection-summary"></div>
        <pre class="preview" id="payload-preview"></pre>
      </aside>
    </div>
    <script>
      window.BLOCK_REVIEW_DATA = ${dataScript};
    </script>
    <script>
      const data = window.BLOCK_REVIEW_DATA;
      const selections = new Map();

      for (const block of data.blocks) {
        const defaultCandidate = block.candidates.find((candidate) => candidate.imageExists) || block.candidates[0];
        selections.set(block.id, defaultCandidate.id);
      }

      const blockList = document.getElementById("block-list");
      const payloadPreview = document.getElementById("payload-preview");
      const selectionSummary = document.getElementById("selection-summary");
      const copyStatus = document.getElementById("copy-status");

      function selectedCandidateFor(block) {
        const candidateId = selections.get(block.id);
        return block.candidates.find((candidate) => candidate.id === candidateId) || block.candidates[0];
      }

      function buildPayload() {
        const blocks = data.blocks.map((block) => {
          const candidate = selectedCandidateFor(block);
          return {
            id: block.id,
            symbol: block.symbol,
            name: block.name,
            kind: block.kind,
            hp: block.hp,
            score: block.score,
            propertyLabel: block.propertyLabel,
            propertySummary: block.propertySummary,
            selectedCandidateId: candidate.id,
            selectedCandidateLabel: candidate.label,
            selectedImagePath: candidate.repoPath,
            selectedManifestPath: candidate.manifestRepoPath,
          };
        });

        return {
          copiedAt: new Date().toISOString(),
          blockCount: blocks.length,
          blocks,
          selectionMap: Object.fromEntries(blocks.map((entry) => [entry.id, entry.selectedCandidateId])),
        };
      }

      function updateSidebar() {
        const payload = buildPayload();
        const selectedCount = payload.blocks.filter((entry) => entry.selectedCandidateId).length;
        selectionSummary.textContent = selectedCount + " of " + payload.blocks.length + " blocks currently selected. Output paths stay repo-relative so you can paste the JSON directly into follow-up tooling or chat.";
        payloadPreview.textContent = JSON.stringify(payload, null, 2);
      }

      function renderBlocks() {
        blockList.innerHTML = data.blocks.map((block) => {
          const stats = [
            "Symbol " + block.symbol,
            "HP " + block.hp,
            "Score " + block.score,
            block.kind.toUpperCase()
          ].map((value) => '<span class="stat-pill">' + value + "</span>").join("");

          const cards = block.candidates.map((candidate) => {
            const selected = candidate.id === selections.get(block.id);
            const missingClass = candidate.imageExists ? "" : " is-missing";
            const selectedClass = selected ? " is-selected" : "";
            const selectedBadge = selected ? '<span class="selected-badge">Pick</span>' : "";
            const image = candidate.imageExists
              ? '<img src="' + candidate.imageSrc + '" alt="' + block.name + " " + candidate.label + '">'
              : '<div class="missing-art">Missing output</div>';
            const flags = [];
            if (candidate.alphaCleanup) {
              flags.push("alpha cleanup");
            }
            if (candidate.jobId) {
              flags.push(candidate.jobId.slice(0, 8));
            }

            return [
              '<button class="candidate-card' + selectedClass + missingClass + '" type="button" data-block-id="' + block.id + '" data-candidate-id="' + candidate.id + '" ' + (candidate.imageExists ? "" : "disabled") + '>',
              selectedBadge,
              '<div class="candidate-image-wrap">' + image + "</div>",
              '<div class="candidate-meta">',
              '<span class="candidate-label">' + candidate.label + "</span>",
              '<span class="candidate-flags">' + flags.join(" • ") + "</span>",
              "</div>",
              "</button>"
            ].join("");
          }).join("");

          return [
            '<section class="block-panel">',
            '<div class="block-header">',
            '<div>',
            '<h2 class="block-title">' + block.name + "</h2>",
            '<p class="block-subtitle"><strong>' + block.propertyLabel + ".</strong> " + block.propertySummary + "</p>",
            "</div>",
            '<div class="block-stats">' + stats + "</div>",
            "</div>",
            '<div class="candidate-grid">' + cards + "</div>",
            "</section>"
          ].join("");
        }).join("");

        document.querySelectorAll(".candidate-card").forEach((card) => {
          card.addEventListener("click", () => {
            selections.set(card.dataset.blockId, card.dataset.candidateId);
            renderBlocks();
            updateSidebar();
          });
        });
      }

      async function copyPayload() {
        const text = JSON.stringify(buildPayload(), null, 2);
        try {
          if (navigator.clipboard && navigator.clipboard.writeText) {
            await navigator.clipboard.writeText(text);
          } else {
            const textarea = document.createElement("textarea");
            textarea.value = text;
            textarea.setAttribute("readonly", "true");
            textarea.style.position = "fixed";
            textarea.style.opacity = "0";
            document.body.appendChild(textarea);
            textarea.select();
            document.execCommand("copy");
            textarea.remove();
          }
          copyStatus.textContent = "Selection JSON copied to the clipboard.";
        } catch (error) {
          copyStatus.textContent = "Copy failed. Select the JSON preview manually if your browser blocks clipboard access.";
        }
      }

      document.getElementById("copy-selection").addEventListener("click", copyPayload);
      document.getElementById("reset-selection").addEventListener("click", () => {
        for (const block of data.blocks) {
          const defaultCandidate = block.candidates.find((candidate) => candidate.imageExists) || block.candidates[0];
          selections.set(block.id, defaultCandidate.id);
        }
        copyStatus.textContent = "Selection reset to the first available candidate for every block.";
        renderBlocks();
        updateSidebar();
      });

      renderBlocks();
      updateSidebar();
    </script>
  </body>
</html>
`;
}

async function main() {
  const options = parseArgs(process.argv.slice(2));
  if (options.help) {
    usage();
    return;
  }

  const catalog = await loadCatalog();
  const requested = new Set(options.only);
  const blocks = requested.size === 0
    ? catalog.blocks
    : catalog.blocks.filter((block) => requested.has(block.id.toLowerCase()) || requested.has(block.symbol.toLowerCase()));

  if (blocks.length === 0) {
    throw new Error("No matching blocks found for --only.");
  }

  if (!options.reviewOnly) {
    const tasks = [];
    for (const spec of blocks) {
      for (let candidateIndex = 0; candidateIndex < options.count; candidateIndex += 1) {
        tasks.push({ spec, candidateIndex });
      }
    }

    let completed = 0;
    try {
      await runPool(tasks, options.concurrency, async (task) => {
        completed += 1;
        await generateCandidate(task.spec, task.candidateIndex, options, completed, tasks.length);
      });
    } catch (error) {
      const taskLabel = error.task ? `${error.task.spec.id} candidate ${error.task.candidateIndex + 1}` : "unknown task";
      throw new Error(`Block generation failed for ${taskLabel}: ${error.message}`);
    }
  }

  await ensureDefaultSelections(blocks, options.count, options.force);
  const reviewData = await buildReviewArtifacts(
    {
      ...catalog,
      blocks,
    },
    options.count,
  );

  console.log(JSON.stringify({
    ok: true,
    blockCount: reviewData.blockCount,
    candidateCount: reviewData.candidateCount,
    reviewHtml: REVIEW_HTML_PATH,
    reviewData: REVIEW_DATA_PATH,
  }, null, 2));
}

main().catch((error) => {
  console.error(error.stack || error.message);
  process.exit(1);
});
