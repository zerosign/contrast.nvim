-- contrast.nvim palette
-- Mono-scale color system optimized for OLED screens
-- Accent color is computed once on set_accent(), cached until next call

local color = require("contrast.color")

local M = {}

-- Cached palette (rebuilt only on set_accent or mode change)
local cached = { dark = nil, light = nil }
local current_hue = 220 -- default blue-gray

-- ============================================================================
-- Base palettes (accent-independent parts)
-- ============================================================================

local base_dark = {
  bg            = "#121214",
  bg_dim        = "#0e0e10", -- slightly deeper for inactive splits/folds
  bg_subtle     = "#18181c", -- subtle lift for floats/menus/hunk headers
  bg_highlight  = "#222228",

  fg            = "#d4d4d8", -- softened off-white matching Alacritty
  fg_bright     = "#e4e4e7", -- crisp without pure #ffffff bloom
  fg_dim        = "#9898a2",
  fg_muted      = "#6b6b76", -- lifted slightly from #52525c so comments stay legible on #121214
  fg_faint      = "#44444e",

  cursor_line   = "#1a1a1f",
  indent        = "#202026",
  border        = "#2e2e36",
  border_active = "#4e4e5c",
  none          = "NONE",
}

local base_light = {
  bg            = "#f4f1ea", -- warm paper matching Alacritty
  bg_dim        = "#ece7dc",
  bg_subtle     = "#e4dfd5",
  bg_highlight  = "#d8d1c2",

  fg            = "#262523",
  fg_bright     = "#161514",
  fg_dim        = "#57544d",
  fg_muted      = "#6e6a62", -- slightly warmer taupe matching eza & Alacritty
  fg_faint      = "#9e998e",

  cursor_line   = "#ebe6db",
  indent        = "#e0dbd0",
  border        = "#cfc9bc",
  border_active = "#969083",
  none          = "NONE",
}

-- ============================================================================
-- Accent generation (runs once per set_accent call)
-- ============================================================================

--- Generate accent colors from a single hue (0-360), graded strictly by saturation and lightness
---@param hue number
---@param dark boolean
---@return table accent
local function gen_accent(hue, dark)
  hue = hue % 360

  if dark then
    -- Dark mode: single-hue luminance & saturation hierarchy (zero hue scatter on OLED)
    return {
      primary   = color.hsl_to_hex(hue, 52, 76), -- fn, return, break (crisp periwinkle)
      secondary = color.hsl_to_hex(hue, 40, 66), -- if, match, while (softer blue-gray)
      tertiary  = color.hsl_to_hex(hue, 24, 56), -- let, mut, pub, use (quiet slate)
      warm      = color.hsl_to_hex(38, 36, 72),  -- literals & constants only
      warm_dim  = color.hsl_to_hex(38, 28, 63),  -- strings
    }
  else
    -- Light mode: single-hue luminance & saturation hierarchy against #fafafa
    return {
      primary   = color.hsl_to_hex(hue, 55, 28),
      secondary = color.hsl_to_hex(hue, 42, 36),
      tertiary  = color.hsl_to_hex(hue, 26, 44),
      warm      = color.hsl_to_hex(35, 55, 30),  -- deep warm bronze
      warm_dim  = color.hsl_to_hex(35, 45, 36),  -- rich warm sepia
    }
  end
end

--- Generate semantic/diagnostic colors shifted slightly from base hue
---@param hue number
---@param dark boolean
---@return table diagnostic
local function gen_diagnostic(hue, dark)
  if dark then
    return {
      error = color.hsl_to_hex(0,   48, 68),   -- clear soft red
      warn  = color.hsl_to_hex(38,  55, 68),   -- amber
      info  = color.hsl_to_hex(hue, 45, 72),   -- follows accent
      hint  = color.hsl_to_hex(160, 45, 68),   -- teal
    }
  else
    return {
      error = color.hsl_to_hex(0,   55, 36),
      warn  = color.hsl_to_hex(38,  70, 32),
      info  = color.hsl_to_hex(hue, 50, 32),
      hint  = color.hsl_to_hex(160, 55, 30),
    }
  end
end

--- Generate visual/UI accent colors
---@param hue number
---@param dark boolean
---@return table ui
local function gen_ui(hue, dark)
  if dark then
    return {
      visual      = color.hsl_to_hex(hue, 22, 15),
      match_paren = color.hsl_to_hex(hue, 22, 18),
    }
  else
    return {
      visual      = color.hsl_to_hex(hue, 25, 88),
      match_paren = color.hsl_to_hex(hue, 22, 84),
    }
  end
end

--- Generate diff colors for git / neogit / diffview
---@param dark boolean
---@return table diff
local function gen_diff(dark)
  if dark then
    return {
      add_bg     = color.hsl_to_hex(150, 30, 11),  -- subtle dark green tint
      add_fg     = color.hsl_to_hex(150, 45, 75),  -- soft mint text
      add_inline = color.hsl_to_hex(150, 40, 20),  -- word-diff add
      del_bg     = color.hsl_to_hex(0,   30, 11),  -- subtle dark red tint
      del_fg     = color.hsl_to_hex(0,   45, 75),  -- soft coral text
      del_inline = color.hsl_to_hex(0,   40, 20),  -- word-diff delete
      change_bg  = "#161622",
      change_fg  = "#a2b7e2",
    }
  else
    return {
      add_bg     = color.hsl_to_hex(150, 40, 92),
      add_fg     = color.hsl_to_hex(150, 60, 25),
      add_inline = color.hsl_to_hex(150, 50, 84),
      del_bg     = color.hsl_to_hex(0,   40, 93),
      del_fg     = color.hsl_to_hex(0,   60, 32),
      del_inline = color.hsl_to_hex(0,   50, 85),
      change_bg  = "#edf0f8",
      change_fg  = "#203a6f",
    }
  end
end

--- Build full palette for a mode at a given hue (cached)
---@param mode "dark" | "light"
---@param hue number 0-360
---@return table palette
local function build(mode, hue)
  local base = mode == "dark" and base_dark or base_light
  local dark = mode == "dark"
  local accent = gen_accent(hue, dark)
  local diag = gen_diagnostic(hue, dark)
  local ui = gen_ui(hue, dark)
  local diff = gen_diff(dark)

  -- Merge into single palette table
  local p = {}
  for k, v in pairs(base) do p[k] = v end
  p.accent = accent
  p.diagnostic = diag
  p.visual = ui.visual
  p.match_paren = ui.match_paren
  p.diff = diff
  return p
end

-- ============================================================================
-- Public API
-- ============================================================================

--- Get palette for mode (uses cache)
---@param mode "dark" | "light"
---@return table
function M.get(mode)
  mode = mode or "dark"
  if not cached[mode] then
    cached[mode] = build(mode, current_hue)
  end
  return cached[mode]
end

--- Set accent hue and rebuild palette cache
---@param hue number 0-360
function M.set_accent(hue)
  current_hue = hue % 360
  -- Invalidate both caches
  cached.dark = nil
  cached.light = nil
end

--- Get current accent hue
---@return number
function M.get_hue()
  return current_hue
end

return M
