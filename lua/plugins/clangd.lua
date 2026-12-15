-- Use a system clangd when one is on PATH (Gentoo/Fedora llvm, Xcode, etc.);
-- otherwise let Mason install and manage it. Mason also has no clangd build
-- for Linux aarch64, so those machines need a system clangd.
local has_system_clangd = vim.fn.executable("clangd") == 1

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        clangd = { mason = not has_system_clangd },
      },
    },
  },
}
