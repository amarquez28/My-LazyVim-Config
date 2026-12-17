-- CodeCompanion: AI chat / inline edits / agent tools with local models
-- (Ollama, LM Studio), similar to Zed's agent panel.
--
-- Where the model servers live:
--   * Inside an OrbStack VM they run on the Mac host -> host.orb.internal
--   * On the Mac itself (or any other machine)        -> localhost
--   * OLLAMA_HOST / LMSTUDIO_HOST env vars override either.
local function host()
  if vim.uv.fs_stat("/opt/orbstack-guest") then
    return "host.orb.internal"
  end
  return "localhost"
end

-- Ollama model settings, sent with every request.
--   ctx:        context window in tokens. Bigger = longer chats/more files,
--               but more RAM (qwen4 35B at 32K uses ~24.5 GB of the 64 GB).
--   keep_alive: how long Ollama keeps the model loaded after a request.
--               "-1m" (any negative) = never unload; "30m", "2h" also work.
local ollama_ctx = 65536
local ollama_keep_alive = "-1m"

return {
  {
    "olimorris/codecompanion.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" },
    cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions", "CodeCompanionCmd" },
    keys = {
      { "<leader>aa", "<cmd>CodeCompanionChat Toggle<cr>", mode = { "n", "v" }, desc = "AI Chat (toggle)" },
      { "<leader>an", "<cmd>CodeCompanionChat<cr>", desc = "AI New Chat" },
      { "<leader>ap", "<cmd>CodeCompanionActions<cr>", mode = { "n", "v" }, desc = "AI Actions" },
      { "<leader>ac", "<cmd>CodeCompanionChat Add<cr>", mode = "v", desc = "AI Add Selection to Chat" },
      { "<leader>ai", ":CodeCompanion ", mode = { "n", "v" }, desc = "AI Inline Prompt" },
    },
    opts = {
      adapters = {
        http = {
          ollama = function()
            return require("codecompanion.adapters").extend("ollama", {
              env = {
                url = os.getenv("OLLAMA_HOST") or ("http://" .. host() .. ":11434"),
              },
              schema = {
                num_ctx = { default = ollama_ctx },
                keep_alive = { default = ollama_keep_alive },
              },
            })
          end,
          lm_studio = function()
            return require("codecompanion.adapters").extend("openai_compatible", {
              name = "lm_studio",
              formatted_name = "LM Studio",
              env = {
                url = os.getenv("LMSTUDIO_HOST") or ("http://" .. host() .. ":1234"),
                api_key = "lm-studio",
              },
            })
          end,
        },
      },
      interactions = {
        chat = {
          adapter = "ollama",
          opts = {
            -- Trim/summarize long chats before they overflow num_ctx. Token
            -- counts, because qwen4 reports a 1M max and percentage triggers
            -- would be computed from that, not from ollama_ctx.
            context_management = {
              editing = { trigger = math.floor(ollama_ctx * 0.75) },
              compaction = { trigger = math.floor(ollama_ctx * 0.9) },
            },
          },
        },
        inline = { adapter = "ollama" },
        cmd = { adapter = "ollama" },
      },
    },
  },

  -- Render markdown nicely inside the chat buffer too
  {
    "MeanderingProgrammer/render-markdown.nvim",
    optional = true,
    ft = { "codecompanion", "codecompanion_chat_input" },
    opts = function(_, opts)
      opts.file_types = opts.file_types or { "markdown" }
      for _, ft in ipairs({ "codecompanion", "codecompanion_chat_input" }) do
        if not vim.tbl_contains(opts.file_types, ft) then
          table.insert(opts.file_types, ft)
        end
      end
    end,
  },
}
