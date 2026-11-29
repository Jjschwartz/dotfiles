return {
  {
    "esmuellert/codediff.nvim",
    version = "*",
    cmd = "CodeDiff",
    opts = {
      diff = {
        cycle_hunks_across_files = true,
      },
      explorer = {
        initial_focus = "modified",
      },
    },
  },
  {
    "georgeguimaraes/review.nvim",
    version = "*",
    dependencies = {
      "esmuellert/codediff.nvim",
      "MunifTanjim/nui.nvim",
    },
    event = "VeryLazy",
    cmd = "Review",
    keys = {
      { "<leader>rr", "<cmd>Review<cr>", desc = "Review working tree" },
      { "<leader>rb", "<cmd>Review branch<cr>", desc = "Review branch" },
      { "<leader>rc", "<cmd>Review commits<cr>", desc = "Review commits" },
      { "<leader>ra", ":Review note<cr>", mode = { "n", "v" }, desc = "Add review note" },
      { "<leader>re", "<cmd>Review edit<cr>", desc = "Edit review comment" },
      { "<leader>rd", "<cmd>Review delete<cr>", desc = "Delete review comment" },
      { "<leader>rx", "<cmd>Review export<cr>", desc = "Export review comments" },
      { "<leader>rp", "<cmd>Review preview<cr>", desc = "Preview review comments" },
    },
    opts = {},
  },
}
