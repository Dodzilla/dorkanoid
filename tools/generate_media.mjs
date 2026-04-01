#!/usr/bin/env node

import fs from "node:fs/promises";
import path from "node:path";

function parseArgs(argv) {
  const options = {
    type: "",
    prompt: "",
    out: "",
    name: "",
  };

  for (let index = 0; index < argv.length; index += 1) {
    const arg = argv[index];
    switch (arg) {
      case "--type":
        options.type = argv[index + 1] ?? "";
        index += 1;
        break;
      case "--prompt":
        options.prompt = argv[index + 1] ?? "";
        index += 1;
        break;
      case "--out":
        options.out = argv[index + 1] ?? "";
        index += 1;
        break;
      case "--name":
        options.name = argv[index + 1] ?? "";
        index += 1;
        break;
      case "--help":
      case "-h":
        options.help = true;
        break;
      default:
        throw new Error(`Unknown option: ${arg}`);
    }
  }

  return options;
}

function slugify(value) {
  return String(value)
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "") || "generated-asset";
}

function typeToTask(type) {
  switch (type) {
    case "music":
      return "music.generate";
    case "sfx":
      return "sound.generate";
    default:
      return "image.generate";
  }
}

function placeholderExtension(type) {
  if (type === "music" || type === "sfx") {
    return "json";
  }
  return "svg";
}

function escapeText(value) {
  return String(value)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function buildPlaceholderContents(type, prompt) {
  if (type === "music" || type === "sfx") {
    return `${JSON.stringify({
      kind: type,
      prompt,
      note: "Placeholder file generated locally. Replace this with an externally generated asset from your development agent workflow.",
    }, null, 2)}\n`;
  }

  return `<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024" fill="none">
  <rect width="1024" height="1024" rx="64" fill="#07111F"/>
  <rect x="72" y="72" width="880" height="880" rx="44" fill="#101828" stroke="#98E2C6" stroke-opacity="0.24" stroke-width="4"/>
  <circle cx="786" cy="286" r="92" fill="#F79009"/>
  <rect x="180" y="228" width="420" height="112" rx="22" fill="#98E2C6"/>
  <rect x="180" y="390" width="664" height="80" rx="18" fill="#1D2939"/>
  <rect x="180" y="500" width="560" height="80" rx="18" fill="#243B53"/>
  <text x="180" y="700" fill="#EFF7F6" font-family="Trebuchet MS, sans-serif" font-size="48" font-weight="700">${escapeText(type)}</text>
  <text x="180" y="764" fill="#B9C7D5" font-family="Trebuchet MS, sans-serif" font-size="28">${escapeText(prompt)}</text>
</svg>`;
}

async function writeManifest(outDir, baseName, manifest) {
  const manifestPath = path.join(outDir, `${baseName}-manifest.json`);
  await fs.writeFile(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`, "utf8");
  return manifestPath;
}

async function main() {
  const options = parseArgs(process.argv.slice(2));
  if (options.help || !options.type || !options.prompt || !options.out) {
    console.log("Usage: ./scripts/generate_media.sh --type <sprite|background|ui|music|sfx> --prompt <text> --out <dir> [--name <base-name>]");
    process.exit(options.help ? 0 : 1);
  }

  const useMock = String(process.env.KILLATAMATA_USE_MOCK ?? "true").toLowerCase() !== "false";
  const outDir = path.resolve(options.out);
  const baseName = options.name ? slugify(options.name) : `${slugify(options.type)}-${Date.now()}`;

  await fs.mkdir(outDir, { recursive: true });

  const extension = placeholderExtension(options.type);
  const outputPath = path.join(outDir, `${baseName}.${extension}`);
  await fs.writeFile(outputPath, buildPlaceholderContents(options.type, options.prompt), "utf8");

  const helperMode = useMock ? "local_placeholder" : "external_agent_expected";
  const manifestPath = await writeManifest(outDir, baseName, {
    requestedAt: new Date().toISOString(),
    useMock,
    helperMode,
    type: options.type,
    prompt: options.prompt,
    task: typeToTask(options.type),
    outputPath,
    note: "This helper does not call the KillaTamata Jobs API. Use your development agent skill to generate the real asset, then replace the placeholder file if needed.",
  });

  console.log(JSON.stringify({
    ok: true,
    helperMode,
    manifestPath,
    outputPath,
  }, null, 2));
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});
