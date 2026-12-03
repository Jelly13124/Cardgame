// Node 22+, Chrome/Edge and Three.js r170:
// node tools/siege_breaker_threejs/render.mjs --three /path/to/three.module.js
// Pass --chrome /path/to/chrome when Chrome isn't installed in its usual location.
import { spawn } from "node:child_process";
import { once } from "node:events";
import { existsSync } from "node:fs";
import { mkdir, mkdtemp, readFile, rm, writeFile } from "node:fs/promises";
import { createServer } from "node:http";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { parseArgs } from "node:util";

const { values } = parseArgs({
  options: {
    three: { type: "string" },
    chrome: { type: "string" },
    scene: { type: "string" },
    output: { type: "string" },
  },
});
const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, "../..");
const stageSize = 384;
const output = path.resolve(values.output ?? path.join(root, "tests/fixtures/siege_breaker_threejs/attack.png"));

function findChrome() {
  const options = [
    values.chrome, process.env.CHROME_BIN,
    "C:/Program Files/Google/Chrome/Application/chrome.exe",
    "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    "/usr/bin/google-chrome", "/usr/bin/chromium",
  ];
  const browser = options.find(candidate => candidate && existsSync(candidate));
  if (!browser) throw new Error("Pass --chrome with the path to Chrome or Edge.");
  return browser;
}

const chrome = findChrome();
const three = values.three ?? process.env.THREE_MODULE;
if (!three) throw new Error("Pass --three with the local Three.js r170 three.module.js.");

const browserScript = `
  import * as THREE from "/three.mjs";
  import { makeShot } from "/scene.mjs";
  async function exportAttack() {
    const renderer = new THREE.WebGLRenderer({
      alpha: true, antialias: true, preserveDrawingBuffer: true, premultipliedAlpha: true
    });
    renderer.setPixelRatio(2);
    renderer.setSize(${stageSize}, ${stageSize}, false);
    renderer.setClearColor(0x000000, 0);
    renderer.outputColorSpace = THREE.SRGBColorSpace;
    const texture = await new THREE.TextureLoader().loadAsync("/rest.png");
    texture.colorSpace = THREE.SRGBColorSpace;
    const { scene, camera, setPose } = await makeShot(THREE, texture);

    const cell = ${stageSize};
    const atlas = document.createElement("canvas");
    atlas.width = cell * 4;
    atlas.height = cell * 2;
    const ctx = atlas.getContext("2d");
    ctx.imageSmoothingQuality = "high";
    for (let i = 0; i < 8; i++) {
      await setPose(i);
      renderer.render(scene, camera);
      ctx.drawImage(renderer.domElement, (i % 4) * cell, Math.floor(i / 4) * cell, cell, cell);
    }
    const png = await new Promise(resolve => atlas.toBlob(resolve, "image/png"));
    const response = await fetch("/atlas.png", { method: "POST", body: png });
    if (!response.ok) throw new Error("PNG transfer failed.");
    renderer.dispose();
  }
  exportAttack().catch(error => fetch("/error", {method:"POST",body:error.stack ?? String(error)}));
`;

const sources = new Map([
  ["/", ["text/html", '<meta charset="utf-8"><script type="module" src="/render.mjs"></script>']],
  ["/render.mjs", ["text/javascript", browserScript]],
  ["/three.mjs", ["text/javascript", await readFile(three)]],
  ["/scene.mjs", ["text/javascript", await readFile(values.scene ?? path.join(here, "scene.mjs"))]],
  ["/rest.png", ["image/png", await readFile(path.join(root, "battle_scene/assets/images/enemies/siege_breaker/attack/siege_breaker_attack_0.png"))]],
]);
const result = Promise.withResolvers();
const server = createServer(async (req, res) => {
  try {
    const source = sources.get(req.url);
    if (req.method === "GET" && source) {
      res.writeHead(200, {"Content-Type": source[0]}).end(source[1]);
      return;
    }
    if (req.method !== "POST" || !["/error", "/atlas.png"].includes(req.url)) {
      res.writeHead(404).end();
      return;
    }
    const chunks = [];
    let size = 0;
    for await (const chunk of req) {
      size += chunk.length;
      if (size > 8 * 1024 * 1024) throw new Error("Unexpectedly large response from renderer.");
      chunks.push(chunk);
    }
    const data = Buffer.concat(chunks);
    if (req.url === "/error") throw new Error(data.toString());
    if (data.toString("ascii", 1, 4) !== "PNG" ||
        data.readUInt32BE(16) !== 4 * stageSize || data.readUInt32BE(20) !== 2 * stageSize) {
      throw new Error("Renderer returned an invalid atlas.");
    }
    res.writeHead(200).end();
    result.resolve(data);
  } catch (error) {
    res.writeHead(500).end();
    result.reject(error);
  }
});

const profile = await mkdtemp(path.join(os.tmpdir(), "gcb-siege-chrome-"));
let browser;
let timeout;
try {
  server.listen(0, "127.0.0.1");
  await once(server, "listening");
  const url = `http://127.0.0.1:${server.address().port}`;
  browser = spawn(chrome, [
    "--headless=new", "--no-first-run", "--no-default-browser-check", "--disable-background-networking",
    "--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader",
    `--user-data-dir=${profile}`, url,
  ], { windowsHide: true, stdio: ["ignore", "ignore", "pipe"] });
  let diagnostics = "";
  browser.stderr.on("data", chunk => { diagnostics = (diagnostics + chunk).slice(-1600); });
  browser.on("error", result.reject);
  browser.on("exit", code => result.reject(new Error(`Chrome exited (${code}): ${diagnostics}`)));
  timeout = setTimeout(() => result.reject(new Error(`Render timed out: ${diagnostics}`)), 45000);
  const atlas = await result.promise;
  await mkdir(path.dirname(output), {recursive: true});
  await writeFile(output, atlas);
  console.log(`Wrote eight 384×384 frames to ${output}`);
} finally {
  clearTimeout(timeout);
  server.close();
  if (browser && browser.exitCode === null && !browser.killed) {
    const stopped = once(browser, "exit").catch(() => {});
    browser.kill();
    await stopped;
  }
  if (path.dirname(profile) === path.resolve(os.tmpdir()) && path.basename(profile).startsWith("gcb-siege-chrome-")) {
    await rm(profile, { recursive: true, force: true, maxRetries: 4, retryDelay: 200 }).catch(() => {});
  }
}
