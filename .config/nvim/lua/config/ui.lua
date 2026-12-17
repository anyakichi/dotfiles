-- Builtin message and cmdline UI (:help ui2)
vim.opt.cmdheight = 0

require("vim._core.ui2").enable({
  msg = {
    targets = {
      default = "msg",
      -- Keep these until the next key press instead of hiding them on a timer.
      confirm = "cmd",
      list_cmd = "cmd",
      shell_cmd = "cmd",
      shell_err = "cmd",
      shell_out = "cmd",
      shell_ret = "cmd",
    },
  },
})

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("ConfigUI", {}),
  pattern = { "cmd", "dialog", "pager" },
  callback = function(ev)
    -- These overlay the text, so the global 'winblend' makes them unreadable.
    vim.opt_local.winblend = 0

    if ev.match == "pager" then
      -- ui2 maps q right after this event. Remap it with nowait, since the global
      -- q* mappings delay it by 'timeoutlen'.
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(ev.buf) then
          vim.keymap.set("n", "q", "<Cmd>close<CR>", { buffer = ev.buf, nowait = true })
        end
      end)
    end
  end,
})
