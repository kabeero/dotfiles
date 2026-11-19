return {
  {
    "f-person/git-blame.nvim",
    opts = {
      enabled = false,
    },
  },
  {
    "NeogitOrg/neogit",
    dependencies = { "nvim-lua/plenary.nvim", "esmuellert/codediff.nvim" },
    opts = { diff_viewer = "codediff" },
    config = true,
  },
  { "tpope/vim-fugitive" },
}
