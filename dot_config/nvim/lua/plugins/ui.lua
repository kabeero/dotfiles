return {
  { "akinsho/bufferline.nvim" },
  { "catppuccin/nvim", lazy = true },
  { "edeneast/nightfox.nvim", lazy = false, priority = 1000 },
  { "folke/tokyonight.nvim", lazy = true },
  { "fynnfluegge/monet.nvim", lazy = true },
  {
    "Isrothy/neominimap.nvim",
    cmd = "Neominimap",
    init = function()
      vim.g.neominimap = { auto_enable = false }
    end,
  },
  { "nvim-neo-tree/neo-tree.nvim", opts = { window = { position = "float" } } },
  { "nvim-tree/nvim-tree.lua", enabled = false },
  { "s1n7ax/nvim-window-picker", lazy = true },
  { "whatyouhide/vim-gotham", lazy = true },
  { "xiyaowong/transparent.nvim", lazy = false },
}
