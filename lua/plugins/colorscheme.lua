-- Colorscheme follows the desktop theme from ~/dotfiles (~/.config/rice/theme.conf):
--   RICE_THEME=mono    -> lackluster (monochrome)
--   anything else / no file -> gruvbox (hard)
local function rice_theme()
  local f = io.open(vim.fn.expand("~/.config/rice/theme.conf"), "r")
  if not f then
    return "gruvbox"
  end
  local text = f:read("*a")
  f:close()
  return text:match("RICE_THEME=([%w-]+)") or "gruvbox"
end
local mono = rice_theme() == "mono"

return {
  -- add gruvbox
  {
    "ellisonleao/gruvbox.nvim",
    lazy = mono,
    priority = 1000,
    opts = {
      contrast = "hard",
      transparent_mode = true,
    },
  },
  -- monochrome theme for the mono desktop
  {
    "slugbyte/lackluster.nvim",
    lazy = not mono,
    priority = 1000,
    opts = {
      tweak_background = {
        normal = "none", -- transparent, like gruvbox above
      },
    },
  },
  --{
  -- "dgrco/hearthlight.nvim",
  --priority = 1000,
  --config = function()
  -- require("hearthlight").setup({
  -- variant = "ember",
  --  italics = false,
  -- })
  --  vim.cmd("colorscheme hearthlight")
  -- end,
  --},
  -- Configure LazyVim to load the theme
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = mono and "lackluster" or "gruvbox",
    },
  },
}
