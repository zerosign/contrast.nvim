# Color Theory & Ergonomics in contrast.nvim

This document details the color science, optical ergonomics, and architectural decisions behind **contrast.nvim**, specifically addressing common pitfalls in monochrome + accent colorschemes on modern displays (OLED, Retina, high-DPI).

---

## 1. The Monochrome + Accent Philosophy

In traditional syntax themes (e.g., standard Dracula, Monokai, Solarized), 10 to 15 competing hues are scattered across every line of code. Research into cognitive load and developer tooling (notably Nikita Prokopov’s *Alabaster*) highlights that when *everything* is colored, color ceases to carry semantic value and instead acts as visual noise.

A true **mono-scale + accent** system operates on strict visual hierarchy:
1. **Structural syntax glue** (brackets, operators, punctuation) sits at low visual salience so it does not visually crowd code tokens.
2. **Body text** (identifiers, variables, fields) is clear, soft monochrome with comfortable contrast.
3. **Headings & definitions** (functions, methods) occupy peak luminance to serve as scanning anchors.
4. **Semantic control & types** (keywords, storage modifiers, types) receive the intentional accent hue with calibrated luminance.
5. **Literal data** (constants, numbers, strings) receives a harmonious warm tone to distinguish logic from data.

---

## 2. The 4-Layer Semantic Model & Single-Hue Keyword Luminance

In typed languages (such as Rust, TypeScript, Go, Java), attempting to color every construct with unrelated accent tiers (e.g., coloring types, attributes, modules, and enum variants all in the accent hue) creates a **"Blue Soup"** where 70%–80% of the buffer shares one hue and the eye cannot separate structure from data types.

Conversely, rotating multiple hues across keyword roles (e.g., blue `fn`, violet `mut`, cyan `match`, gold `return`) at ~72–76% lightness on pure `#000000` OLED scatters visual attention: on pitch black, **hue variety scatters attention while luminance + weight hierarchy focuses attention**. At the same time, collapsing *every* keyword capture into one flat `@keyword` color and letting `@lsp.type.keyword` override Tree-sitter flattens the syntactic discernment that Emacs `treesit` (`treesit-font-lock-level` 3–4) provides.

### The Correct Model:
```
┌─────────────────────────────────────────────────────────────┐
│ 1. Structural Anchors (10-15%)  → SINGLE-HUE LUMINANCE TIERS│
│    Anchors & Exits (fn, return)        [Primary: L76% bold] │
│    Control flow (if, match, while)     [Secondary: L66% it.]│
│    Quiet glue (let, mut, pub, use)     [Tertiary: L56% reg.]│
├─────────────────────────────────────────────────────────────┤
│ 2. Core Substance (50-60%)      → CRISP MONOCHROME          │
│    Func Defs & User Types (fn, Result) [Peak White / Bold]  │
│    Func Calls, Builtins, Vars (stat, x)[Soft Gray]          │
├─────────────────────────────────────────────────────────────┤
│ 3. Data Literals (15-20%)       → WARM TONES                │
│    Numbers, Booleans (0, 42, true)     [Sand]               │
│    Strings ("Database error", '/')     [Parchment]          │
├─────────────────────────────────────────────────────────────┤
│ 4. Supporting Glue (15-20%)     → SUBDUED MONOCHROME        │
│    Operators & Docstrings (::, ->, ///)[Dim Gray]           │
│    Module Paths, Brackets, Comments    [Muted Gray]         │
│    Inlay Hints (: ReadTransaction)     [Ghost Gray]         │
└─────────────────────────────────────────────────────────────┘
```

Keeping all keywords in **one hue family** (`hue`) graded strictly by saturation, lightness, and weight/slant—and clearing `@lsp.type.keyword` (`{}`)—focuses the eye on two clear focal planes:
- **Structural Skeleton (`primary`, bold):** High-signal anchors (`fn`, `struct`, `impl`, `return`, `break`, `continue`) mark function boundaries and exit paths.
- **Control Flow (`secondary`, italic):** Softened accent (`if`, `else`, `match`, `for`, `while`, word operators `and`/`or`/`in`) distinguishes branches via slant and lower luminance without introducing competing hues or bold bloom.
- **Quiet Scaffolding (`tertiary`, low saturation):** Routine declarations and modifiers (`let`, `mut`, `pub`, `const`, `use`, `async`, `@type.qualifier`, lifetimes `'a`) recede into a low-saturation slate so variable names and types stay in focus.
- **Crisp Monochrome (`fg_bright` / `fg`) & Warm Literals:** Function definitions (`@function`, `@function.method`) sit at peak luminance bold (`fg_bright`), user types and enum members (`Ok`, `Err`) sit at `fg_bright`, while function calls (`@function.call`, `@function.builtin`), built-in primitives (`u8`, `usize`, `int`), and variables sit at softened `fg`. Warm sand/parchment stays strictly reserved for constants, numbers, booleans, and strings.
- **Subdued Paths & Brackets (`fg_muted`):** Module paths (`@namespace`, `@module`, `std::io::`), delimiters, and brackets recede to `fg_muted` (`#52525c`) so `Result`, `Error`, and `WriteZero` float cleanly to the foreground.

> **Lua `end` delimiter note:** In `tree-sitter-lua`, `end` inherits the capture of the enclosing block (`@keyword.function` for `function ... end`, `@keyword.conditional` for `if ... end`, `@keyword.repeat` for `for ... end`). To make every `end` match `if`/`for` (`secondary`) while keeping `local function` in `primary`, add `; extends` + `("end" @keyword.conditional)` in `~/.config/nvim/after/queries/lua/highlights.scm`.

---

## 3. Pitfalls We Fixed: Why Themes Cause Squinting

### A. The Inverted Luminance Hierarchy
Human eye ergonomics prioritize luminance over hue: the eye focuses first on whatever has the highest luminance contrast against the background.

In the initial implementation:
- Functions (`#e4e4e7`) and plain variables (`#d4d4d8`) had peak luminance (`CR 14:1 – 16:1`).
- Keywords (`#7a8fb8`, lightness 60%) had luminance `0.27` (`CR 6.4:1`) — **half the brightness of plain variables**.
- Types (`#556991`, lightness 45%) had luminance `0.14` (`CR 3.8:1`) — **darker than comments and failing basic WCAG AA**.

Because the structural anchors (keywords and types) were substantially darker than variables, reading dense code caused eye fatigue: the eye had to constantly strain and squint to resolve dimmer keywords and types amidst glowing variables.

**The Fix:** 
- Types and constructors are mapped to peak crisp monochrome (`#ededf0`), making them immediately sharp and legible.
- Keywords are calibrated to high-clarity lightness (`76%` in dark mode, `28%` in light mode), guaranteeing clean readability and proper visual hierarchy.

---

### B. OLED Halation & The Helmholtz-Kohlrausch Effect
On OLED displays, individual pixels turn completely off for pitch black (`#000000`).
- **Halation / Glare:** High-contrast pure white text (`#ffffff` or `#e4e4e7`) against `#000000` causes light scattering inside the eye (especially for anyone with mild astigmatism), constricting the iris.
- **The Blind Spot:** When the iris constricts for bright variables, dimmer colors (like dark slate types or muted strings) sink into the black background, requiring squinting.
- **Helmholtz-Kohlrausch Effect:** The human eye's spectral sensitivity peaks at ~555 nm (green-yellow) and drops drastically at ~450 nm (blue). Saturated blue hues always appear perceptually much darker than their mathematical lightness. A 45% lightness blue against pure black looks like dark ink on black paper.

**The Fix:**
1. Base text (`fg`) is softened to `#c8c8cf` (luminance `0.58`) to eliminate halation glare while preserving a crisp `12.6:1` contrast ratio.
2. Accent lightness and saturation curves are lifted to ensure adequate perceived luminance regardless of the selected hue.

---

### C. The "Muddy Warm" Uncanny Valley
In the original theme, constants and numbers used `hsl(35, 12, 62)` and strings used `hsl(35, 10, 50)`. 

At only 10%–12% saturation, warm hues (orange/yellow/brown) fall into an optical "uncanny valley":
- The brain attempts to parse the token as neutral gray, but a subtle brownish-yellow cast makes it appear discolored or dirty.
- Against cool slate-blue accents and clean zinc monochrome, this muddy brown appeared unnatural and jarring.

**The Fix:**
- **Dark mode:** Constants use clean golden sand (`hsl(38, 38, 74)` / `#d6c3a4`), and strings use warm parchment (`hsl(38, 30, 65)` / `#c1ad8b`).
- **Light mode:** Constants use deep warm bronze (`hsl(35, 55, 30)` / `#775422`), and strings use rich sepia (`hsl(35, 45, 36)` / `#856332`).

---

### D. Inlay Hints & Floating Window Opacity
- **Ghost Inlay Hints:** Background boxes on `LspInlayHint` (`bg = p.bg_subtle`) create dark rectangular smudges in typed code. Inlay hints now render with no background box (`{ fg = p.fg_faint, italic = true }`), acting as gentle ghost text.
- **Floating Window Solid Opacity:** In floating views (such as Neogit status/diffs), `NeogitNormal` and `NeogitNormalFloat` enforce solid background colors (`#000000` / `#fafafa`) so underlying buffer text never leaks through.

---

### E. OLED Bold Bloom, LSP Overrides, and Distraction-Free Window Dimming
- **Avoiding Bold Bloom on Control Flow:** On self-emissive OLED subpixel layouts, dense `bold` colored glyphs can bloom slightly on `#000000`. Control-flow keywords (`@keyword.control`, `@keyword.conditional`, `@keyword.repeat`) rely on `accent.secondary` (`hsl(hue, 40, 66)`) + `italic` without `bold`, reserving `bold` for Tier 1 anchors (`@keyword.function`, `@keyword.type`, `@keyword.return`, `@function.declaration`, `@type.definition`).
- **Single-Hue Discipline (No Warm Returns):** `@keyword.return` and `@keyword.control.return` use `accent.primary` (`bold`), keeping all keywords strictly inside the single accent hue while warm sand/parchment remains exclusively for literals and constants.
- **Underline LSP References:** `LspReferenceText`, `LspReferenceRead` (`sp = border_active`), and `LspReferenceWrite` (`sp = accent.primary`) use subtle underlines instead of `bg_highlight` (`#1a1a1e`) rectangles that create harsh gray boxes on `#000000` OLED black.
- **LSP Semantic Token Cooperation:** Setting `@lsp.type.keyword`, `@lsp.type.function`, and `@lsp.type.method` to `{}` prevents LSP servers from painting over Tree-sitter's 3-tier keyword luminance and definition-vs-call hierarchy; `@lsp.typemod.function.declaration` / `.definition` stay `fg_bright` bold, `@lsp.type.interface` and `@lsp.type.enumMember` stay crisp monochrome (`fg_bright`), `@lsp.type.typeParameter` uses `fg` italic, `@lsp.type.builtinType` uses `fg`, and `@lsp.type.namespace` recedes to `fg_muted`.
- **Quieter Scaffolding & Inactive Splits:** Dark-mode `fg_muted` (`#52525c`) dims inline comments, module paths (`std::io::`), brackets, and delimiters below `@comment.documentation` (`#8e8e98`), while `fg_faint` (`#35353d`) keeps inlay hints subtle. Unfocused splits use `NormalNC` (`#070707` on OLED) and remap active syntax captures to `ContrastInactiveSyntax` (`fg_dim`) when `dim_inactive = true`.

---

## 4. Git & Diff Ergonomics (Neogit / Diffview)

By default, git tools often fall back to aggressive primary colors:
- Obnoxious gray hunk headers (`@@ -765,7 +765,7 @@`) that cut across the screen like slabs.
- Blinding fluorescent green and red lines that fatigue the eyes during long code reviews.

`contrast.nvim` treats diffs with the same restraint:
1. **Calm Hunk Headers:** `NeogitHunkHeader` uses subdued background dividers (`bg = p.bg_subtle`) that demarcate changes without dominating the screen.
2. **Restrained Additions (`+`):** Subtle dark forest tint background (`#14241c`) with soft mint green text (`#a3dcbf`). Word-level changes highlight cleanly with `#1f4733`.
3. **Restrained Deletions (`-`):** Subtle dark wine tint background (`#241414`) with soft coral red text (`#dca3a3`). Word-level changes highlight cleanly with `#471f1f`.
4. **Light Mode Symmetry:** Additions use soft mint parchment (`#e2f3eb`) with forest green text (`#196640`); deletions use soft rose (`#f4e6e6`) with deep crimson text (`#832121`).

---

## 5. Contrast Ratios & Luminance Tables

Both variants are calibrated for WCAG AAA compliance and APCA perceptual comfort.

### Dark Variant (OLED `#000000`, Default Accent Hue 220)

| Token | Group / Role | Hex | Luminance | Contrast vs `#000000` |
| :--- | :--- | :--- | :--- | :--- |
| **Peak Elements** | `@function` (defs), `@type`, `@lsp.type.enumMember` | `#ededf0` | `0.85` | **18.0 : 1** (WCAG AAA) |
| **Variables / Calls / Builtins** | `@variable`, `@function.call`, `@type.builtin` | `#c8c8cf` | `0.58` | **12.6 : 1** (WCAG AAA, anti-glare) |
| **Anchors & Returns (Tier 1)** | `@keyword.function`, `@keyword.type`, `@keyword.return` | `#a2b7e2` | `0.47` | **10.4 : 1** (WCAG AAA) |
| **Control Flow (Tier 2)** | `@keyword.control`, `@keyword.repeat`, `@keyword.operator` | `#869dcb` | `0.33` | **7.7 : 1** (WCAG AAA) |
| **Quiet Glue (Tier 3)** | `@keyword` (`let`), `@keyword.modifier`, `@keyword.import` | `#7486aa` | `0.24` | **5.7 : 1** (WCAG AA+) |
| **Constants / Numbers** | `@constant`, `@number`, `@boolean` | `#d1be9e` | `0.53` | **11.6 : 1** (WCAG AAA) |
| **Strings** | `@string`, `@character` | `#bba886` | `0.40` | **9.1 : 1** (WCAG AAA) |
| **Diff Additions** | `DiffAdd`, `NeogitDiffAdd` | `#a3dcbf` on `#14241c` | `0.65` | **10.2 : 1** (Gentle mint) |
| **Diff Deletions** | `DiffDelete`, `NeogitDiffDelete` | `#dca3a3` on `#241414` | `0.45` | **7.8 : 1** (Gentle coral) |
| **Operators / Doc Comments** | `@operator`, `@comment.documentation`, `@attribute` | `#8e8e98` | `0.27` | **6.5 : 1** (Secondary structure) |
| **Paths / Brackets / Comments** | `@namespace`, `@punctuation.bracket`, `@comment` | `#52525c` | `0.09` | **2.7 : 1** (Quiet scaffolding) |
| **Inlay Hints / Gutter** | `LspInlayHint`, `LineNr` | `#35353d` | `0.04` | **1.7 : 1** (Quiet ghost text) |

---

### Light Variant (Paper `#fafafa`, Default Accent Hue 220)

| Token | Group / Role | Hex | Luminance | Contrast vs `#fafafa` |
| :--- | :--- | :--- | :--- | :--- |
| **Peak Elements** | `@function` (defs), `@type`, `@lsp.type.enumMember` | `#121214` | `0.01` | **17.9 : 1** (WCAG AAA) |
| **Variables / Calls / Builtins** | `@variable`, `@function.call`, `@type.builtin` | `#27272a` | `0.02` | **14.3 : 1** (WCAG AAA) |
| **Anchors & Returns (Tier 1)** | `@keyword.function`, `@keyword.type`, `@keyword.return` | `#203a6f` | `0.04` | **10.6 : 1** (WCAG AAA) |
| **Control Flow (Tier 2)** | `@keyword.control`, `@keyword.repeat`, `@keyword.operator` | `#354f82` | `0.08` | **7.8 : 1** (WCAG AAA) |
| **Quiet Glue (Tier 3)** | `@keyword` (`let`), `@keyword.modifier`, `@keyword.import` | `#53668d` | `0.13` | **5.5 : 1** (WCAG AA) |
| **Constants / Numbers** | `@constant`, `@number`, `@boolean` | `#775422` | `0.10` | **6.5 : 1** (WCAG AA+) |
| **Strings** | `@string`, `@character` | `#856332` | `0.14` | **5.3 : 1** (WCAG AA) |
| **Diff Additions** | `DiffAdd`, `NeogitDiffAdd` | `#196640` on `#e2f3eb` | `0.11` | **7.5 : 1** (Rich forest green) |
| **Diff Deletions** | `DiffDelete`, `NeogitDiffDelete` | `#832121` on `#f4e6e6` | `0.09` | **8.2 : 1** (Rich crimson) |
| **Operators / Doc Comments** | `@operator`, `@comment.documentation`, `@attribute` | `#5c5c66` | `0.11` | **6.3 : 1** (Secondary structure) |
| **Paths / Brackets / Comments** | `@namespace`, `@punctuation.bracket`, `@comment` | `#797985` | `0.19` | **4.1 : 1** (Quiet scaffolding) |
| **Inlay Hints / Gutter** | `LspInlayHint`, `LineNr` | `#a6a6b2` | `0.39` | **2.3 : 1** (Quiet ghost text) |

---

## 6. Architecture & Cache Strategy

`contrast.nvim` generates palette shades dynamically from an accent hue degree `[0, 360]`:

1. **On startup or `set_accent(hue)`:**
   - Both `dark` and `light` palette caches are invalidated.
   - HSL-to-RGB conversion executes **only once** for the requested hue.
   - Resulting hex colors are stored in `cached.dark` and `cached.light`.
2. **Subsequent calls (`palette.get(mode)`):**
   - Pure table lookup with $O(1)$ zero-computation cost.
3. **Switching variants:**
   - `colors/contrast.lua`: Sets `vim.o.background = "dark"` and calls `require("contrast").load()`.
   - `colors/contrast-light.lua`: Sets `vim.o.background = "light"` and calls `require("contrast").load()`.
   - Native `:set background=light` / `:set background=dark`: Triggers the `OptionSet background` autocmd which instantly retrieves the cached opposite palette.
