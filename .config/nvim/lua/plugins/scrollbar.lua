return {
  "petertriho/nvim-scrollbar",
  event = "VeryLazy",
  opts = {
    marks = {
      Search = { highlight = { fg = "#fac863" } },
    },
    providers = {
      cursor = false,
    },
    scrollbar = {
      thumb = {
        highlight = "Visual",
      },
    },
  },
}
