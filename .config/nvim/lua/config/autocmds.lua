local augroup = vim.api.nvim_create_augroup("Config", {})

vim.api.nvim_create_autocmd("WinLeave", {
  group = augroup,
  callback = function(_)
    vim.opt_local.cursorline = false
  end,
})

vim.api.nvim_create_autocmd({ "WinEnter", "BufRead" }, {
  group = augroup,
  callback = function(_)
    vim.opt_local.cursorline = true
  end,
})

vim.api.nvim_create_autocmd("VimResized", {
  group = augroup,
  callback = function(_)
    vim.cmd("wincmd =")
  end,
})

vim.api.nvim_create_autocmd("QuickFixCmdPost", {
  group = augroup,
  pattern = "[^l]*",
  callback = function(_)
    vim.cmd("cwindow")
    vim.g.qfutil_mode = "c"
  end,
})

vim.api.nvim_create_autocmd("QuickFixCmdPost", {
  group = augroup,
  pattern = "l*",
  callback = function(_)
    vim.cmd("lwindow")
    vim.g.qfutil_mode = "l"
  end,
})

vim.api.nvim_create_autocmd("CmdlineChanged", {
  group = augroup,
  pattern = { ":", "/", "\\?" },
  callback = function()
    vim.fn.wildtrigger()
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  callback = function()
    if not vim.treesitter.get_parser(0, nil, { error = false }) then
      return
    end
    vim.treesitter.start()
    vim.wo[0][0].foldmethod = "expr"
    vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "c", "cpp" },
  callback = function()
    if vim.fn.executable("clang-format") == 1 then
      local indent_width =
        tonumber(vim.fn.system("clang-format -dump-config | awk '/^IndentWidth:/ {print $NF}'"))
      vim.opt_local.shiftwidth = indent_width
      if indent_width == 8 then
        vim.opt_local.expandtab = false
      end
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "go", "help" },
  callback = function()
    vim.opt_local.expandtab = false
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = {
    "css",
    "docbk",
    "eruby",
    "html",
    "javascript",
    "javascriptreact",
    "json",
    "lua",
    "markdown",
    "ocaml",
    "reason",
    "rescript",
    "rst",
    "ruby",
    "scheme",
    "scss",
    "tex",
    "typescript",
    "typescriptreact",
    "xhtml",
    "xml",
    "yaml",
  },
  callback = function()
    vim.opt_local.shiftwidth = 2
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = {
    "asciidoc",
    "gitcommit",
    "mail",
    "markdown",
    "rst",
    "tex",
    "text",
  },
  callback = function()
    vim.opt_local.textwidth = 72
    vim.b.spell = -1
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = {
    "asciidoc",
    "gitcommit",
    "mail",
    "markdown",
    "rst",
    "text",
  },
  callback = function()
    vim.opt_local.comments:prepend({
      "b:- [ ]",
      "b:- [x]",
      "b:-",
      "b:* [ ]",
      "b:* [x]",
      "b:*",
      "b:1.",
      "nb:>",
    })
    vim.opt_local.formatoptions:append("ro")
    vim.opt_local.formatoptions:remove("c")
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = "go",
  callback = function()
    vim.opt_local.tabstop = 4
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = "markdown",
  callback = function()
    vim.opt_local.formatoptions:remove("t")
    vim.keymap.set("i", "<C-g>D", function()
      return os.date("## %Y-%m-%d\n\n")
    end, { expr = true })
    vim.keymap.set("i", "<C-g><C-d>", function()
      return os.date("## [[%Y-%m-%d]]\n\n")
    end, { expr = true })
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = "python",
  callback = function()
    vim.opt_local.softtabstop = 0
    vim.opt_local.formatoptions:remove("t")
  end,
})

vim.api.nvim_create_autocmd("InsertEnter", {
  group = augroup,
  callback = function()
    vim.cmd("let &l:spell = !!get(b:, 'spell', 0)")
  end,
})

vim.api.nvim_create_autocmd("InsertLeave", {
  group = augroup,
  callback = function()
    vim.cmd("let &l:spell = !(get(b:, 'spell', 0) - 1)")
  end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup,
  pattern = "*.pdf",
  callback = function()
    vim.cmd("silent %!pdftotext -nopgbrk -layout '%' -")
  end,
})

-- Forward OSC 52 from programs in :terminal to the outer terminal.
vim.api.nvim_create_autocmd("TermRequest", {
  group = augroup,
  callback = function(ev)
    local b64 = ev.data.sequence:match("^\027%]52;[^;]*;(.+)$")
    if not b64 or b64 == "?" then
      return
    end
    local ok, text = pcall(vim.base64.decode, b64)
    if ok then
      vim.fn.setreg("+", text)
    end
  end,
})
