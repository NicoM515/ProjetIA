import http from "node:http";
import fs from "node:fs";
import path from "node:path";
import os from "node:os";
import { spawn } from "node:child_process";

const OUT_DIR = path.resolve("assets/painted_s");
const RAW_DIR = path.join(OUT_DIR, "raw");
const FILES = [
	"hero_soul_hunter.png",
	"hero_beastmaster.png",
	"ui_awakening_crystal.png",
	"ui_feather_crest.png",
];

const CHROME_PATH = "C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe";

const HTML = `<!DOCTYPE html>
<html>
<head><meta charset="utf-8"></head>
<body>
<script>
const FILES = ${JSON.stringify(FILES)};

function loadImage(src) {
	return new Promise((resolve, reject) => {
		const img = new Image();
		img.onload = () => resolve(img);
		img.onerror = (e) => reject(new Error("Failed to load " + src));
		img.src = src;
	});
}

function processCutout(img, fileName) {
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
	const isCrystal = (fileName === "ui_awakening_crystal.png");

	const visited = new Uint8Array(w * h);
	const queue = new Int32Array(w * h);
	let head = 0, tail = 0;

	function isBgPixel(idx) {
		const p = idx * 4;
		const r = d[p], g = d[p + 1], b = d[p + 2];
		if (isMagenta) {
			const dist = Math.hypot(255 - r, g, 255 - b);
			if (isCrystal) {
				return dist < 72 || (r > 210 && b > 210 && g < 65 && Math.abs(r - b) < 42);
			}
			return dist < 95 || (r > g + 38 && b > g + 38 && Math.abs(r - b) < 85);
		} else {
			const mx = Math.max(r, g, b);
			const mn = Math.min(r, g, b);
			const dist = Math.hypot(255 - r, 255 - g, 255 - b);
			return dist < 38 && (mx - mn) < 30;
		}
	}

	function pushSeed(x, y) {
		const idx = y * w + x;
		if (!visited[idx] && isBgPixel(idx)) {
			visited[idx] = 1;
			queue[tail++] = idx;
		}
	}

	for (let x = 0; x < w; x++) {
		pushSeed(x, 0);
		pushSeed(x, h - 1);
	}
	for (let y = 0; y < h; y++) {
		pushSeed(0, y);
		pushSeed(w - 1, y);
	}

	// Safe enclosed pocket seeds for white-bg characters (away from eyes & mushroom cap spots)
	if (!isMagenta) {
		for (let y = 1; y < h - 1; y++) {
			for (let x = 1; x < w - 1; x++) {
				const safeZone =
					(fileName === "hero_soul_hunter.png" && (x < w * 0.28 || y > h * 0.78)) ||
					(fileName === "hero_beastmaster.png" && y > h * 0.48);
				if (safeZone) {
					const p = (y * w + x) * 4;
					const r = d[p], g = d[p + 1], b = d[p + 2];
					const mx = Math.max(r, g, b), mn = Math.min(r, g, b);
					if (r > 246 && g > 246 && b > 246 && (mx - mn) < 16) {
						pushSeed(x, y);
					}
				}
			}
		}
	}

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

	if (isMagenta && !isCrystal) {
		// Pass 2: enclosed magenta pockets + despill on edge pixels (only for non-purple icons)
		for (let i = 0; i < w * h; i++) {
			const p = i * 4;
			if (d[p + 3] === 0) continue;
			const r = d[p], g = d[p + 1], b = d[p + 2];
			if (r > g + 42 && b > g + 42 && Math.abs(r - b) < 75) {
				d[p + 3] = 0;
			}
		}
	}
	if (isMagenta) {
		// Magenta spill removal strictly on outer boundary pixels next to transparent bg
		const copyA = new Uint8Array(w * h);
		for (let i = 0; i < w * h; i++) copyA[i] = d[i * 4 + 3];
		for (let y = 1; y < h - 1; y++) {
			for (let x = 1; x < w - 1; x++) {
				const i = y * w + x;
				if (copyA[i] === 0) continue;
				const touchesBg =
					visited[i - 1] || visited[i + 1] || visited[i - w] || visited[i + w];
				if (touchesBg) {
					const p = i * 4;
					const r = d[p], g = d[p + 1], b = d[p + 2];
					if (r > g + 18 && b > g + 18 && Math.abs(r - b) < 60) {
						const spill = Math.min(r - g, b - g);
						d[p] = Math.max(g, r - spill);
						d[p + 2] = Math.max(g, b - spill);
						if (spill > 35) {
							d[p + 3] = Math.max(0, Math.round(d[p + 3] * (1 - Math.min(0.85, (spill - 25) / 100))));
						}
					}
				}
			}
		}
	} else {
		// Soft 1px edge anti-alias on pixels bordering visited white background
		for (let y = 1; y < h - 1; y++) {
			for (let x = 1; x < w - 1; x++) {
				const i = y * w + x;
				if (visited[i]) continue;
				if (visited[i - 1] || visited[i + 1] || visited[i - w] || visited[i + w]) {
					const p = i * 4;
					const r = d[p], g = d[p + 1], b = d[p + 2];
					const dist = Math.hypot(255 - r, 255 - g, 255 - b);
					if (dist < 62) {
						d[p + 3] = Math.min(d[p + 3], Math.round((dist / 62) * 255));
					}
				}
			}
		}
	}

	ctx.putImageData(imgData, 0, 0);

	// Tight bounding box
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
	const targetMax = 472;
	const scale = Math.min(targetMax / bw, targetMax / bh);
	const dw = Math.round(bw * scale);
	const dh = Math.round(bh * scale);
	const dx = Math.round((512 - dw) / 2);
	const dy = Math.round((512 - dh) / 2);
	octx.drawImage(c, minX, minY, bw, bh, dx, dy, dw, dh);
	return out;
}

async function main() {
	try {
		const qa = document.createElement("canvas");
		qa.width = 1024;
		qa.height = 1024;
		const qctx = qa.getContext("2d");

		// Draw checkerboard
		const cell = 16;
		for (let y = 0; y < 1024; y += cell) {
			for (let x = 0; x < 1024; x += cell) {
				const even = (((x / cell) + (y / cell)) & 1) === 0;
				qctx.fillStyle = even ? "#343946" : "#565d70";
				qctx.fillRect(x, y, cell, cell);
			}
		}

		for (let idx = 0; idx < FILES.length; idx++) {
			const name = FILES[idx];
			const img = await loadImage("/raw/" + name);
			const processed = processCutout(img, name);
			const dataUrl = processed.toDataURL("image/png");
			await fetch("/save/" + name, {
				method: "POST",
				headers: { "Content-Type": "text/plain" },
				body: dataUrl
			});

			const gx = (idx % 2) * 512;
			const gy = Math.floor(idx / 2) * 512;
			qctx.drawImage(processed, gx, gy, 512, 512);
			qctx.fillStyle = "rgba(18, 20, 28, 0.85)";
			qctx.fillRect(gx + 10, gy + 10, 290, 34);
			qctx.fillStyle = "#ffe58f";
			qctx.font = "bold 20px sans-serif";
			qctx.fillText(name, gx + 20, gy + 34);
			qctx.strokeStyle = "#ffffff44";
			qctx.lineWidth = 2;
			qctx.strokeRect(gx + 1, gy + 1, 510, 510);
		}

		await fetch("/save/painted_s_qa_sheet.png", {
			method: "POST",
			headers: { "Content-Type": "text/plain" },
			body: qa.toDataURL("image/png")
		});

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
	const tmpProfile = fs.mkdtempSync(path.join(os.tmpdir(), "painted-s-"));

	const finish = (code) => {
		try {
			if (chromeProc && !chromeProc.killed) chromeProc.kill();
		} catch {}
		try {
			fs.rmSync(tmpProfile, { recursive: true, force: true });
		} catch {}
		process.exit(code);
	};

	const server = http.createServer((req, res) => {
		if (req.method === "GET" && req.url === "/") {
			res.writeHead(200, { "Content-Type": "text/html; charset=utf-8" });
			res.end(HTML);
			return;
		}
		if (req.method === "GET" && req.url.startsWith("/raw/")) {
			const name = path.basename(req.url.slice(5));
			const p = path.join(RAW_DIR, name);
			if (!fs.existsSync(p)) {
				res.writeHead(404);
				res.end();
				return;
			}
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
				const b64 = raw.replace(/^data:image\/png;base64,/, "");
				fs.writeFileSync(path.join(OUT_DIR, name), Buffer.from(b64, "base64"));
				console.log("Saved", name);
				res.writeHead(200);
				res.end("ok");
			});
			return;
		}
		if (req.method === "POST" && req.url === "/done") {
			res.writeHead(200);
			res.end("ok");
			server.close(() => finish(0));
			return;
		}
		if (req.method === "POST" && req.url === "/error") {
			const chunks = [];
			req.on("data", (c) => chunks.push(c));
			req.on("end", () => {
				console.error("Browser error:", Buffer.concat(chunks).toString("utf8"));
				res.writeHead(500);
				res.end("err");
				server.close(() => finish(1));
			});
			return;
		}
		res.writeHead(404);
		res.end();
	});

	server.listen(0, "127.0.0.1", () => {
		const addr = server.address();
		const url = `http://127.0.0.1:${addr.port}/`;
		chromeProc = spawn(
			CHROME_PATH,
			[
				"--headless=new",
				"--disable-gpu",
				"--no-first-run",
				"--no-default-browser-check",
				`--user-data-dir=${tmpProfile}`,
				url,
			],
			{ stdio: "ignore" }
		);
	});

	setTimeout(() => {
		console.error("Timed out after 45s");
		server.close(() => finish(1));
	}, 45000);
}

run();
