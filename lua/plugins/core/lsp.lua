return {
  {
    "neovim/nvim-lspconfig",

    dependencies = {

      -- Telescope
      {
        "nvim-telescope/telescope.nvim",
        dependencies = {
          "nvim-lua/plenary.nvim",
          {
            "nvim-telescope/telescope-fzf-native.nvim",
            build = "make",
          },
        },
      },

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
            "clangd",
            "debugpy",
            "html-lsp",
            "lua-language-server",
            "pyright",
            "ruff",
          },
        },
      },

      -- LazyDev
      {
        "folke/lazydev.nvim",
        ft = "lua", -- only load on lua files
        opts = {
          library = {
            -- See the configuration section for more details
            -- Load luvit types when the `vim.uv` word is found
            { path = "${3rd}/luv/library", words = { "vim%.uv" } },
          },
        },
      },
    },

    -- LSP configuration
    config = function()
      -- Global diagnostics
      vim.diagnostic.config({
        virtual_text = {
          prefix = "●",
        },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = "󰅚",
            [vim.diagnostic.severity.WARN] = "󰀪",
            [vim.diagnostic.severity.INFO] = "󰋽",
            [vim.diagnostic.severity.HINT] = "󰌶",
          },
        },
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        float = { border = "rounded", source = "if_many" },
      })

      -- Lua
      vim.lsp.config("lua_ls", {
        cmd = {
          "lua-language-server",
          "--logpath=" .. vim.fs.joinpath(vim.fn.stdpath("cache"), "lua_ls", "log"),
          "--metapath=" .. vim.fs.joinpath(vim.fn.stdpath("cache"), "lua_ls", "meta"),
        },
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
            workspace = {
              library = vim.api.nvim_get_runtime_file("", true),
              checkThirdParty = false,
            },
            telemetry = { enable = false },
          },
        },
      })

      -- Python
      vim.lsp.config("pyright", {
        settings = {
          pyright = { disableOrganizeImports = true }, -- Let ruff own import sorting
        },
      })

      vim.lsp.config("ruff", {
        cmd = { "ruff", "server" },
      })

      -- C/C++
      vim.lsp.config("clangd", {
        cmd = {
          "clangd",
          "--background-index",
          "--clang-tidy",
        },
      })

      -- Matlab

      vim.g.filetype_m = "matlab" -- stop .m files being detected as objc

      -- Returns MATLAB's root dir if `matlab` is on PATH and version >= min, else nil
      local function find_matlab(min)
        local exe = vim.fn.exepath("matlab")
        if exe == "" then
          return
        end
        local real = vim.uv.fs_realpath(exe) -- resolve symlinks (Linux/macOS)
        if not real then
          return
        end
        local root = vim.fs.dirname(vim.fs.dirname(real)) -- <root>/bin/matlab -> <root>
        local f = io.open(root .. "/VersionInfo.xml")
        if not f then
          return
        end
        local major, minor = f:read("*a"):match("<version>(%d+)%.(%d+)")
        f:close()
        if major and vim.version.ge({ tonumber(major), tonumber(minor), 0 }, min) then
          return root
        end
      end
      local root = find_matlab({ 9, 11, 0 }) -- 9.11 = R2021b, the minimum the server supports
      if root then
        vim.lsp.config("matlab_ls", { settings = { MATLAB = { installPath = root } } })
        vim.lsp.enable("matlab_ls")
      end

      -- Enable LSPs
      vim.lsp.enable({ "clangd", "lua_ls", "pyright", "ruff" })

      -- Keybind for diagnostic details
      vim.keymap.set("n", "<leader>e", function()
        -- Make the diagnostic float focusable. Enter with the same command.
        vim.diagnostic.open_float(nil, { focus = true, scope = "line" })
      end, { desc = "Show diagnostics" })

      --Keymaps
      local tb = require("telescope.builtin")
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local function map(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
          end

          local opts_sym = require("telescope.themes").get_ivy({
            layout_config = { height = 0.50 },
          })

          local padding = 6
          local function apply_lsp_doc_sym_config(w_frac)
            local total_width = math.floor(vim.o.columns) / 2 - padding
            local sym_width = math.floor(total_width * w_frac)
            return vim.tbl_extend("force", opts_sym, {
              symbol_width = sym_width,
              symbol_type_width = total_width - sym_width,
            })
          end
          local function apply_lsp_dyn_ws_sym_config(w_frac1, w_frac2)
            local total_width = math.floor(vim.o.columns) / 2 - padding
            local sym_width1 = math.floor(total_width * w_frac1)
            local sym_width2 = math.floor(total_width * w_frac2)
            return vim.tbl_extend("force", opts_sym, {
              path_display = { "tail" },
              fname_width = sym_width1,
              symbol_width = sym_width2,
              symbol_type_width = total_width - sym_width1 - sym_width2,
            })
          end

          -- Navigation
          map("<leader>ld", tb.lsp_definitions, "Go to definition")
          map("<leader>lD", vim.lsp.buf.declaration, "Go to declaration")
          map("<leader>lr", tb.lsp_references, "List references")
          map("<leader>li", tb.lsp_implementations, "List implementations")
          map("<leader>lt", tb.lsp_type_definitions, "Go to type definition")
          map("<leader>lR", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>la", vim.lsp.buf.code_action, "Code action")
          map("<leader>le", function()
            tb.diagnostics({ bufnr = 0 })
          end, "Buffer diagnostic list")
          map("<leader>lE", tb.diagnostics, "Project diagnostic list")
          map("<leader>ls", function()
            tb.lsp_document_symbols(apply_lsp_doc_sym_config(0.75))
          end, "Document symbols")
          map("<leader>lS", function()
            tb.lsp_dynamic_workspace_symbols(apply_lsp_dyn_ws_sym_config(0.45, 0.45))
          end, "Workspace symbols")
        end,
      })
    end,
  },
}
