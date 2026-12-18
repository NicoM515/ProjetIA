---
name: lom-visual-craft
description: >-
  Project-specific visual quality gate and anti-"AI-slop" craft rules for projetIA (Roblox
  Cozy Hand-Painted Anime Fantasy Idle RPG inspired by Legend of Mushroom). Enforces cohesive
  hand-painted sprites, 9-slice sculpted wood/parchment/gold UI frames, multi-layer parallax
  stages, game-feel juice, and mandatory visual inspection before shipping. Pair with
  ai-game-art-pipeline, create-game-assets, roblox-ui, roblox-ui-implementation, game-feel,
  roblox-animation-audio-feedback, and blender-image-to-3d.
---

# LoM Visual Craft (Anti-"AI-Slop" Quality Gate)

Eliminate the generic, flat, inconsistent "AI-generated prototype" look across both **2D art assets** and **Roblox UI/Stage composition**. Every screen and sprite must feel hand-crafted for a cozy, warm, stylized anime fantasy Idle RPG.

## 1. Anti-"AI-Slop" Ban List

Never ship any of the following defects:

1. **Flat procedural box UI** — Do NOT use bare `Frame` + `UICorner` + `UIStroke` + vertical `UIGradient` alone for primary HUD containers, modals, cards, or primary CTA buttons. Primary panels MUST use illustrated 9-slice frame assets (`ScaleType = Enum.ScaleType.Slice`) with carved wood grain, rivets/corner ornaments, parchment fiber/vignette, bevel highlights, and dark contact shadows.
2. **Style drift & inconsistent outlines** — Never mix painterly anime, flat vector, sterile 3D plastic airbrush, and pixel art in the same screen. Every sprite and icon shares one canonical line weight, outline color, and shading language.
3. **Fake transparency & edge halos** — Never upload PNGs with baked grey/white checkerboards, white fringe halos, or clipped shadows. Cut out sprites cleanly on `#FF00FF` or true RGBA alpha and verify `alpha_min == 0` with clean edges.
4. **Empty flat stages** — Never place static floating character PNGs over a single stretched background image. Every battle stage needs depth separation: distant sky/horizon layer, desaturated mid-ground scenery/props, grounded battle lane with soft ground contact shadows, and subtle foreground ambient particles/vignette.
5. **Generic emoji / text-only / blurry micro-icons** — Every currency, gear slot, skill, pet, and navigation tab must have a readable, hand-painted icon with bold silhouette and warm specular highlights, legible down to `36x36` px on mobile.
6. **Lifeless static UI & combat** — Every button press, gear forge, rarity roll, damage tick, and stage transition must pair easing (`Overshoot`/`Back`, `Quad`/`Quint` settle), squash & stretch, floating numbers, particle bursts, and SFX.

## 2. Canonical Craft Rules (Cozy Hand-Painted Anime Fantasy)

- **Lineart**: Warm deep espresso brown `#3B2314` / `#362013` (never pure `#000000`), weighted outer silhouette contours (`2.5–4 px` at `512 px` scale), finer inner construction lines (`1–1.5 px`).
- **Shading & Materials**: Hand-painted cel-shaded base + soft warm bounce light + crisp rim highlight + subtle brushwork texture. Avoid muddy black airbrush shadows or sterile metallic plastic gradients.
- **Value & Saturation Hierarchy**:
  - *Backgrounds*: Lower contrast, warmer/softer atmospheric perspective, no noisy high-contrast clutter behind the hero or enemy.
  - *Characters, Companions, Bosses & Interactables*: Crisp silhouette separation, saturated focal hues, clear readable silhouette at gameplay scale (`96–160 px` height on mobile).
  - *UI Chrome*: Carved oak `#754E32` → `#4B2F1D`, aged cream parchment `#FBF3E2` → `#EAD7B4`, antique gold `#FFE066` / `#F5A623` / `#C97510`, warm ink `#3E2516`.
- **9-Slice UI Architecture**:
  - Author square/rectangular master frames (`256x256` or `512x512`) with clean uniform borders (`SliceCenter`), corner clasps/bolts/leaves, inner shadow bevel, and transparent outer margin for drop shadow.
  - Layer content *inside* the safe inner rect so corners never clip text or rarity badges.

## 3. Prompting & Generation Discipline

Before generating any image or sprite:
1. Read `design/ART_DIRECTION.md` and `design/DESIGN.md`.
2. Reuse canonical style reference images (`reference_images`) whenever generating new heroes, pets, enemies, gear tiers, or icons (`ai-game-art-pipeline`).
3. For isolated sprites, gear icons, props, and 9-slice UI panels: require centered framing with generous padding (at least `12%` margin), `no drop shadow outside silhouette`, `no text/watermarks`, and `solid flat #FF00FF magenta background` (or native clean RGBA alpha) so edges cut cleanly.
4. For animation sheets (idle/attack/hit/walk): generate whole-strip or grid sheets (`2x2` / `4x2`) from the canonical idle frame, enforce shared bottom-center foot anchor, and inspect every cell on a numbered contact sheet (`sheet_contact.py`) before accepting.
5. For 3D props/environments via Blender MCP: follow `blender-image-to-3d` gated silhouette/clay/material renders before baking or capturing.

## 4. Mandatory Visual QA Gate

Do not upload assets or mark a UI/visual task complete until ALL checks pass:

1. **Asset Integrity Check**:
   - Inspect generated assets visually (`read_file` on contact sheets or raw PNGs).
   - Run `asset_report.py` (when Pillow is available) with `--require-alpha` to confirm real transparency and expected dimensions.
   - Verify style cohesion side-by-side against existing `AssetIds` / `design/ART_DIRECTION.md`.
2. **Code & Build Check**:
   - `selene src/` — zero errors/warnings.
   - `rojo build -o build/game.rbxlx` — succeeds cleanly.
3. **Live Roblox Studio Verification**:
   - Capture screenshots via Roblox Studio MCP (`screen_capture`) at **desktop 16:9** and **mobile narrow/portrait** presets (`rbx-device-simulator-lua` / `roblox-mobile-playtest`).
   - Check `get_console_output` for runtime/asset-loading errors (`ImageLabel` failed loads, clipping, overlapping HUD elements, text truncation).
   - Reject and iterate on any element that looks flat, off-palette, clipped, or inconsistent.
