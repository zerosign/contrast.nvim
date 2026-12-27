-- :Contrast [palette] [focus], in either order
if vim.g.loaded_contrast then return end
vim.g.loaded_contrast = true

vim.api.nvim_create_user_command("Contrast", function(cmd)
  local contrast, variants = require("contrast"), require("contrast.variants")
  local name, focus
  for _, arg in ipairs(cmd.fargs) do
    if variants.palettes[arg] then
      name = arg
    elseif vim.tbl_contains(variants.focuses, arg) then
      focus = arg
    else
      vim.notify(("contrast: %q is not a palette or focus mode"):format(arg), vim.log.levels.ERROR)
      return
    end
  end
  if focus then contrast.set_focus(focus) end
  if name then vim.cmd.colorscheme("contrast-" .. name) end
  if not name and not focus then
    vim.notify(("%s, focus: %s"):format(vim.g.colors_name or "none", contrast.config.focus))
  end
end, {
  nargs = "*",
  desc = "Switch contrast.nvim palette and focus mode",
  complete = function(lead)
    local variants = require("contrast.variants")
    return vim.tbl_filter(function(s) return vim.startswith(s, lead) end,
      vim.list_extend(vim.deepcopy(variants.names), variants.focuses))
  end,
})
