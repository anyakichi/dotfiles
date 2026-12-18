local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = { import = "plugins" },
  defaults = { lazy = true },
  performance = {
    rtp = {
      disabled_plugins = {
        "matchit",
        "matchparen",
        "rplugin",
        "tohtml",
        "tutor",
      },
    },
  },
})

-- Builtin replacements for undotree and vim-dirdiff (:Undotree, :DiffTool)
vim.cmd.packadd("nvim.undotree")
vim.cmd.packadd("nvim.difftool")
