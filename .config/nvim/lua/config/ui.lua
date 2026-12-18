pcall(function()
  require("vim._core.ui2").enable({ enable = true })
end)

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("ConfigUI", {}),
  pattern = { "cmd", "dialog", "pager" },
  callback = function(ev)
    if ev.match == "pager" then
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(ev.buf) then
          vim.keymap.set("n", "<Space>.", "<Cmd>close<CR>", { buffer = ev.buf })
          vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = ev.buf, nowait = true })
        end
      end)
    end
  end,
})
