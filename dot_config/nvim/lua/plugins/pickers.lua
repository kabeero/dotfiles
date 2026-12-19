local heavy_excludes = {
  ".git",
  ".venv",
  ".delta",
  "node_modules",
  "target",
  "dist",
  ".next",
  ".cache",
  "__pycache__",
  "engine",
}

local function build_fd_excludes()
  local parts = {}
  for _, dir in ipairs(heavy_excludes) do
    table.insert(parts, "--exclude " .. dir)
  end
  return table.concat(parts, " ")
end

local function build_rg_globs()
  local parts = {}
  for _, dir in ipairs(heavy_excludes) do
    table.insert(parts, "-g '!" .. dir .. "'")
  end
  return table.concat(parts, " ")
end

local function build_telescope_rg_globs()
  local args = {}
  for _, dir in ipairs(heavy_excludes) do
    table.insert(args, "--glob")
    table.insert(args, "!" .. dir)
  end
  return args
end

return {
  {
    "ibhagwan/fzf-lua",
    keys = { { "<leader>fg", false } },
    opts = function(_, opts)
      local fd_excl = build_fd_excludes()
      local rg_excl = build_rg_globs()

      -- Find Files (keep --hidden --no-ignore for .github/* and gitignored scratch files,
      -- while excluding massive dependency/build trees)
      opts.files = opts.files or {}
      opts.files.fd_opts = "--color=never --type f --hidden --follow --no-ignore " .. fd_excl
      opts.files.rg_opts = "--color=never --files --hidden --follow --no-ignore " .. rg_excl

      -- Live Grep
      opts.grep = opts.grep or {}
      opts.grep.rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 --hidden --no-ignore "
        .. rg_excl
        .. " -e"
    end,
  },
  { "nvim-telescope/telescope-symbols.nvim", lazy = true },
  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    opts = function(_, opts)
      local rg_globs = build_telescope_rg_globs()
      opts.defaults = opts.defaults or {}
      opts.defaults.vimgrep_arguments = vim.list_extend({
        "rg",
        "--color=never",
        "--no-heading",
        "--with-filename",
        "--line-number",
        "--column",
        "--smart-case",
        "--no-ignore",
        "--hidden",
      }, rg_globs)
      opts.pickers = opts.pickers or {}
      opts.pickers.live_grep = opts.pickers.live_grep or {}
      opts.pickers.live_grep.additional_args = function()
        return vim.list_extend({ "--no-ignore", "--hidden" }, rg_globs)
      end
      opts.pickers.find_files = opts.pickers.find_files or {}
      opts.pickers.find_files.hidden = true
      opts.pickers.find_files.no_ignore = true
      opts.pickers.find_files.find_command = vim.list_extend({
        "rg",
        "--files",
        "--hidden",
        "--no-ignore",
      }, rg_globs)
    end,
  },
}
