# Art Direction Brief — projetIA

## 1. Aesthetic Target
- **Genre & Vibe**: Cozy Hand-Painted Anime Fantasy Idle RPG inspired by *Legend of Mushroom* (100% clean-room original art, zero ripped or traced third-party assets).
- **Emotional Tone**: Warm, tactile, playful, collectible fantasy — carved storybook wood, aged cream parchment, glowing magic lanterns, expressive chibi heroes, and charming companions.
- **Anti-Slop Principle**: Reject generic glossy AI gradients, flat untextured UI boxes, plastic 3D airbrushing, and style drift between sprites. Every asset must read as part of one cohesive illustrated world.

## 2. Technical Frame
- **Target Engine**: Roblox (`ScreenGui` + 2D layered `Stage2D` + optional Blender-authored 3D props/dioramas).
- **Viewports**: Mobile-first (`390x844` / `844x390`) + Tablet + Desktop (`1920x1080`).
- **Asset Dimensions & Budgets**:
  - Hero / Boss / Enemy static or grid frames: `512x512` to `1024x1024` PNG RGBA (max 1024 px per dimension for Roblox Cloud).
  - Pets / Companions: `512x512` PNG RGBA (clean silhouette, unified scale relative to Hero).
  - Gear / Skill / Currency / Nav Icons: `256x256` PNG RGBA (legible down to `36x36` px).
  - 9-Slice UI Panels & Buttons: `256x256` or `512x512` PNG RGBA with symmetric border inset (`SliceCenter`).
  - Stage Backgrounds: `1920x1080` master split into parallax depth layers (Sky/Horizon, Mid-ground Props, Walkable Ground Lane).
- **Transparency**: True RGBA alpha (`alpha_min == 0`) or solid `#FF00FF` chroma-key cutout; zero baked checkerboards or white edge halos.

## 3. Visual System
- **Shape Language**:
  - Characters & Companions: Chubby, squash-friendly chibi proportions (oversized head/hat, stubby limbs, oversized readable weapon/shield silhouettes).
  - UI Chrome: Chunky beveled rectangles (`8–14 px` corner radius feel), tapered wooden planks, brass/gold corner rivets, botanical leaf/mushroom flourishes.
- **Lineart & Edge Treatment**:
  - Warm espresso outline `#3B2314` / `#362013` (never pure `#000000`).
  - Weighted contour: thicker outer silhouette, thinner inner folds/facets.
- **Shading & Lighting**:
  - Hand-painted cel-shaded base + warm bounce fill + crisp top-left rim light + subtle painterly brush grain.
- **Palette Roles** (synced with `src/client/Theme.luau` & `src/shared/GameConfig.luau`):
  - **Parchment**: `#FBF3E2` (top) → `#EAD7B4` (bot), card `#E6D3AE`
  - **Carved Oak Wood**: `#754E32` (top) → `#4B2F1D` (bot), dark stroke `#3E2314` / `#362013`
  - **Dark Recessed Slot**: `#352218` → `#21140D`
  - **Antique Gold**: `#FFE066` / `#F5A623` / `#C97510`
  - **Semantic Accents**: Positive Green `#6BE05E`/`#2F9B35`, Danger Red `#FF6B6B`/`#B82C33`, Mana/XP Blue `#5AB5FF`/`#276EC7`, Magic Purple `#C084FC`/`#7E22CE`, Cyan `#38BDF8`
  - **Ink & Text**: Dark Ink `#3E2516`, Muted Ink `#7C5D43`, Cream Text `#FFFDF5`
  - **Rarity Ramp** (`GameConfig.RARITIES`):
    - Common `#9CA8B8`, Uncommon `#49C96D`, Rare `#3C9BFF`, Epic `#B45CFF`, Legendary `#FFAD28`, Mythic `#FF4B5C`, Immortal `#E84393`, Supreme `#FF6E40`, Eternal `#2DF0E6`, Celestial `#FFF07A`, Divine `#A5F3FC`, Cosmic `#F472B6`, Secret `#FF2E93`
- **Detail Density Tiers**:
  1. *High*: Hero, Bosses, Lantern Forge focal prop, Primary CTA badges.
  2. *Medium-High*: Pets, Gear Icons (Tiers 1–5 in `AssetIds.luau`), Currency & Nav Icons.
  3. *Low-Medium (Soft Painterly)*: Stage Backgrounds & distant scenery (low contrast so foreground fighters pop cleanly).

## 4. Prompt Templates (Reuse Canonical Style Refs)
- **Sprites / Heroes / Enemies / Pets**:
  > Cozy hand-painted 2D anime fantasy chibi RPG sprite of [SUBJECT], chubby readable silhouette, warm dark brown `#3B2314` weighted lineart, cel-shaded painterly brushwork with warm top-left rim highlight, matching the attached style reference sheet, facing right (hero/pet) or left (enemy), centered with 15% padding, solid flat `#FF00FF` magenta background, no drop shadow on background, no text.
- **Gear / Skill / Currency Icons**:
  > Hand-painted 2D fantasy RPG item icon of [ITEM], bold readable silhouette at small sizes, warm `#3B2314` ink outline, rich painterly material highlights, centered on solid flat `#FF00FF` magenta background, 15% margin, no frame, no text.
- **9-Slice UI Frames & Buttons**:
  > Cozy fantasy RPG 9-slice UI [WOOD_OR_PARCHMENT_OR_GOLD] frame panel, carved oak bevels, antique gold corner clasps and rivets, subtle hand-painted grain, symmetric borders for clean 9-slice scaling, clean dark outline `#362013`, centered on solid flat `#FF00FF` magenta or transparent background, no text inside.
- **Stage Parallax Backgrounds**:
  > Cozy hand-painted anime fantasy 2D RPG battle backdrop of [BIOME], soft atmospheric depth, lower-contrast midground trees/ruins/foliage, clear flat walkable dirt/stone battle lane in lower 32% of frame, warm golden-hour lighting, painterly storybook brushwork, no characters, no UI, no text.

## 5. Visual Upgrade Backlog (Priority Order)
1. **9-Slice Sculpted UI Chrome**: Replace flat `Theme.styleWood` / `styleParchment` / `styleDarkCard` plain frames with illustrated 9-slice assets + bevel/rivet ornaments.
2. **Multi-Layer Stage2D Parallax**: Split static stage backgrounds into sky, parallax midground, walkable battle lane, and atmospheric foreground particles/vignette (`bg_meadow`, `bg_autumn`, `bg_abyss` + acts 4–5).
3. **Hero, Boss & Pet Animation Strips**: Upgrade single static PNGs (`AssetIds.HERO`, `ENEMY`, `BOSS`, `PETS`) to canonical multi-frame idle/attack/hit sprite sheets with unified bottom-center foot anchors.
4. **Cohesive Illustrated Icon Pass**: Audit and unify `GEAR_ICONS`, `GEAR_TIER_ICONS`, `WEAPON_RARITY_ICONS`, currencies, and `ArtIcons` navigation icons for crisp readability at `36–48 px`.
