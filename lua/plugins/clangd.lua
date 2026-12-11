-- Mason has no clangd build for Linux aarch64, so use the system one there
-- (Fedora: clang-tools-extra). Other machines keep using Mason's.
return {
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      local u = vim.uv.os_uname()
      if u.sysname == "Linux" and u.machine == "aarch64" then
        opts.servers = opts.servers or {}
        opts.servers.clangd = vim.tbl_deep_extend("force", opts.servers.clangd or {}, { mason = false })
      end
    end,
  },
}
