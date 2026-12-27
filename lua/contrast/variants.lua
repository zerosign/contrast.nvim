-- contrast.nvim: time-of-day palettes (dawn, noon, afternoon, dusk, night) and
-- focus modes (read, write, learn).
--
-- UI and plugin groups come from highlights.lua. Syntax groups are defined here,
-- from nine roles that are the same in every language. Captures ending in
-- `contrast_*` come from after/queries; other themes see their parent capture.

local M = {}

M.palettes = require("contrast.palettes")
M.names = { "dawn", "noon", "afternoon", "dusk", "night" }
M.focuses = { "read", "write", "learn" }

--- Palette used when 'background' is flipped while a variant is active
M.counterpart = { dawn = "night", noon = "dusk", afternoon = "dusk", dusk = "afternoon", night = "dawn" }

--- Express a variant in the shape highlights.lua expects
local function to_plugin_palette(c)
  return {
    bg = c.bg, bg_dim = c.line, bg_subtle = c.float, bg_highlight = c.sel,
    fg = c.fg, fg_bright = c.strong, fg_dim = c.doc, fg_muted = c.comment, fg_faint = c.hint,
    cursor_line = c.line, indent = c.border, border = c.border, border_active = c.hint, none = "NONE",
    accent = { primary = c.accent, secondary = c.accent, tertiary = c.accent_quiet, warm = c.value, warm_dim = c.string },
    diagnostic = { error = c.error, warn = c.warn, info = c.accent, hint = c.ok },
    visual = c.sel, match_paren = c.sel,
    diff = {
      add_bg = c.add_bg, add_fg = c.ok, add_inline = c.add_inline,
      del_bg = c.del_bg, del_fg = c.error, del_inline = c.del_inline,
      change_bg = c.change_bg, change_fg = c.accent,
    },
  }
end

--- The roles, for one palette and focus mode
local function roles(c, focus, comments)
  local italic = comments.italic ~= false
  local r = {
    define   = { fg = c.accent, bold = true },         -- func, struct, class, impl
    exit     = { fg = c.accent },                      -- return, throw, ?
    branch   = { fg = c.accent, italic = true },       -- if, match, await
    scaffold = { fg = c.accent_quiet },                -- let, pub, import, end
    def      = { fg = c.strong, bold = true },         -- the name being defined
    type     = { fg = c.strong },
    builtin  = { fg = c.fg },                          -- built-in types
    name     = { fg = c.fg },
    param    = { fg = c.fg },
    value    = { fg = c.value },
    string   = { fg = c.string },
    glue     = { fg = c.quiet },
    comment  = { fg = c.comment, italic = italic, bold = comments.bold },
    doc      = { fg = c.doc, italic = italic, bold = comments.bold },
  }
  if focus == "write" then
    r.define, r.exit, r.branch = r.scaffold, r.scaffold, r.scaffold
    r.type, r.value = r.name, r.string
  elseif focus == "learn" then
    r.type = { fg = c.type }
    r.builtin = r.type
    r.param = { fg = c.param }
    r.comment = r.doc
  end
  return r
end

-- role -> captures (without the leading "@")
local captures = {
  define = { "keyword.function", "keyword.type", "keyword.definition", "keyword.contrast_define",
    "keyword.operator.contrast_define" },
  exit = { "keyword.return", "keyword.exception", "keyword.control.return", "keyword.control.trycatch",
    "keyword.debug", "function.macro", "operator.contrast_exit" },
  branch = { "keyword.conditional", "keyword.repeat", "keyword.control", "keyword.operator",
    "keyword.contrast_branch", "keyword.coroutine.contrast_branch", "punctuation.delimiter.contrast_branch" },
  scaffold = { "keyword", "keyword.import", "keyword.modifier", "keyword.storage", "keyword.coroutine", "type.qualifier",
    "keyword.contrast_quiet", "keyword.function.contrast_quiet", "keyword.conditional.contrast_quiet",
    "attribute.sql", "keyword.repeat.contrast_quiet", "keyword.type.contrast_quiet", "keyword.operator.contrast_quiet" },
  def = { "function", "function.method", "method", "type.definition", "type.contrast_def", "constructor.contrast_def" },
  type = { "type", "constructor", "tag", "constant.contrast_variant", "property.yaml", "property.toml",
    "property.json", "field.yaml" },
  builtin = { "type.builtin" },
  name = { "variable", "variable.builtin", "variable.member", "property", "field", "function.call",
    "function.builtin", "function.method.call", "method.call", "tag.attribute", "constructor.lua", "variable.parameter.fish", "none" },
  param = { "variable.parameter" },
  value = { "constant", "constant.builtin", "constant.macro", "boolean", "number", "number.float", "string.escape",
    "string.special.symbol", "character.special", "markup.raw" },
  string = { "string", "string.regexp", "string.special", "character" },
  glue = { "punctuation", "punctuation.delimiter", "punctuation.bracket", "punctuation.special", "operator", "module",
    "module.builtin", "attribute.builtin",
    "namespace", "attribute", "decorator", "label", "tag.delimiter", "markup.list", "markup.link",
    "function.macro.contrast_attribute", "type.contrast_attribute", "variable.contrast_attribute",
    "keyword.contrast_attribute", "punctuation.special.contrast_attribute" },
  comment = { "comment", "keyword.directive", "module.ocaml", "markup.link.url" },
  doc = { "comment.documentation", "string.documentation", "markup.quote" },
}

-- Legacy :syntax groups, for filetypes without a parser (AsciiDoc among them)
local legacy = {
  Comment = "comment", SpecialComment = "doc",
  Constant = "value", Number = "value", Boolean = "value", Float = "value", SpecialChar = "value",
  String = "string", Character = "string",
  Identifier = "name", Special = "name", Function = "def", Type = "type", Structure = "define", Typedef = "define", Tag = "type",
  Statement = "exit", Keyword = "exit", Exception = "exit", Macro = "exit",
  Conditional = "branch", Repeat = "branch",
  PreProc = "scaffold", Include = "scaffold", Define = "scaffold", PreCondit = "scaffold", StorageClass = "scaffold",
  Operator = "glue", Delimiter = "glue", Label = "glue",
}

local semantic_types = { "class", "comment", "decorator", "enum", "enumMember", "event", "function", "interface",
  "keyword", "macro", "method", "modifier", "namespace", "number", "operator", "property", "regexp", "string", "struct",
  "type", "typeParameter", "variable" }

--- Build every highlight group for a variant
---@param name string
---@param focus string
---@param config table plugin configuration
---@return table highlights, table palette
function M.build(name, focus, config)
  local c = M.palettes[name]
  local p = to_plugin_palette(c)
  local base = require("contrast.highlights").build(p, config)

  local h = {}
  for group, opts in pairs(base) do
    if group:sub(1, 1) ~= "@" then h[group] = opts end
    if group:find("Border$") then h[group] = { fg = c.hint, bg = opts.bg } end
  end

  local r = roles(c, focus, (config.styles or {}).comments or {})
  for role, list in pairs(captures) do
    for _, capture in ipairs(list) do
      -- Neovim merges bold/italic from every capture on a token. The corrective
      -- captures must replace the parent's style, not add to it.
      h["@" .. capture] = capture:find("contrast_", 1, true)
          and vim.tbl_extend("force", r[role], { nocombine = true }) or r[role]
    end
  end
  for group, role in pairs(legacy) do h[group] = r[role] end

  h["@comment.error"] = { fg = c.error, bold = true }
  h["@comment.warning"] = { fg = c.warn, bold = true }
  h["@comment.todo"] = { fg = c.accent, bold = true }
  h["@comment.note"] = { fg = c.ok, bold = true }
  h["@diff.plus"], h["@diff.minus"], h["@diff.delta"] = { fg = c.ok }, { fg = c.error }, { fg = c.warn }

  h["@markup.heading"] = { fg = c.strong, bold = true }
  h["@markup.strong"], h["@markup.italic"] = { bold = true }, { italic = true }
  h["@markup.strikethrough"] = { strikethrough = true }
  h["@markup.link.label"] = { fg = c.accent, underline = true }
  h["@markup.raw.block"] = {}

  -- Tree-sitter owns the colours. A language server only adds what a parser cannot
  -- know: which identifiers in a function body are parameters.
  for _, t in ipairs(semantic_types) do h["@lsp.type." .. t] = {} end
  h["@lsp.type.parameter"] = focus == "learn" and r.param or {}

  h.LineNr = { fg = c.hint }
  h.CursorLineNr = { fg = c.comment }
  h.Search = { fg = c.strong, bg = c.sel }
  h.IncSearch = { fg = c.bg, bg = c.accent }
  h.CurSearch = { fg = c.bg, bg = c.accent, bold = true }
  h.Directory = { fg = c.accent }

  -- Keep syntax colours inside diffs; the +/- signs and tint carry the change
  h.DiffAdd = { bg = c.add_bg }
  h.DiffDelete = { fg = c.quiet, bg = c.del_bg }
  h.DiffChange = { bg = c.change_bg }
  h.DiffText = { bg = c.add_inline, bold = true }

  for sign, colour in pairs({ Error = c.error, Warn = c.warn, Info = c.accent, Hint = c.ok, Ok = c.ok }) do
    h["Diagnostic" .. sign] = { fg = colour }
  end

  return h, p
end

--- Sixteen terminal colours. In light palettes 0/8 stay near the background and 7/15
--- near the text, so that programs which assume a dark terminal remain readable.
function M.terminal(name)
  local c = M.palettes[name]
  return {
    c.float, c.error, c.ok, c.warn, c.accent, c.param, c.type, c.fg,
    c.quiet, c.error, c.ok, c.warn, c.accent, c.param, c.type, c.strong,
  }
end

return M
