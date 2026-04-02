#!/usr/bin/env node

import { spawn } from "node:child_process";
import crypto from "node:crypto";
import fs from "node:fs/promises";
import os from "node:os";
import path from "node:path";

const DEFAULT_API_BASE = "https://api.killatamata.com";

function parseArgs(argv) {
  const options = {
    type: "",
    prompt: "",
    out: "",
    name: "",
    editSource: "",
    tags: "",
    lyrics: "",
    aspectRatio: "",
    outputFormat: "",
    quality: "",
    qualityPreset: "",
    durationSeconds: 0,
    width: 0,
    height: 0,
    bpm: 0,
    timeoutSeconds: 900,
    reference: [],
    noWait: false,
    highDetail: false,
    upscale: false,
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
      case "--edit-source":
        options.editSource = argv[index + 1] ?? "";
        index += 1;
        break;
      case "--tags":
        options.tags = argv[index + 1] ?? "";
        index += 1;
        break;
      case "--lyrics":
        options.lyrics = argv[index + 1] ?? "";
        index += 1;
        break;
      case "--aspect-ratio":
        options.aspectRatio = argv[index + 1] ?? "";
        index += 1;
        break;
      case "--output-format":
        options.outputFormat = argv[index + 1] ?? "";
        index += 1;
        break;
      case "--quality":
        options.quality = argv[index + 1] ?? "";
        index += 1;
        break;
      case "--quality-preset":
        options.qualityPreset = argv[index + 1] ?? "";
        index += 1;
        break;
      case "--duration-seconds":
        options.durationSeconds = Number.parseInt(argv[index + 1] ?? "0", 10);
        index += 1;
        break;
      case "--width":
        options.width = Number.parseInt(argv[index + 1] ?? "0", 10);
        index += 1;
        break;
      case "--height":
        options.height = Number.parseInt(argv[index + 1] ?? "0", 10);
        index += 1;
        break;
      case "--bpm":
        options.bpm = Number.parseInt(argv[index + 1] ?? "0", 10);
        index += 1;
        break;
      case "--timeout-seconds":
        options.timeoutSeconds = Number.parseInt(argv[index + 1] ?? "900", 10);
        index += 1;
        break;
      case "--reference":
        options.reference.push(argv[index + 1] ?? "");
        index += 1;
        break;
      case "--no-wait":
        options.noWait = true;
        break;
      case "--high-detail":
        options.highDetail = true;
        break;
      case "--upscale":
        options.upscale = true;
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

function usage() {
  console.log(
    [
      "Usage:",
      "  ./scripts/generate_media.sh --type <sprite|background|ui|music|sfx> --prompt <text> --out <dir> [options]",
      "",
      "Common options:",
      "  --name <filename>             Stable output filename; extension is respected when supplied",
      "  --reference <path>            Reference image path; may be supplied multiple times",
      "  --edit-source <path>          Use KT image.edit with this source image instead of image.generate",
      "  --timeout-seconds <seconds>   Poll timeout for real KT jobs (default: 900)",
      "  --no-wait                     Submit the KT job and return after creation",
      "",
      "Image options:",
      "  --aspect-ratio <ratio>        For example 16:9 or 1:1",
      "  --width <px> --height <px>    Explicit dimensions for KT image jobs",
      "  --output-format <fmt>         webp, png, or jpg",
      "  --high-detail                 Request KT high-detail image mode",
      "  --upscale                     Request KT 1.5x upscale",
      "",
      "Music options:",
      "  --tags <text>                 Tag string for ace.step.create",
      "  --lyrics <text>               Sectioned lyrics or instrumental cue sheet",
      "  --duration-seconds <n>        15..240",
      "  --quality <value>             96k, 128k, or 192k",
      "  --quality-preset <value>      default or high_quality",
      "  --bpm <n>                     40..240",
      "",
      "SFX options:",
      "  --duration-seconds <n>        1..30",
      "  --quality <value>             96k, 128k, or 192k",
    ].join("\n"),
  );
}

function slugify(value) {
  return String(value)
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "") || "generated-asset";
}

function sanitizeStem(value) {
  return String(value)
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9_]+/g, "_")
    .replace(/^_+|_+$/g, "") || "generated_asset";
}

function parseOutputName(name, type) {
  const safeName = String(name ?? "").trim();
  if (!safeName) {
    return {
      stem: `${slugify(type)}-${Date.now()}`,
      requestedExtension: "",
      filename: "",
    };
  }

  const parsed = path.parse(safeName);
  return {
    stem: sanitizeStem(parsed.name || safeName),
    requestedExtension: parsed.ext.replace(/^\./u, "").toLowerCase(),
    filename: safeName,
  };
}

function typeToTask(options) {
  if (options.editSource) {
    return "image.edit";
  }

  switch (options.type) {
    case "music":
      return "ace.step.create";
    case "sfx":
      return "moss.sound.effect";
    default:
      return "image.generate";
  }
}

function defaultImageFormat(type) {
  switch (type) {
    case "background":
      return "webp";
    case "ui":
    case "sprite":
    default:
      return "webp";
  }
}

function defaultImageAspect(type) {
  switch (type) {
    case "background":
      return "16:9";
    default:
      return "1:1";
  }
}

function placeholderExtension(type, requestedExtension) {
  if (requestedExtension) {
    return requestedExtension;
  }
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
      note: "Placeholder file generated locally. Replace this with an authenticated KillaTamata asset run.",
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

function mimeTypeFromPath(filePath) {
  const extension = path.extname(filePath).replace(/^\./u, "").toLowerCase();
  switch (extension) {
    case "png":
      return "image/png";
    case "jpg":
    case "jpeg":
      return "image/jpeg";
    case "webp":
      return "image/webp";
    default:
      throw new Error(`Unsupported reference image type for ${filePath}`);
  }
}

async function buildReferenceImages(referencePaths) {
  const images = [];
  for (const referencePath of referencePaths.filter(Boolean)) {
    const absolutePath = path.resolve(referencePath);
    const bytes = await fs.readFile(absolutePath);
    images.push({
      dataBase64: bytes.toString("base64"),
      mimeType: mimeTypeFromPath(absolutePath),
    });
  }
  return images;
}

async function buildInlineImage(imagePath) {
  const absolutePath = path.resolve(imagePath);
  const tempRoot = await fs.mkdtemp(path.join(os.tmpdir(), "dorkanoid-edit-source-"));
  const preparedPath = path.join(tempRoot, "prepared-source.png");
  await runCommand("python3", [
    path.join(path.dirname(new URL(import.meta.url).pathname), "prepare_edit_source.py"),
    absolutePath,
    preparedPath,
  ]);
  const bytes = await fs.readFile(preparedPath);
  return {
    dataBase64: bytes.toString("base64"),
    mimeType: "image/png",
  };
}

function ensureEvenDimensions(options) {
  if (options.editSource) {
    if (options.width || options.height) {
      throw new Error("KT image.edit derives resolution from the source image. Do not pass --width/--height.");
    }
    return;
  }

  if ((options.width && !options.height) || (!options.width && options.height)) {
    throw new Error("Image jobs require both --width and --height when either is supplied.");
  }
}

function buildLyricsFallback(prompt) {
  const safePrompt = String(prompt).trim() || "Instrumental arcade theme";
  return [
    "[Intro]",
    "instrumental only",
    "[Loop]",
    `${safePrompt}`,
    "[Bridge]",
    "instrumental only",
    "[Outro]",
    "instrumental only",
  ].join("\n");
}

function buildInput(options, referenceImages, requestedExtension, sourceImage) {
  ensureEvenDimensions(options);

  if (options.type === "music") {
    return {
      tags: options.tags || options.prompt,
      lyrics: options.lyrics || buildLyricsFallback(options.prompt),
      qualityPreset: options.qualityPreset || "high_quality",
      durationSeconds: options.durationSeconds || 72,
      quality: options.quality || "192k",
      bpm: options.bpm || 132,
      language: "en",
    };
  }

  if (options.type === "sfx") {
    return {
      prompt: options.prompt,
      durationSeconds: options.durationSeconds || 3,
      quality: options.quality || "128k",
    };
  }

  const input = {
    prompt: options.prompt,
  };

  if (!options.editSource) {
    input.aspectRatio = options.aspectRatio || defaultImageAspect(options.type);
  }

  if (requestedExtension) {
    input.outputFormat = requestedExtension;
  } else if (options.outputFormat) {
    input.outputFormat = options.outputFormat;
  } else {
    input.outputFormat = defaultImageFormat(options.type);
  }

  if (referenceImages.length > 0) {
    input.referenceImages = referenceImages;
  }
  if (sourceImage) {
    input.sourceImage = sourceImage;
  }
  if (!options.editSource && options.width > 0 && options.height > 0) {
    input.width = options.width;
    input.height = options.height;
  }
  if (options.highDetail) {
    input.highDetail = true;
  }
  if (!options.editSource && options.upscale) {
    input.upscale = true;
  }

  return input;
}

function sanitizeInputForManifest(input) {
  const clone = structuredClone(input);
  if (Array.isArray(clone.referenceImages)) {
    clone.referenceImages = clone.referenceImages.map((image) => ({
      mimeType: image.mimeType,
      inlineBase64Bytes: image.dataBase64 ? image.dataBase64.length : 0,
    }));
  }
  return clone;
}

async function parseJsonSafe(response) {
  const text = await response.text();
  if (!text.trim()) {
    return {};
  }
  try {
    return JSON.parse(text);
  } catch {
    return { rawText: text };
  }
}

function resolveJobId(payload) {
  return (
    payload.jobId ||
    payload.externalJobId ||
    payload.id ||
    payload.result?.jobId ||
    payload.result?.externalJobId ||
    ""
  );
}

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

async function submitMediaJob({ apiBase, apiKey, task, input, idempotencyKey }) {
  const payload = {
    task,
    input,
    idempotencyKey,
  };

  const response = await fetch(`${apiBase}/api/v1/media/jobs`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${apiKey}`,
      "Content-Type": "application/json",
      "X-Idempotency-Key": idempotencyKey,
    },
    body: JSON.stringify(payload),
  });
  const result = await parseJsonSafe(response);

  if (!response.ok) {
    throw new Error(
      `KT job submit failed (${response.status}): ${String(result.details || result.error || "Unknown error")}`,
    );
  }

  const jobId = resolveJobId(result);
  if (!jobId) {
    throw new Error(`KT job submit succeeded but no job id was returned: ${JSON.stringify(result)}`);
  }

  return {
    jobId,
    submitPayload: result,
  };
}

async function pollMediaJob({ apiBase, apiKey, jobId, timeoutSeconds }) {
  const timeoutAt = Date.now() + timeoutSeconds * 1000;

  while (Date.now() < timeoutAt) {
    const response = await fetch(`${apiBase}/api/v1/media/jobs?jobId=${encodeURIComponent(jobId)}&includeDetails=1`, {
      headers: {
        Authorization: `Bearer ${apiKey}`,
      },
    });
    const payload = await parseJsonSafe(response);

    if (!response.ok) {
      throw new Error(
        `KT job poll failed (${response.status}): ${String(payload.details || payload.error || "Unknown error")}`,
      );
    }

    const status = String(payload.status || "");
    if (status === "completed") {
      return payload;
    }
    if (status === "failed" || status === "canceled" || status === "cancelled") {
      throw new Error(`KT job ${jobId} ended with status ${status}: ${String(payload.details || payload.error || "")}`);
    }

    await sleep(5000);
  }

  throw new Error(`Timed out waiting for KT job ${jobId} after ${timeoutSeconds} seconds.`);
}

function extensionFromContentType(contentType) {
  const normalized = String(contentType || "").split(";")[0].trim().toLowerCase();
  switch (normalized) {
    case "image/webp":
      return "webp";
    case "image/png":
      return "png";
    case "image/jpeg":
      return "jpg";
    case "audio/ogg":
      return "ogg";
    case "audio/mpeg":
    case "audio/mp3":
      return "mp3";
    case "audio/wav":
    case "audio/x-wav":
    case "audio/wave":
      return "wav";
    case "audio/flac":
    case "audio/x-flac":
      return "flac";
    default:
      return "";
  }
}

function extensionFromUrl(url) {
  const pathname = new URL(url).pathname;
  return path.extname(pathname).replace(/^\./u, "").toLowerCase();
}

async function downloadFile(url, filePath) {
  const response = await fetch(url);
  if (!response.ok) {
    throw new Error(`Unable to download KT output (${response.status}) from ${url}`);
  }

  const bytes = Buffer.from(await response.arrayBuffer());
  await fs.writeFile(filePath, bytes);
  return response.headers.get("content-type") || "";
}

async function runFfmpeg(args) {
  await new Promise((resolve, reject) => {
    const child = spawn("ffmpeg", args, {
      stdio: "ignore",
    });
    child.on("error", reject);
    child.on("exit", (code) => {
      if (code === 0) {
        resolve();
        return;
      }
      reject(new Error(`ffmpeg exited with code ${code}`));
    });
  });
}

async function runCommand(command, args) {
  return await new Promise((resolve, reject) => {
    let stdout = "";
    let stderr = "";
    const child = spawn(command, args, {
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
      reject(new Error(`${command} exited with code ${code}: ${stderr}`));
    });
  });
}

async function fileHasAlpha(filePath) {
  const result = await runCommand("sips", ["-g", "hasAlpha", filePath]);
  return /hasAlpha:\s+yes/iu.test(result.stdout);
}

async function postprocessSprite(inputPath, outputPath) {
  const args = [
    path.join(path.dirname(new URL(import.meta.url).pathname), "postprocess_sprite.py"),
    inputPath,
    outputPath,
  ];

  if (process.env.POSTPROCESS_PADDING_RATIO) {
    args.push("--padding-ratio", process.env.POSTPROCESS_PADDING_RATIO);
  }
  if (process.env.POSTPROCESS_BACKGROUND_LUMA_MIN) {
    args.push("--background-luma-min", process.env.POSTPROCESS_BACKGROUND_LUMA_MIN);
  }
  if (process.env.POSTPROCESS_BACKGROUND_CHROMA_MAX) {
    args.push("--background-chroma-max", process.env.POSTPROCESS_BACKGROUND_CHROMA_MAX);
  }

  await runCommand("python3", args);
}

async function downloadOutput({
  completedPayload,
  outDir,
  outputName,
  requestedExtension,
  type,
}) {
  const outputUrls = Array.isArray(completedPayload.downloadableOutputUrls) && completedPayload.downloadableOutputUrls.length > 0
    ? completedPayload.downloadableOutputUrls
    : Array.isArray(completedPayload.expectedOutputUrls) && completedPayload.expectedOutputUrls.length > 0
      ? completedPayload.expectedOutputUrls
      : [];

  if (outputUrls.length === 0) {
    throw new Error("KT job completed without a downloadable output URL.");
  }

  const primaryUrl = String(outputUrls[0]);
  const tempRoot = await fs.mkdtemp(path.join(os.tmpdir(), "dorkanoid-media-"));
  const contentType = await downloadFile(primaryUrl, path.join(tempRoot, "download.bin"));
  const downloadedExtension = extensionFromContentType(contentType) || extensionFromUrl(primaryUrl) || (type === "sfx" || type === "music" ? "wav" : "webp");
  const downloadedPath = path.join(tempRoot, `download.${downloadedExtension}`);
  await fs.rename(path.join(tempRoot, "download.bin"), downloadedPath);

  if (type === "music" || type === "sfx") {
    const finalExtension = requestedExtension || "mp3";
    const finalPath = path.join(outDir, `${outputName}.${finalExtension}`);

    if (downloadedExtension === finalExtension) {
      await fs.copyFile(downloadedPath, finalPath);
      return {
        outputPath: finalPath,
        sourcePath: downloadedPath,
        downloadedExtension,
        converted: false,
      };
    }

    if (finalExtension === "wav") {
      await runFfmpeg([
        "-y",
        "-i",
        downloadedPath,
        "-c:a",
        "pcm_s16le",
        finalPath,
      ]);
      return {
        outputPath: finalPath,
        sourcePath: downloadedPath,
        downloadedExtension,
        converted: true,
      };
    }

    if (finalExtension === "mp3") {
      await runFfmpeg([
        "-y",
        "-i",
        downloadedPath,
        "-c:a",
        "libmp3lame",
        "-q:a",
        "2",
        finalPath,
      ]);
      return {
        outputPath: finalPath,
        sourcePath: downloadedPath,
        downloadedExtension,
        converted: true,
      };
    }

    if (finalExtension === "ogg" && downloadedExtension === "opus") {
      await fs.copyFile(downloadedPath, finalPath);
      return {
        outputPath: finalPath,
        sourcePath: downloadedPath,
        downloadedExtension,
        converted: false,
      };
    }

    await fs.copyFile(downloadedPath, finalPath);
    return {
      outputPath: finalPath,
      sourcePath: downloadedPath,
      downloadedExtension,
      converted: false,
    };
  }

  const cleanupCandidate = type !== "background" && type !== "ui";
  const alphaDetected = cleanupCandidate ? await fileHasAlpha(downloadedPath) : false;
  const shouldPostprocessSprite = cleanupCandidate;
  const finalExtension = shouldPostprocessSprite ? (requestedExtension || "png") : (requestedExtension || downloadedExtension || "webp");
  const finalPath = path.join(outDir, `${outputName}.${finalExtension}`);

  if (shouldPostprocessSprite) {
    await postprocessSprite(downloadedPath, finalPath);
  } else {
    await fs.copyFile(downloadedPath, finalPath);
  }

  return {
    outputPath: finalPath,
    sourcePath: downloadedPath,
    downloadedExtension,
    converted: shouldPostprocessSprite,
    alphaCleanup: shouldPostprocessSprite && !alphaDetected,
  };
}

async function writeMockOutput({ options, outDir, nameInfo }) {
  const extension = placeholderExtension(options.type, nameInfo.requestedExtension);
  const baseName = nameInfo.stem;
  const outputPath = path.join(outDir, `${baseName}.${extension}`);
  await fs.writeFile(outputPath, buildPlaceholderContents(options.type, options.prompt), "utf8");

  const manifestPath = await writeManifest(outDir, baseName, {
    requestedAt: new Date().toISOString(),
    useMock: true,
    helperMode: "local_placeholder",
    type: options.type,
    prompt: options.prompt,
    task: typeToTask(options),
    outputPath,
    note: "Mock mode stayed local. Set KILLATAMATA_USE_MOCK=false and provide KILLATAMATA_API_KEY for real media jobs.",
  });

  return {
    helperMode: "local_placeholder",
    outputPath,
    manifestPath,
  };
}

async function writeRealOutput({ options, outDir, nameInfo }) {
  const apiBase = String(process.env.KILLATAMATA_API_BASE || DEFAULT_API_BASE).replace(/\/+$/u, "");
  const apiKey = String(process.env.KILLATAMATA_API_KEY || "").trim();
  if (!apiKey) {
    throw new Error("KILLATAMATA_API_KEY is required when KILLATAMATA_USE_MOCK=false.");
  }

  const referenceImages = await buildReferenceImages(options.reference);
  const sourceImage = options.editSource ? await buildInlineImage(options.editSource) : null;
  const requestedExtension = nameInfo.requestedExtension || options.outputFormat || "";
  const task = typeToTask(options);
  const input = buildInput(options, referenceImages, requestedExtension, sourceImage);
  const idempotencyKey = `dorkanoid-${slugify(nameInfo.stem || options.type)}-${crypto.createHash("sha1").update(JSON.stringify({
    task,
    input,
  })).digest("hex").slice(0, 10)}`;

  const submit = await submitMediaJob({
    apiBase,
    apiKey,
    task,
    input,
    idempotencyKey,
  });

  let outputPath = "";
  let completedPayload = null;
  let downloadInfo = null;

  if (!options.noWait) {
    completedPayload = await pollMediaJob({
      apiBase,
      apiKey,
      jobId: submit.jobId,
      timeoutSeconds: options.timeoutSeconds,
    });
    downloadInfo = await downloadOutput({
      completedPayload,
      outDir,
      outputName: nameInfo.stem,
      requestedExtension: nameInfo.requestedExtension || options.outputFormat,
      type: options.type,
    });
    outputPath = downloadInfo.outputPath;
  }

  const manifestPath = await writeManifest(outDir, nameInfo.stem, {
    requestedAt: new Date().toISOString(),
    useMock: false,
    helperMode: options.noWait ? "killatamata_submitted" : "killatamata_completed",
    apiBase,
    type: options.type,
    task,
    prompt: options.prompt,
    request: {
      input: sanitizeInputForManifest(input),
      idempotencyKey,
      referenceCount: referenceImages.length,
    },
    jobId: submit.jobId,
    submitPayload: submit.submitPayload,
    pollPayload: completedPayload,
    outputPath,
    download: downloadInfo,
  });

  return {
    helperMode: options.noWait ? "killatamata_submitted" : "killatamata_completed",
    jobId: submit.jobId,
    outputPath,
    manifestPath,
  };
}

async function main() {
  const options = parseArgs(process.argv.slice(2));
  if (options.help || !options.type || !options.prompt || !options.out) {
    usage();
    process.exit(options.help ? 0 : 1);
  }

  const outDir = path.resolve(options.out);
  const nameInfo = parseOutputName(options.name || "", options.type);
  await fs.mkdir(outDir, { recursive: true });

  const useMock = String(process.env.KILLATAMATA_USE_MOCK ?? "true").toLowerCase() !== "false";
  const result = useMock
    ? await writeMockOutput({ options, outDir, nameInfo })
    : await writeRealOutput({ options, outDir, nameInfo });

  console.log(JSON.stringify({
    ok: true,
    ...result,
  }, null, 2));
}

main().catch((error) => {
  console.error(error.stack || error.message);
  process.exit(1);
});
