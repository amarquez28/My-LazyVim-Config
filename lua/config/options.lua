-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Clipboard over OSC 52 when in an SSH session (Ghostty -> herdr -> ssh into
-- the VM), or on a Linux machine with no clipboard tool: yanks are sent as an
-- escape sequence through ssh/herdr to Ghostty, which puts them on the local
-- clipboard. Paste reads Neovim's own register so Ghostty never has to prompt
-- for clipboard-read permission. Local macOS keeps using pbcopy/pbpaste.
local over_ssh = vim.env.SSH_TTY ~= nil or vim.env.SSH_CONNECTION ~= nil
local no_linux_clip = vim.fn.has("linux") == 1
  and vim.fn.executable("wl-copy") == 0
  and vim.fn.executable("xclip") == 0
  and vim.fn.executable("xsel") == 0
if over_ssh or no_linux_clip then
  local osc52 = require("vim.ui.clipboard.osc52")
  local function paste()
    return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
  end
  vim.g.clipboard = {
    name = "OSC 52",
    copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
    paste = { ["+"] = paste, ["*"] = paste },
  }
  -- LazyVim turns off unnamedplus over SSH; turn it back on so plain y/p use
  -- the clipboard above.
  vim.opt.clipboard = "unnamedplus"
end
