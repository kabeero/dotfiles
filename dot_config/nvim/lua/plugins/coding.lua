return {
  { "nvim-mini/mini.pairs", enabled = false },
  {
    "Exafunction/codeium.nvim",
    lazy = true,
    opts = {
      enterprise_mode = true,
      api = { host = "enterprise-url.com", path = "/_route/api_server" },
    },
    enabled = false,
  },
  {
    "kylechui/nvim-surround",
    event = "VeryLazy",
    opts = {
      aliases = { ["b"] = false },
      surrounds = {
        ["$"] = { add = { "${", "}" }, find = "$%b{}", delete = "^(..)().-(.)()$" },
        ["b"] = { add = { "**", "**" }, find = "%*%*.-%*%*", delete = "^(%*%*?)().-(%*%*?)()$" },
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      opts.servers = opts.servers or {}

      -- On Linux, libuv has no recursive fs_event watcher, so Neovim's
      -- didChangeWatchedFiles spawns a recursive `inotifywait` across the
      -- entire repo root (duplicating tsserver's own watcher and stalling on
      -- large repos). Keep native FSEvents watching on macOS.
      if vim.fn.has("linux") == 1 then
        opts.servers["*"] = vim.tbl_deep_extend("force", opts.servers["*"] or {}, {
          capabilities = {
            workspace = {
              didChangeWatchedFiles = {
                dynamicRegistration = false,
              },
            },
          },
        })
      end

      -- upstream lspconfig ships oxfmt with toml/json/yaml in its filetypes,
      -- so mason-lspconfig auto-attached it to every pyproject.toml buffer.
      -- Disable it here; formatting stays with conform/prettier.
      opts.servers.oxfmt = { enabled = false }

      -- Trim vtsls resource usage: avoid spawning a duplicate syntax tsserver
      -- process and automatic typingsInstaller, and cap V8 heap size.
      opts.servers.vtsls = vim.tbl_deep_extend("force", opts.servers.vtsls or {}, {
        settings = {
          typescript = {
            disableAutomaticTypeAcquisition = true,
            tsserver = {
              useSyntaxServer = "never",
              maxTsServerMemory = 2048,
            },
          },
        },
      })

      -- Upstream nvim-lspconfig added `.git` as a fallback root_dir for
      -- Tailwind v4, causing tailwindcss-language-server to spawn in every
      -- git repo. Restrict it to projects that actually use Tailwind/PostCSS.
      opts.servers.tailwindcss = vim.tbl_deep_extend("force", opts.servers.tailwindcss or {}, {
        root_dir = function(bufnr, on_dir)
          local util = require("lspconfig.util")
          local root_files = {
            "tailwind.config.js",
            "tailwind.config.cjs",
            "tailwind.config.mjs",
            "tailwind.config.ts",
            "postcss.config.js",
            "postcss.config.cjs",
            "postcss.config.mjs",
            "postcss.config.ts",
            "theme/static_src/tailwind.config.js",
            "theme/static_src/tailwind.config.cjs",
            "theme/static_src/tailwind.config.mjs",
            "theme/static_src/tailwind.config.ts",
            "theme/static_src/postcss.config.js",
          }
          local fname = vim.api.nvim_buf_get_name(bufnr)
          root_files = util.insert_package_json(root_files, "tailwindcss", fname)
          root_files = util.root_markers_with_field(root_files, { "mix.lock", "Gemfile.lock" }, "tailwind", fname)
          local found = vim.fs.find(root_files, { path = fname, upward = true })[1]
          if found then
            on_dir(vim.fs.dirname(found))
          end
        end,
      })

      -- Prevent marksman (.NET) from crashing on NixOS when libicu isn't in FHS paths.
      opts.servers.marksman = vim.tbl_deep_extend("force", opts.servers.marksman or {}, {
        cmd_env = {
          DOTNET_SYSTEM_GLOBALIZATION_INVARIANT = "1",
        },
      })
    end,
  },
  {
    "nvim-flutter/flutter-tools.nvim",
    ft = "dart",
    dependencies = { "nvim-lua/plenary.nvim", "stevearc/dressing.nvim" },
    config = true,
  },
  {
    "amitds1997/remote-nvim.nvim",
    version = "*",
    cmd = { "RemoteStart", "RemoteStop", "RemoteInfo", "RemoteCleanup", "RemoteLog" },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-telescope/telescope.nvim",
    },
    opts = {},
    keys = {
      { "<leader>rc", "<cmd>RemoteStart<cr>", desc = "Remote Start" },
      { "<leader>ro", "<cmd>RemoteStop<cr>", desc = "Remote Stop" },
      { "<leader>ri", "<cmd>RemoteInfo<cr>", desc = "Remote Info" },
      { "<leader>rx", "<cmd>RemoteCleanup<cr>", desc = "Remote Cleanup" },
      { "<leader>rl", "<cmd>RemoteLog<cr>", desc = "Remote Log" },
    },
  },
  {
    "folke/which-key.nvim",
    optional = true,
    opts = {
      spec = {
        { "<leader>r", group = "remote" },
      },
    },
  },
}
