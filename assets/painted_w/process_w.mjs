import http from "node:http";
import fs from "node:fs";
import path from "node:path";
import os from "node:os";
import { spawn } from "node:child_process";

const OUT_DIR = path.resolve("assets/painted_w");
const RAW_DIR = path.join(OUT_DIR, "raw");
const CUTOUT_FILES = [
	{ name: "ui_shop_scroll_card.png", targetMax: 506 },
	{ name: "ui_rarity_frame_slice.png", targetMax: 510 },
	{ name: "ui_lamp_pedestal_hero.png", targetMax: 486 },
	{ name: "ui_nav_close_orb.png", targetMax: 486 },
];
const PANEL_FILES = [
	"ui_wood_planks_panel.png",
	"ui_parchment_panel.png",
];
const CHROME_PATH = "C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe";

const HTML = `<!DOCTYPE html>
<html>
<head><meta charset="utf-8"></head>
<body>
<script>
const CUTOUT_FILES = ${JSON.stringify(CUTOUT_FILES)};
const PANEL_FILES = ${JSON.stringify(PANEL_FILES)};

function loadImage(src) {
	return new Promise((resolve, reject) => {
		const img = new Image();
		img.onload = () => resolve(img);
		img.onerror = () => reject(new Error("Failed to load " + src));
		img.src = src;
	});
}

function processCutout(img, targetMax) {
	const w = img.naturalWidth;
	const h = img.naturalHeight;
	const c = document.createElement("canvas");
	c.width = w;
	c.height = h;
	const ctx = c.getContext("2d", { willReadFrequently: true });
	ctx.drawImage(img, 0, 0);
	const imgData = ctx.getImageData(0, 0, w, h);
	const d = imgData.data;

	const cr = d[0], cg = d[1], cb = d[2];
	const isMagenta = (cr > 170 && cb > 170 && cg < 95);

	const visited = new Uint8Array(w * h);
	const queue = new Int32Array(w * h);
	let head = 0, tail = 0;

	function isBgPixel(idx) {
		const p = idx * 4;
		const r = d[p], g = d[p + 1], b = d[p + 2];
		if (isMagenta) {
			const dist = Math.hypot(255 - r, g, 255 - b);
			return dist < 82 || (r > 200 && b > 200 && g < 72 && Math.abs(r - b) < 44);
		}
		return false;
	}

	function pushSeed(x, y) {
		const idx = y * w + x;
		if (!visited[idx] && isBgPixel(idx)) {
			visited[idx] = 1;
			queue[tail++] = idx;
		}
	}

	for (let x = 0; x < w; x++) { pushSeed(x, 0); pushSeed(x, h - 1); }
	for (let y = 0; y < h; y++) { pushSeed(0, y); pushSeed(w - 1, y); }

	while (head < tail) {
		const idx = queue[head++];
		const x = idx % w;
		const y = (idx / w) | 0;
		d[idx * 4 + 3] = 0;
		if (x > 0) pushSeed(x - 1, y);
		if (x + 1 < w) pushSeed(x + 1, y);
		if (y > 0) pushSeed(x, y - 1);
		if (y + 1 < h) pushSeed(x, y + 1);
	}

	if (isMagenta) {
		// Pass 2: remove enclosed magenta holes (critical for hollow ui_rarity_frame_slice!)
		for (let i = 0; i < w * h; i++) {
			const p = i * 4;
			if (d[p + 3] === 0) continue;
			const r = d[p], g = d[p + 1], b = d[p + 2];
			if (r > 200 && b > 200 && g < 72 && Math.abs(r - b) < 44) {
				d[p + 3] = 0;
			}
		}
		// Despill boundary magenta fringe
		const copyA = new Uint8Array(w * h);
		for (let i = 0; i < w * h; i++) copyA[i] = d[i * 4 + 3];
		for (let y = 1; y < h - 1; y++) {
			for (let x = 1; x < w - 1; x++) {
				const i = y * w + x;
				if (copyA[i] === 0) continue;
				if (copyA[i - 1] === 0 || copyA[i + 1] === 0 || copyA[i - w] === 0 || copyA[i + w] === 0) {
					const p = i * 4;
					const r = d[p], g = d[p + 1], b = d[p + 2];
					if (r > g + 20 && b > g + 20 && Math.abs(r - b) < 52) {
						const spill = Math.min(r - g, b - g);
						d[p] = Math.max(g, r - spill);
						d[p + 2] = Math.max(g, b - spill);
						if (spill > 36) {
							d[p + 3] = Math.max(0, Math.round(d[p + 3] * (1 - Math.min(0.84, (spill - 22) / 96))));
						}
					}
				}
			}
		}
	}
	ctx.putImageData(imgData, 0, 0);

	let minX = w, minY = h, maxX = -1, maxY = -1;
	for (let y = 0; y < h; y++) {
		for (let x = 0; x < w; x++) {
			if (d[(y * w + x) * 4 + 3] > 14) {
				if (x < minX) minX = x;
				if (x > maxX) maxX = x;
				if (y < minY) minY = y;
				if (y > maxY) maxY = y;
			}
		}
	}

	const bw = Math.max(1, maxX - minX + 1);
	const bh = Math.max(1, maxY - minY + 1);
	const out = document.createElement("canvas");
	out.width = 512;
	out.height = 512;
	const octx = out.getContext("2d");
	octx.imageSmoothingEnabled = true;
	octx.imageSmoothingQuality = "high";
	const scale = Math.min(targetMax / bw, targetMax / bh);
	const dw = Math.round(bw * scale);
	const dh = Math.round(bh * scale);
	octx.drawImage(c, minX, minY, bw, bh, Math.round((512 - dw) / 2), Math.round((512 - dh) / 2), dw, dh);
	return out;
}

function downsamplePanel(img) {
	const out = document.createElement("canvas");
	out.width = 512;
	out.height = 512;
	const octx = out.getContext("2d");
	octx.imageSmoothingEnabled = true;
	octx.imageSmoothingQuality = "high";
	octx.drawImage(img, 0, 0, 512, 512);
	return out;
}

async function main() {
	try {
		const qa = document.createElement("canvas");
		qa.width = 1536;
		qa.height = 1024;
		const qctx = qa.getContext("2d");
		const cell = 16;
		for (let y = 0; y < 1024; y += cell) {
			for (let x = 0; x < 1536; x += cell) {
				qctx.fillStyle = ((((x / cell) + (y / cell)) & 1) === 0) ? "#343946" : "#565d70";
				qctx.fillRect(x, y, cell, cell);
			}
		}

		let slot = 0;
		for (const item of CUTOUT_FILES) {
			const img = await loadImage("/raw/" + item.name);
			const processed = processCutout(img, item.targetMax);
			await fetch("/save/" + item.name, { method: "POST", body: processed.toDataURL("image/png") });
			const gx = (slot % 3) * 512;
			const gy = Math.floor(slot / 3) * 512;
			qctx.drawImage(processed, gx, gy, 512, 512);
			qctx.fillStyle = "rgba(18, 20, 28, 0.85)";
			qctx.fillRect(gx + 10, gy + 10, 310, 32);
			qctx.fillStyle = "#ffe58f";
			qctx.font = "bold 18px sans-serif";
			qctx.fillText(item.name, gx + 18, gy + 32);
			slot++;
		}

		for (const name of PANEL_FILES) {
			const img = await loadImage("/out/" + name);
			const panel512 = downsamplePanel(img);
			await fetch("/save/" + name, { method: "POST", body: panel512.toDataURL("image/png") });
			const gx = (slot % 3) * 512;
			const gy = Math.floor(slot / 3) * 512;
			qctx.drawImage(panel512, gx, gy, 512, 512);
			qctx.fillStyle = "rgba(18, 20, 28, 0.85)";
			qctx.fillRect(gx + 10, gy + 10, 310, 32);
			qctx.fillStyle = "#ffe58f";
			qctx.font = "bold 18px sans-serif";
			qctx.fillText(name, gx + 18, gy + 32);
			slot++;
		}

		await fetch("/save/painted_w_qa_sheet.png", { method: "POST", body: qa.toDataURL("image/png") });
		await fetch("/done", { method: "POST", body: "ok" });
	} catch (err) {
		await fetch("/error", { method: "POST", body: String(err && err.stack || err) });
	}
}
main();
</script>
</body>
</html>`;

async function run() {
	let chromeProc = null;
	const tmpProfile = fs.mkdtempSync(path.join(os.tmpdir(), "painted-w-"));
	const finish = (code) => {
		try { if (chromeProc && !chromeProc.killed) chromeProc.kill(); } catch {}
		try { fs.rmSync(tmpProfile, { recursive: true, force: true }); } catch {}
		process.exit(code);
	};
	const server = http.createServer((req, res) => {
		if (req.method === "GET" && req.url === "/") {
			res.writeHead(200, { "Content-Type": "text/html; charset=utf-8" });
			res.end(HTML);
			return;
		}
		if (req.method === "GET" && req.url.startsWith("/raw/")) {
			const p = path.join(RAW_DIR, path.basename(req.url.slice(5)));
			if (!fs.existsSync(p)) { res.writeHead(404); return res.end(); }
			res.writeHead(200, { "Content-Type": "image/png" });
			fs.createReadStream(p).pipe(res);
			return;
		}
		if (req.method === "GET" && req.url.startsWith("/out/")) {
			const p = path.join(OUT_DIR, path.basename(req.url.slice(5)));
			if (!fs.existsSync(p)) { res.writeHead(404); return res.end(); }
			res.writeHead(200, { "Content-Type": "image/png" });
			fs.createReadStream(p).pipe(res);
			return;
		}
		if (req.method === "POST" && req.url.startsWith("/save/")) {
			const name = path.basename(req.url.slice(6));
			const chunks = [];
			req.on("data", (c) => chunks.push(c));
			req.on("end", () => {
				const raw = Buffer.concat(chunks).toString("utf8");
				fs.writeFileSync(path.join(OUT_DIR, name), Buffer.from(raw.replace(/^data:image\/png;base64,/, ""), "base64"));
				console.log("Saved", name);
				res.writeHead(200); res.end("ok");
			});
			return;
		}
		if (req.method === "POST" && req.url === "/done") {
			res.writeHead(200); res.end("ok");
			server.close(() => finish(0));
			return;
		}
		if (req.method === "POST" && req.url === "/error") {
			const chunks = [];
			req.on("data", (c) => chunks.push(c));
			req.on("end", () => {
				console.error("Browser error:", Buffer.concat(chunks).toString("utf8"));
				res.writeHead(500); res.end("err");
				server.close(() => finish(1));
			});
			return;
		}
		res.writeHead(404); res.end();
	});
	server.listen(0, "127.0.0.1", () => {
		const url = `http://127.0.0.1:${server.address().port}/`;
		chromeProc = spawn(CHROME_PATH, ["--headless=new", "--disable-gpu", "--no-first-run", "--no-default-browser-check", `--user-data-dir=${tmpProfile}`, url], { stdio: "ignore" });
	});
	setTimeout(() => { console.error("Timed out"); server.close(() => finish(1)); }, 60000);
}
run();
