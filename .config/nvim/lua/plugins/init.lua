-- Get the snacks terminal for use in the current tab page.  A terminal shown
-- in another tab page is hidden there, so that showing it brings it here.
local function tab_terminal()
  local term, created = Snacks.terminal.get(nil, { win = { height = 0.25 } })
  if
    term
    and not created
    and term:win_valid()
    and vim.api.nvim_win_get_tabpage(term.win) ~= vim.api.nvim_get_current_tabpage()
  then
    term:hide()
  end
  return term, created
end

return {
  { "AndrewRadev/linediff.vim", cmd = "Linediff" },
  {
    "FabijanZulj/blame.nvim",
    event = "VeryLazy",
    init = function()
      local BlameStack = require("blame.blame_stack")
      local original_new = BlameStack.new
      BlameStack.new = function(self, config, blame_view, file_path, _)
        return original_new(self, config, blame_view, file_path, file_path:match("(.*/)") or "/")
      end
    end,
    opts = { date_format = "%Y-%m-%d" },
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    ft = "markdown",
    keys = {
      { "<Space>h", "<Cmd>RenderMarkdown toggle<CR>" },
    },
    opts = {
      enabled = false,
      code = {
        border = "thick",
      },
      pipe_table = {
        style = "normal",
      },
    },
  },
  {
    "abecodes/tabout.nvim",
    keys = {
      { "<C-l>", "<Plug>(TaboutMulti)", mode = "i", silent = true },
    },
    opts = {
      tabkey = "",
      backwards_tabkey = "",
      act_as_tab = false,
    },
  },
  {
    "andymass/vim-matchup",
    event = { "BufNewFile", "BufReadPre" },
    init = function()
      vim.g.matchup_matchparen_offscreen = { method = "status_manual" }
    end,
  },
  {
    "anyakichi/vim-qfutil",
    event = "VeryLazy",
    init = function()
      vim.g.qfutil_mode = "c"
    end,
  },
  { "anyakichi/vim-tabutil", event = "VeryLazy" },
  {
    "b0o/incline.nvim",
    event = "VeryLazy",
    opts = {
      window = {
        padding = 0,
      },
      render = function(props)
        local bufname = vim.api.nvim_buf_get_name(props.buf)
        local filename = bufname ~= "" and vim.fn.fnamemodify(bufname, ":~:.") or "[No Name]"
        local ft_icon, ft_color = require("nvim-web-devicons").get_icon_color(filename)

        local function get_diagnostic_label()
          local icons = {
            error = require("config").icons.diagnostics.Error,
            warn = require("config").icons.diagnostics.Warn,
            info = require("config").icons.diagnostics.Info,
            hint = require("config").icons.diagnostics.Hint,
          }
          local label = {}

          for severity, icon in pairs(icons) do
            local n = #vim.diagnostic.get(
              props.buf,
              { severity = vim.diagnostic.severity[string.upper(severity)] }
            )
            if n > 0 then
              table.insert(label, { icon .. n .. " ", group = "DiagnosticSign" .. severity })
            end
          end
          if #label > 0 then
            table.insert(label, { "┊ " })
          end
          return label
        end

        local function get_file_info()
          local info = {}
          if vim.o.fileformat == "dos" then
            table.insert(info, "  ")
          elseif vim.o.fileformat == "mac" then
            table.insert(info, "  ")
          end
          if vim.o.fileencoding ~= "" and vim.o.fileencoding ~= "utf-8" then
            table.insert(info, vim.o.fileencoding .. " ")
          end
          if #info > 0 then
            table.insert(info, { "┊ " })
          end
          return info
        end

        local fg =
          string.format("#%06x", vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg)
        local bg =
          string.format("#%06x", vim.api.nvim_get_hl(0, { name = "Pmenu", link = false }).bg)

        return {
          { "█▏", guifg = fg, guibg = bg, blend = 0 },
          { get_diagnostic_label() },
          { get_file_info() },
          { ft_icon and ft_icon .. " " or "", guifg = ft_color, guibg = "none" },
          { filename, gui = vim.bo[props.buf].modified and "bold,italic" or "bold" },
          { "▕█", guifg = fg, guibg = bg, blend = 0 },
        }
      end,
    },
  },
  { "chentoast/marks.nvim", event = "VeryLazy", opts = {} },
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      bigfile = { enabled = true },
      indent = { enabled = true },
      notifier = { enabled = true, width = { min = 40, max = 0.95 } },
      scope = { enabled = true },
      styles = {
        terminal = {
          wo = {
            -- Use the editor background instead of NormalFloat
            winhighlight = "Normal:Normal,NormalNC:NormalNC,WinBar:TermWinBar,WinBarNC:TermWinBarNC,WinSeparator:SnacksWinSeparator",
            -- A filled bar marks the window as a terminal inside Neovim
            winbar = "  %{exists('b:snacks_terminal') ? b:snacks_terminal.id : ''}: %{get(b:, 'term_title', '')}",
          },
        },
      },
      words = { enabled = true },
      zen = {
        toggles = {
          dim = false,
        },
        win = {
          width = 80,
          backdrop = { transparent = false, blend = 99 },
          wo = {
            winblend = 0,
          },
        },
      },
    },
    keys = {
      {
        [[<C-.>]],
        function()
          local term, created = tab_terminal()
          if term and not created then
            term:show():focus()
          end
        end,
        desc = "Focus Terminal",
        mode = { "n", "t" },
      },
      {
        [[<C-,>]],
        function()
          local term = Snacks.terminal.get(nil, { create = false })
          if not term or vim.api.nvim_get_current_win() ~= term.win then
            return
          end
          -- Restore the size in case the terminal is maximized
          local small = math.floor(vim.o.lines * 0.25)
          if vim.api.nvim_win_get_height(term.win) > small + 1 then
            vim.api.nvim_win_resize(term.win, -1, small, { anchor = "bottom" })
          end
          vim.cmd.wincmd("p")
          if vim.api.nvim_get_current_win() == term.win then
            vim.cmd.wincmd("w")
          end
        end,
        desc = "Unfocus Terminal",
        mode = { "n", "t" },
      },
      {
        [[<C-\><C-f>]],
        function()
          local term, created = tab_terminal()
          if not term then
            return
          end
          local small = math.floor(vim.o.lines * 0.25)
          local maximized = not created
            and term:win_valid()
            and vim.api.nvim_win_get_height(term.win) > small + 1
          if not maximized and not created then
            term:show():focus()
          end
          -- A height beyond the screen is clamped to the maximum available
          vim.api.nvim_win_resize(term.win, -1, maximized and small or vim.o.lines, { anchor = "bottom" })
        end,
        desc = "Maximize Terminal",
        mode = { "n", "t" },
      },
      {
        [[<C-\><C-x>]],
        function()
          local term = Snacks.terminal.get(nil, { create = false })
          if term then
            term:hide()
          end
        end,
        desc = "Close Terminal",
        mode = { "n", "t" },
      },
      {
        "<Space>n",
        function()
          Snacks.notifier.show_history()
        end,
        desc = "Notification History",
      },
      {
        "<Space>'",
        function()
          Snacks.notifier.hide()
        end,
        desc = "Dismiss All Notifications",
      },
      {
        "<Leader>z",
        function()
          Snacks.zen()
        end,
        desc = "Toggle Zen Mode",
      },
    },
    init = function()
      local prev_diag, next_diag = require("nvim-next.move").make_repeatable_pair(function(_)
        Snacks.words.jump(-vim.v.count1)
      end, function(_)
        Snacks.words.jump(vim.v.count1)
      end)
      vim.keymap.set("n", "[w", prev_diag)
      vim.keymap.set("n", "]w", next_diag)
    end,
  },
  { "folke/todo-comments.nvim", event = "VeryLazy", opts = {} },
  { "folke/ts-comments.nvim", event = "VeryLazy", opts = {} },
  { "folke/which-key.nvim", event = "VeryLazy", opts = {} },
  {
    "https://codeberg.org/andyg/leap.nvim",
    keys = function()
      -- Search the whole window, landing on the match (f) or next to it (F).
      -- The jump is registered with nvim-next, so that its ; and , repeat it.
      local function leap(offset)
        local function move(backward)
          return function(opts)
            if opts.repeating then
              local key, opposite_key = ";", ","
              if backward then
                key, opposite_key = opposite_key, key
              end
              require("leap").leap({
                ["repeat"] = true,
                backward = backward,
                opts = require("leap.user").with_traversal_keys(key, opposite_key),
              })
            else
              require("leap").leap({
                windows = { vim.api.nvim_get_current_win() },
                inclusive = true,
                offset = offset,
              })
            end
          end
        end

        return function()
          local _, next = require("nvim-next.move").make_repeatable_pair(move(true), move(false))
          return next()
        end
      end

      return {
        { "f", leap(), mode = { "n", "o", "x" }, desc = "Leap to" },
        { "F", leap({ -1 }), mode = { "n", "o", "x" }, desc = "Leap till" },
      }
    end,
  },
  {
    "hat0uma/csvview.nvim",
    cmd = { "CsvViewEnable", "CsvViewDisable", "CsvViewToggle" },
    ft = "csv",
    opts = {
      keymaps = {
        textobject_field_inner = { "if", mode = { "o", "x" } },
        textobject_field_outer = { "af", mode = { "o", "x" } },
        jump_next_field_end = { "<Tab>", mode = { "n", "v" } },
        jump_prev_field_end = { "<S-Tab>", mode = { "n", "v" } },
        jump_next_row = { "<Enter>", mode = { "n", "v" } },
        jump_prev_row = { "<S-Enter>", mode = { "n", "v" } },
      },
    },
  },
  {
    "haya14busa/vim-edgemotion",
    keys = {
      { "<C-j>", "<Plug>(edgemotion-j)" },
      { "<C-k>", "<Plug>(edgemotion-k)" },
    },
  },
  {
    "iamcco/markdown-preview.nvim",
    build = function()
      vim.fn["mkdp#util#install"]()
    end,
    ft = "markdown",
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
  },
  { "j-hui/fidget.nvim", event = "LspAttach", opts = {} },
  { "jamessan/vim-gnupg", lazy = false },
  {
    "junegunn/vim-easy-align",
    keys = { { "ga", "<Plug>(EasyAlign)", mode = { "n", "x" } } },
  },
  { "lambdalisue/suda.vim", cmd = { "SudaRead", "SudaWrite" } },
  { "mrcjkb/rustaceanvim", version = "*", lazy = false },
  { "nvim-lua/plenary.nvim", lazy = true },
  { "rescript-lang/vim-rescript", ft = "rescript" },
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory" },
    keys = {
      {
        "<Space>,",
        function()
          if require("diffview.lib").get_current_view() then
            vim.cmd.DiffviewClose()
          else
            vim.cmd.DiffviewOpen()
          end
        end,
        desc = "Toggle Diffview",
      },
    },
    init = function()
      -- Diffview only notices changes to the index and buffer writes, so also
      -- refresh when changes may have been made in a terminal or outside nvim.
      vim.api.nvim_create_autocmd({ "FocusGained", "TermLeave", "TermClose" }, {
        group = vim.api.nvim_create_augroup("DiffviewRefresh", {}),
        callback = function()
          if not package.loaded["diffview"] then
            return
          end
          local view = require("diffview.lib").get_current_view()
          if view and view.update_files then
            view:update_files()
          end
        end,
      })
    end,
    opts = function()
      local actions = require("diffview.actions")
      local entry_keys = {
        { "n", "<C-j>", actions.select_next_entry, { desc = "Open the diff for the next file" } },
        { "n", "<C-k>", actions.select_prev_entry, { desc = "Open the diff for the previous file" } },
      }
      return {
        keymaps = {
          view = entry_keys,
          file_panel = entry_keys,
          file_history_panel = entry_keys,
        },
        hooks = {
          -- Start in the diff rather than in the file panel.
          view_opened = function(view)
            local win = view.cur_layout and view.cur_layout:get_main_win()
            if win and vim.api.nvim_win_is_valid(win.id) then
              vim.api.nvim_set_current_win(win.id)
            end
          end,
        },
      }
    end,
  },
  {
    "stevearc/conform.nvim",
    cmd = { "ConformInfo" },
    keys = {
      {
        "<Space>f",
        function()
          require("conform").format({ async = true })
        end,
        mode = "",
        desc = "Format buffer",
      },
    },
    opts = {
      formatters_by_ft = {
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        lua = { "stylua" },
        markdown = { "prettier" },
        python = function(bufnr)
          if require("conform").get_formatter_info("ruff_format", bufnr).available then
            return { "ruff_organize_imports", "ruff_format" }
          else
            return { "isort", "black" }
          end
        end,
        rust = { "rustfmt", lsp_format = "fallback" },
        sh = { "shfmt" },
        terraform = { "tofu_fmt" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
      },
      default_format_opts = {
        lsp_format = "fallback",
      },
      formatters = {
        shfmt = {
          prepend_args = { "-s" },
        },
      },
    },
  },
  {
    "tpope/vim-fugitive",
    event = "VeryLazy",
    init = function()
      local group = vim.api.nvim_create_augroup("MyFugitive", {})
      vim.api.nvim_create_autocmd("BufEnter", {
        group = group,
        callback = function()
          vim.env.GIT_DIR = vim.b.git_dir
        end,
      })
      vim.api.nvim_create_autocmd("BufWinEnter", {
        group = group,
        callback = function()
          local path = vim.fn.expand("%:p")
          if vim.fn.executable("yadm") == 1 and vim.fn.filereadable(path) == 1 then
            vim.fn.jobstart({ "yadm", "ls-files", "--error-unmatch", path }, {
              on_exit = function(_, data, _)
                if data == 0 then
                  vim.fn.FugitiveDetect("~/.local/share/yadm/repo.git")
                  vim.env.GIT_DIR = vim.b.git_dir
                end
              end,
            })
          end
        end,
      })
    end,
  },
  { "tpope/vim-repeat", event = "VeryLazy" },
  {
    "vim-jp/autofmt",
    event = "VeryLazy",
    init = function()
      vim.opt.formatexpr = "autofmt#japanese#formatexpr()"
      vim.g.autofmt_allow_over_tw = 2
    end,
  },
  {
    "windwp/nvim-autopairs",
    event = "VeryLazy",
    opts = { check_ts = true, map_c_h = true },
    config = function(_, opts)
      local Rule = require("nvim-autopairs.rule")
      local npairs = require("nvim-autopairs")
      npairs.setup(opts)
      npairs.add_rules({
        Rule("{,", "}"):replace_endpair(function()
          return "<BS><Right>,<Left><Left>"
        end, true):set_end_pair_length(0),
        Rule("{;", "}"):replace_endpair(function()
          return "<BS><Right>;<Left><Left>"
        end, true):set_end_pair_length(0),
        Rule("[,", "]"):replace_endpair(function()
          return "<BS><Right>,<Left><Left>"
        end, true):set_end_pair_length(0),
        Rule("[;", "]"):replace_endpair(function()
          return "<BS><Right>;<Left><Left>"
        end, true):set_end_pair_length(0),
      })
    end,
  },

  -- textobj-user
  {
    "anyakichi/vim-textobj-ifdef",
    event = "VeryLazy",
    dependencies = "kana/vim-textobj-user",
  },
  {
    "anyakichi/vim-textobj-subword",
    event = "VeryLazy",
    dependencies = "kana/vim-textobj-user",
  },
  {
    "glts/vim-textobj-comment",
    event = "VeryLazy",
    dependencies = "kana/vim-textobj-user",
  },
  {
    "kana/vim-textobj-fold",
    event = "VeryLazy",
    dependencies = "kana/vim-textobj-user",
  },
}
