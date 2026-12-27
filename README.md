# contrast.nvim

Minimalist OLED-optimized Neovim colorscheme with Tree-sitter support.

## Preview

### Dark (`contrast`)

![contrast dark preview](docs/assets/preview-dark.jpg)

### Light (`contrast-light`)

![contrast light preview](docs/assets/preview-light.jpg)

### Time-of-day palettes

`contrast-dawn`, `contrast-noon`, `contrast-afternoon`, `contrast-dusk` and `contrast-night`, each with a
`read`, `write` or `learn` focus mode. Measured values are in [docs/palettes.md](docs/palettes.md).

```vim
:colorscheme contrast-dusk
:Contrast night learn   " palette, focus mode, or both
:Contrast write         " focus mode only
:set background=light   " moves to the light counterpart
```

Set the starting mode with `setup({ focus = "read" })`. The `accent` option applies to `contrast` and
`contrast-light` only, because these palettes are tuned for one accent.

To start in the palette that `switch_theme` last chose:

```lua
local function saved(name, default)
  local ok, lines = pcall(vim.fn.readfile, vim.fn.expand("~/.config/themes/" .. name))
  return ok and lines[1] or default
end
require("contrast").setup({ focus = saved("focus", "read") })
vim.cmd.colorscheme("contrast-" .. saved("palette", "afternoon"))
```

## Design Philosophy

- **Mono-scale color system**: Uses variations of a single hue family instead of multiple vibrant colors. Reduces cognitive load and eye fatigue.
- **OLED optimized**: Pure black background (`#000000`) for maximum power savings and infinite contrast on OLED displays.
- **Importance-driven luminance hierarchy**: Contrast and perceived luminance indicate importance. Functions and declarations serve as scanning anchors, keywords provide clear structural control flow, and operators/comments stay secondary.
- **Perceptual contrast (WCAG AAA & APCA)**: Calibrated against halation/glare on dark backgrounds and washing out on paper backgrounds. See [docs/color-theory.md](docs/color-theory.md) for full color science notes.

## Color Hierarchy

```
Func Defs / User Types    ██████████  Peak luminance (bold scanning anchors)
Calls / Builtins / Vars   ████████    Softened body text (anti-glare, 12.6:1 / 14.3:1)
Anchors & Returns         ████████    Primary accent (bold structural signposts)
Control Flow              ███████     Secondary accent (same hue, softer luminance, italic)
Quiet Glue / Modifiers    ██████      Tertiary accent (same hue, low-saturation slate)
Constants / Numbers       ████████    Warm sand / bronze (literals & constants only)
Strings                   ██████      Warm parchment / sepia
Operators / Docstrings    ████        Subdued secondary structure
Paths / Brackets / Comm.  ██          Muted scaffolding (std::io::, {}, comments)
Inlay Hints / Gutter      █           Ghost background structure
```

## Supported Languages

Optimized Tree-sitter & LSP highlights for:

- **Config**: YAML, JSON, TOML
- **Web & Frontend**: TypeScript, JavaScript, JSX, TSX, HTML
- **Systems & Modern**: Rust, Go, C, C++, Zig
- **JVM & Enterprise**: Java, Scala, Kotlin
- **Functional & Scientific**: OCaml, Julia, Python, Prolog
- **Documentation & Notes**: Markdown, AsciiDoc
- **Scripting & Shells**: Fish shell, Bash, Lua, Vimscript

## Installation

### lazy.nvim (Recommended)

```lua
{
  "zerosign/contrast.nvim",
  priority = 1000,
  opts = {
    accent = 160,  -- teal (0-360 hue in degrees)
  },
  config = function(_, opts)
    require("contrast").setup(opts)
    vim.cmd("colorscheme contrast")
  end,
}
```

### Local (from filesystem)

```lua
{
  dir = "~/path/to/contrast.nvim",
  name = "contrast",
  priority = 1000,
  opts = {},
  config = function(_, opts)
    require("contrast").setup(opts)
    vim.cmd("colorscheme contrast")
  end,
}
```

## Configuration

```lua
require("contrast").setup({
  -- Accent hue in degrees (0-360)
  -- Determines the accent color for keywords, types, and highlights
  -- Examples: 0=red, 30=orange, 120=green, 160=teal, 220=blue-gray (default), 280=purple
  accent = 220,

  -- Remove background for terminal transparency
  transparent = false,

  -- Highlight current line
  cursorline = true,

  -- Dim inactive windows (text + syntax groups) for distraction-free reading
  dim_inactive = true,

  -- Granular font weight & style customization
  styles = {
    keywords   = { bold = true },    -- keywords & control flow
    functions  = { bold = false },   -- function declarations & calls
    types      = { bold = false },   -- types, structs, interfaces
    attributes = { italic = true },  -- attributes, decorators (#[derive], #[from])
    comments   = { italic = true },  -- comments
  },

  -- Plugin integrations
  integrations = {
    treesitter = true,
    telescope = true,
    neotree = true,
    gitsigns = true,
    lazy = true,
    mason = true,
    which_key = true,
    fidget = true,
    mini = true,
    indent_blankline = true,
    diffview = true,
  },
})
```

## Commands

### Runtime accent color

Change the accent color at runtime (palette is cached, no performance impact):

```vim
" Cycle through preset hues (bind these in your config)
:lua require("contrast").set_accent(160)   " teal
:lua require("contrast").set_accent(220)   " blue-gray (default)
:lua require("contrast").set_accent(0)     " red
:lua print(require("contrast").get_hue())  " show current accent
```

### Background mode

Switch via standard Vim background options or colorscheme commands:

```vim
" Switch via standard option
:set background=dark
:set background=light

" Or switch via colorscheme picker / command
:colorscheme contrast        " OLED dark mode
:colorscheme contrast-light  " Off-white paper light mode
```

The theme responds to `OptionSet background` automatically and retrieves cached palettes with zero overhead.

## Recommended Settings

```vim
set termguicolors
set nocursorcolumn
set noshowmode  " Statusline shows mode

" Recommended fonts
" - Intel One Mono
" - UbuntuMono Nerd Font Propo
```

## How It Works

Palettes are calculated once per accent hue and cached for instant switching with calibrated contrast ratios and optical ergonomics. For full contrast ratios, APCA scores, and optical ergonomics, see [docs/color-theory.md](docs/color-theory.md).

### Dark Mode (OLED pitch black)

- **Background**: `#000000` (pure black, maximum OLED battery savings)
- **Func Defs & User Types**: `#ededf0` (peak luminance scanning anchor, bold defs, 18.0:1 contrast)
- **Calls, Builtins & Variables**: `#c8c8cf` (softened anti-glare light gray, 12.6:1 contrast)
- **Anchors & Returns (`fn`, `struct`, `return`)**: `#a2b7e2` (primary accent, 10.4:1 contrast, bold)
- **Control Flow (`if`, `match`, `while`)**: `#869dcb` (secondary accent, same hue, 7.7:1 contrast, italic)
- **Quiet Glue (`let`, `mut`, `pub`, `use`)**: `#7486aa` (tertiary slate, same hue, 5.7:1 contrast)
- **Constants & Numbers**: `#d1be9e` (clean warm sand, 11.6:1 contrast)
- **Strings**: `#bba886` (warm parchment, 9.1:1 contrast)
- **Paths, Brackets & Comments**: `#52525c` (quiet scaffolding; docstrings at `#8e8e98`)

### Light Mode (Paper off-white)

- **Background**: `#fafafa` (off-white, reduced glare)
- **Func Defs & User Types**: `#121214` (peak contrast anchor, bold defs, 17.9:1 contrast)
- **Calls, Builtins & Variables**: `#27272a` (dark charcoal body text, 14.3:1 contrast)
- **Anchors & Returns (`fn`, `struct`, `return`)**: `#203a6f` (primary accent, 10.6:1 contrast, bold)
- **Control Flow (`if`, `match`, `while`)**: `#354f82` (secondary accent, same hue, 7.8:1 contrast, italic)
- **Quiet Glue (`let`, `mut`, `pub`, `use`)**: `#53668d` (tertiary slate, same hue, 5.5:1 contrast)
- **Constants & Numbers**: `#775422` (deep warm bronze, 6.5:1 contrast)
- **Strings**: `#856332` (rich warm sepia, 5.3:1 contrast)
- **Paths, Brackets & Comments**: `#797985` (clear muted tone, 4.1:1 contrast)

## Plugin Support

Built-in highlights for:

- [Telescope](https://github.com/nvim-telescope/telescope.nvim)
- [Neo-tree](https://github.com/nvim-neo-tree/neo-tree.nvim)
- [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim)
- [lazy.nvim](https://github.com/folke/lazy.nvim)
- [mason.nvim](https://github.com/williamboman/mason.nvim)
- [which-key.nvim](https://github.com/folke/which-key.nvim)
- [fidget.nvim](https://github.com/j-hui/fidget.nvim)
- [mini.nvim](https://github.com/echasnovski/mini.nvim)
- [indent-blankline.nvim](https://github.com/lukas-reineke/indent-blankline.nvim)
- [diffview.nvim](https://github.com/sindrets/diffview.nvim)
- [Neogit](https://github.com/NeogitOrg/neogit)

## License

MIT
