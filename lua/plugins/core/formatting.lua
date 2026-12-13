return {
  {
    "stevearc/conform.nvim",
    dependencies = {
      -- Mason
      {
        "mason-org/mason.nvim",
        opts = {},
      },

      -- Mason tool installer
      {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        opts = {
          ensure_installed = {
            "clang-format",
            "prettierd",
            "ruff",
            "stylua",
          },
        },
      },
    },
    event = { "BufNewFile", "BufReadPre", "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>F",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = "",
        desc = "[F]ormat Buffer",
      },
    },
    opts = {
      formatters_by_ft = {
        c = { "clang-format" },
        cpp = { "clang-format" },
        css = { "prettierd" },
        html = { "prettierd" },
        javascript = { "prettierd" },
        json = { "prettierd" },
        lua = { "stylua" },
        python = { "ruff_format" },
        yaml = { "prettierd" },
      },
      format_on_save = {
        timeout_ms = 500,
        lsp_format = "fallback", -- use LSP formatting only if no conform formatter is configured for the filetype
      },
    },
  },
}
