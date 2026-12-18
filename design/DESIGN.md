# Global UI & Stage Design Contract — projetIA

Status: approved

## 1. Purpose & Scope
Visual and UX contract governing `src/client/Theme.luau`, `src/client/Stage2D.luau`, `src/client/GameHUD.luau`, `src/client/ModalsUI.luau`, `src/client/ShopDungeonsUI.luau`, and `src/client/ArtIcons.luau`.

## 2. Screen Layout & Viewport Architecture
- **Mobile-First Safe Layout**:
  - Keep all interactive HUD inside `CoreUISafeInsets` (`ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets`), away from device notches and system gesture bars.
  - Background stage (`Stage2D`) bleeds full-screen (`IgnoreGuiInset = true`) behind HUD chrome.
- **Three Primary Zones**:
  1. **Top Bar**: Hero status pill (avatar, HP bar, Cyan XP bar, Class/Power badge) on the left; 4-pill Currency bar + Stage/Wave indicator on top-right/center.
  2. **Center Battle Stage (`Stage2D`)**: Uncluttered walkable battle lane occupying the middle 45–55% of viewport height; Hero left-center, 3 Companion slots (`PAL_ANCHORS`), Enemy/Boss right-center, floating damage/crit pops, spell VFX, and chest/lantern props. Never cover the fighters with modal clutter during idle combat.
  3. **Bottom Control Dock**: Primary Lantern Forge CTA + Auto-Forge & Filter controls in the ergonomic thumb zone, flanked by quick companion/skill slots and the illustrated `ArtIcons` navigation bar.

## 3. UI Chrome Hierarchy (No Flat AI Boxes)
- **Tier 1 — Carved Oak & Antique Gold (`Primary Panels & Modals`)**:
  - Uses illustrated 9-slice wood frame (`COL_WOOD_TOP` `#754E32` → `COL_WOOD_BOT` `#4B2F1D`, stroke `#362013`) with corner gold clasps and warm drop shadow behind the modal.
- **Tier 2 — Cream Parchment (`Readable Content Cards & Lists`)**:
  - Uses illustrated 9-slice parchment (`COL_PARCHMENT_TOP` `#FBF3E2` → `COL_PARCHMENT_BOT` `#EAD7B4`), dark warm ink text (`#3E2516`), muted sub-labels (`#7C5D43`).
- **Tier 3 — Recessed Dark Slots (`Icons, Gear Tiles, Pet Cards`)**:
  - Dark background (`#352218` → `#21140D`) topped with rarity gradient/glow (`GameConfig.RARITIES`), inner gloss highlight, bottom bevel lip, and crisp light-cream or rarity-colored border.
- **Tier 4 — Chunky Beveled CTA Buttons**:
  - Tactile 3D lower lip/bevel, bright upper gloss strip, bold `FredokaOne` label with dark `#362013` `UIStroke` outline (`Theme.addTextOutline`).

## 4. Typography & Readability
- **Display / Numbers / Badges**: `Enum.Font.FredokaOne` (`Theme.FONT_DISPLAY`) with warm dark outline (`#362013`, 1.8–2.5 px).
- **Body / Stats / Tooltips**: `Enum.Font.GothamBold` (`Theme.FONT_BODY`) and `Enum.Font.GothamMedium` (`Theme.FONT_BODY_MED`).
- **Minimum Sizes**: No critical HUD numbers smaller than `12 px` effective height on mobile; currency and HP numbers use tabular-friendly formatting (`12.4K`, `3.2M`).

## 5. Required Interactive States
Every clickable control and card must explicitly support:
- **Default**: Clear silhouette, resting elevation, crisp outline.
- **Hover (Desktop)**: Subtle brighten + slight lift (`+2 px` or `1.03x` scale, `0.12s Quad Out`).
- **Pressed**: Vertical press down into lower bevel (`0.95x` scale / `+2 px` Y offset, `0.08s`).
- **Selected / Active Tab**: Gold highlight border + elevated tab bump + indicator glow.
- **Locked / Disabled**: Desaturated/dimmed (`0.55` alpha or muted grey-brown) + lock badge + clear unlock requirement copy.
- **Loading / Empty**: Explicit placeholder slot silhouette or friendly empty state copy (never blank space).
- **Rarity Reveal (Forge / Gacha)**: Tier-scaled flash, burst particles, overshoot bounce (`Back`), and sound cue matching rarity tier.

## 6. Combat & Forge Feedback Stack (`game-feel` + `roblox-animation-audio-feedback`)
- **Normal Hit**: Target white flash (`0.08s`) + micro knockback + floating damage text (`OutBack` pop, fade up).
- **Crit / Boss Hit**: Larger gold/red crit pop + brief squash/stretch + subtle trauma-capped camera/stage shake (honoring reduced-motion toggle).
- **Forge Pull**: Lantern glow pulse → lid pop → item card overshoot reveal → rarity aura burst + quick compare badge (`▲` green upgrade / `▼` red downgrade).

## 7. Verification Checklist (Mandatory Before Done)
1. `selene src/` passes with 0 errors/warnings.
2. `rojo build -o build/game.rbxlx` builds cleanly.
3. Live Roblox Studio MCP `screen_capture` checked on **Desktop (16:9)** and **Mobile (narrow portrait/landscape)** with zero overlapping pills, zero clipped text, and clean `get_console_output`.
