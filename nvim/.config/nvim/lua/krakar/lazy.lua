local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({

  {
    "nvim-telescope/telescope.nvim",
    branch = "master",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local builtin = require("telescope.builtin")
      vim.keymap.set("n", "<leader>pf", builtin.find_files, {})
      vim.keymap.set("n", "<C-p>", builtin.git_files, {})
      vim.keymap.set("n", "<leader>ps", function()
        builtin.grep_string({ search = vim.fn.input("Grep > ") })
      end)
    end,
  },

  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("catppuccin")
      vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
      vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({})
      ts.install({ "javascript", "python", "cpp", "rust", "c", "lua", "vim", "vimdoc", "query", "php", "terraform", "hcl" })

      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          local ft = vim.bo[args.buf].filetype
          if ft == "latex" or ft == "tex" or ft == "text" then return end
          if pcall(vim.treesitter.start, args.buf) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },

  {
    "theprimeagen/harpoon",
    config = function()
      local mark = require("harpoon.mark")
      local ui = require("harpoon.ui")
      vim.keymap.set("n", "<leader>a", mark.add_file)
      vim.keymap.set("n", "<C-e>", ui.toggle_quick_menu)
      vim.keymap.set("n", "<leader>hp", function() ui.nav_prev() end)
      vim.keymap.set("n", "<leader>hn", function() ui.nav_next() end)
      vim.keymap.set("n", "<leader>hq", function() ui.nav_file(1) end)
      vim.keymap.set("n", "<leader>hw", function() ui.nav_file(2) end)
      vim.keymap.set("n", "<leader>he", function() ui.nav_file(3) end)
      vim.keymap.set("n", "<leader>hr", function() ui.nav_file(4) end)
    end,
  },

  {
    "mbbill/undotree",
    config = function()
      vim.keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle)
    end,
  },

  {
    "tpope/vim-fugitive",
    config = function()
      vim.keymap.set("n", "<leader>gs", vim.cmd.Git)
    end,
  },

  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/nvim-cmp",
      "hrsh7th/cmp-nvim-lsp",
      "L3MON4D3/LuaSnip",
    },
    config = function()
      require("mason").setup()
      require("mason-lspconfig").setup({
        ensure_installed = { "ts_ls", "rust_analyzer", "pyright", "texlab", "clangd", "gopls" },
      })

      local capabilities = require("cmp_nvim_lsp").default_capabilities()
      vim.lsp.config("*", { capabilities = capabilities })

      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
            workspace = { library = vim.api.nvim_get_runtime_file("", true) },
          },
        },
      })

      vim.lsp.config("rust_analyzer", {
        filetypes = { "rust" },
        root_markers = { "Cargo.toml" },
        settings = {
          ["rust-analyzer"] = {
            checkOnSave = { command = "clippy" },
          },
        },
      })

      vim.lsp.config("clangd", {
        cmd = {
          "clangd",
          "--background-index",
          "--compile-commands-dir=~/Files/opensource/libreoffice/",
          "--log=verbose",
          "--all-scopes-completion",
        },
        root_markers = { "compile_commands.json", ".git" },
      })

      vim.lsp.config("gopls", {
        root_markers = { "go.work", "go.mod", ".git" },
        settings = {
          gopls = {
            directoryFilters = { "-vendor", "-**/node_modules" },
            buildFlags = { "-tags=" },
          },
        },
      })

      vim.lsp.enable({ "ts_ls", "rust_analyzer", "pyright", "texlab", "clangd", "lua_ls", "gopls" })

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local opts = { buffer = args.buf, remap = false }
          vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
          vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
          vim.keymap.set("n", "<leader>vws", vim.lsp.buf.workspace_symbol, opts)
          vim.keymap.set("n", "<leader>vd", vim.diagnostic.open_float, opts)
          vim.keymap.set("n", "[d", vim.diagnostic.goto_next, opts)
          vim.keymap.set("n", "]d", vim.diagnostic.goto_prev, opts)
          vim.keymap.set("n", "<leader>vca", vim.lsp.buf.code_action, opts)
          vim.keymap.set("n", "<leader>vrr", vim.lsp.buf.references, opts)
          vim.keymap.set("n", "<leader>vrn", vim.lsp.buf.rename, opts)
          vim.keymap.set("i", "<C-h>", vim.lsp.buf.signature_help, opts)
        end,
      })

      vim.diagnostic.config({
        virtual_text = true,
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = "E",
            [vim.diagnostic.severity.WARN]  = "W",
            [vim.diagnostic.severity.HINT]  = "H",
            [vim.diagnostic.severity.INFO]  = "I",
          },
        },
      })

      local cmp = require("cmp")
      local cmp_select = { behavior = cmp.SelectBehavior.Select }
      cmp.setup({
        snippet = {
          expand = function(args) require("luasnip").lsp_expand(args.body) end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-p>"]     = cmp.mapping.select_prev_item(cmp_select),
          ["<C-n>"]     = cmp.mapping.select_next_item(cmp_select),
          ["<C-y>"]     = cmp.mapping.confirm({ select = true }),
          ["<C-Space>"] = cmp.mapping.complete(),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
        }),
      })
    end,
  },

  "lervag/vimtex",

  {
    "folke/trouble.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      vim.keymap.set("n", "<leader>tx", function() require("trouble").toggle() end)
      vim.keymap.set("n", "<leader>tw", function() require("trouble").toggle("workspace_diagnostics") end)
      vim.keymap.set("n", "<leader>td", function() require("trouble").toggle("document_diagnostics") end)
      vim.keymap.set("n", "<leader>tq", function() require("trouble").toggle("quickfix") end)
      vim.keymap.set("n", "<leader>tl", function() require("trouble").toggle("loclist") end)
      vim.keymap.set("n", "gR", function() require("trouble").toggle("lsp_references") end)
    end,
  },

  "github/copilot.vim",

  {
    "christoomey/vim-tmux-navigator",
    config = function()
      vim.keymap.set("n", "<C-h>", "<cmd>TmuxNavigateLeft<CR>")
      vim.keymap.set("n", "<C-j>", "<cmd>TmuxNavigateDown<CR>")
      vim.keymap.set("n", "<C-k>", "<cmd>TmuxNavigateUp<CR>")
      vim.keymap.set("n", "<C-l>", "<cmd>TmuxNavigateRight<CR>")
    end,
  },

  {
    "feline-nvim/feline.nvim",
    config = function()
      local present, feline = pcall(require, "feline")
      if not present then return end

      local theme = {
        aqua    = "#7AB0DF",
        bg      = "#1C212A",
        blue    = "#5FB0FC",
        cyan    = "#70C0BA",
        darkred = "#FB7373",
        fg      = "#C7C7CA",
        gray    = "#222730",
        green   = "#79DCAA",
        lime    = "#54CED6",
        orange  = "#FFD064",
        pink    = "#D997C8",
        purple  = "#C397D8",
        red     = "#F87070",
        yellow  = "#FFE59E",
      }

      local mode_theme = {
        ["NORMAL"]    = theme.green,
        ["OP"]        = theme.cyan,
        ["INSERT"]    = theme.aqua,
        ["VISUAL"]    = theme.yellow,
        ["LINES"]     = theme.darkred,
        ["BLOCK"]     = theme.orange,
        ["REPLACE"]   = theme.purple,
        ["V-REPLACE"] = theme.pink,
        ["ENTER"]     = theme.pink,
        ["MORE"]      = theme.pink,
        ["SELECT"]    = theme.darkred,
        ["SHELL"]     = theme.cyan,
        ["TERM"]      = theme.lime,
        ["NONE"]      = theme.gray,
        ["COMMAND"]   = theme.blue,
      }

      local modes = setmetatable({
        ["n"]  = "N",  ["no"] = "N",  ["v"]  = "V",
        ["V"]  = "VL", [""]  = "VB", ["s"]  = "S",
        ["S"]  = "SL", [""] = "SB", ["i"]  = "I",
        ["ic"] = "I",  ["R"]  = "R",  ["Rv"] = "VR",
        ["c"]  = "C",  ["cv"] = "EX", ["ce"] = "X",
        ["r"]  = "P",  ["rm"] = "M",  ["r?"] = "C",
        ["!"]  = "SH", ["t"]  = "T",
      }, { __index = function() return "-" end })

      local component = {}

      component.vim_mode = {
        provider = function() return modes[vim.api.nvim_get_mode().mode] end,
        hl = function()
          return {
            fg = "bg",
            bg = require("feline.providers.vi_mode").get_mode_color(),
            style = "bold",
            name = "NeovimModeHLColor",
          }
        end,
        left_sep = "block",
        right_sep = "block",
      }

      component.git_branch = {
        provider = "git_branch",
        hl = { fg = "fg", bg = "bg", style = "bold" },
        left_sep = "block",
        right_sep = "",
      }

      component.git_add = {
        provider = "git_diff_added",
        hl = { fg = "green", bg = "bg" },
        left_sep = "",
        right_sep = "",
      }

      component.git_delete = {
        provider = "git_diff_removed",
        hl = { fg = "red", bg = "bg" },
        left_sep = "",
        right_sep = "",
      }

      component.git_change = {
        provider = "git_diff_changed",
        hl = { fg = "purple", bg = "bg" },
        left_sep = "",
        right_sep = "",
      }

      component.separator = {
        provider = "",
        hl = { fg = "bg", bg = "bg" },
      }

      component.diagnostic_errors   = { provider = "diagnostic_errors",   hl = { fg = "red" } }
      component.diagnostic_warnings = { provider = "diagnostic_warnings",  hl = { fg = "yellow" } }
      component.diagnostic_hints    = { provider = "diagnostic_hints",     hl = { fg = "aqua" } }
      component.diagnostic_info     = { provider = "diagnostic_info" }

      component.lsp = {
        provider = function()
          if not rawget(vim, "lsp") then return "" end
          local progress = vim.lsp.status()[1]
          if vim.o.columns < 120 then return "" end
          local clients = vim.lsp.get_active_clients({ bufnr = 0 })
          if #clients ~= 0 then
            if progress then
              local spinners = { "◜ ", "◠ ", "◝ ", "◞ ", "◡ ", "◟ " }
              local ms = vim.loop.hrtime() / 1000000
              local frame = math.floor(ms / 120) % #spinners
              return string.format("%%<%s", spinners[frame + 1])
            else
              return "לּ LSP"
            end
          end
          return ""
        end,
        hl = function()
          local progress = vim.lsp.status()[1]
          return { fg = progress and "yellow" or "green", bg = "gray", style = "bold" }
        end,
        left_sep = "",
        right_sep = "block",
      }

      component.file_type = {
        provider = { name = "file_type", opts = { filetype_icon = true } },
        hl = { fg = "fg", bg = "gray" },
        left_sep = "block",
        right_sep = "block",
      }

      component.scroll_bar = {
        provider = function()
          local chars = setmetatable({
            " "," "," "," "," "," "," "," "," "," "," "," "," "," ",
            " "," "," "," "," "," "," "," "," "," "," "," "," "," ",
          }, { __index = function() return " " end })
          local line_ratio = vim.api.nvim_win_get_cursor(0)[1] / vim.api.nvim_buf_line_count(0)
          local position = math.floor(line_ratio * 100)
          local icon = chars[math.floor(line_ratio * #chars)] .. position
          if position <= 5 then icon = " TOP"
          elseif position >= 95 then icon = " BOT"
          end
          return icon
        end,
        hl = function()
          local position = math.floor(vim.api.nvim_win_get_cursor(0)[1] / vim.api.nvim_buf_line_count(0) * 100)
          if position <= 5 then return { fg = "aqua", style = "bold", bg = "bg" }
          elseif position >= 95 then return { fg = "red", style = "bold", bg = "bg" }
          else return { fg = "purple", bg = "bg" }
          end
        end,
        left_sep = "block",
        right_sep = "block",
      }

      vim.api.nvim_set_hl(0, "StatusLine", { bg = "#101317", fg = "#7AB0DF" })
      feline.setup({
        components = {
          active = {
            {},
            {},
            {
              component.vim_mode,
              component.file_type,
              component.lsp,
              component.git_branch,
              component.git_add,
              component.git_delete,
              component.git_change,
              component.separator,
              component.diagnostic_errors,
              component.diagnostic_warnings,
              component.diagnostic_info,
              component.diagnostic_hints,
              component.scroll_bar,
            },
          },
        },
        theme = theme,
        vi_mode_colors = mode_theme,
      })
      require("feline").winbar.setup()
    end,
  },

  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require("gitsigns").setup()
    end,
  },

  {
    "sindrets/diffview.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("diffview").setup({
        enhanced_diff_hl = true,
        view = {
          merge_tool = { layout = "diff3_mixed" },
        },
      })

      -- Diff against the remote default branch (merge-base), i.e. "what this branch changes"
      local function default_branch()
        local ref = vim.fn.systemlist("git symbolic-ref --short refs/remotes/origin/HEAD")[1]
        if vim.v.shell_error ~= 0 or not ref or ref == "" then return "origin/main" end
        return ref
      end

      vim.keymap.set("n", "<leader>gd", "<cmd>DiffviewOpen<CR>", { desc = "Diffview: working tree" })
      vim.keymap.set("n", "<leader>gD", function()
        vim.cmd("DiffviewOpen " .. default_branch() .. "...HEAD")
      end, { desc = "Diffview: branch vs default" })
      vim.keymap.set("n", "<leader>gh", "<cmd>DiffviewFileHistory %<CR>", { desc = "Diffview: file history" })
      vim.keymap.set("v", "<leader>gh", ":DiffviewFileHistory<CR>", { desc = "Diffview: selection history" })
      vim.keymap.set("n", "<leader>gH", "<cmd>DiffviewFileHistory<CR>", { desc = "Diffview: repo history" })
      vim.keymap.set("n", "<leader>gt", "<cmd>DiffviewToggleFiles<CR>", { desc = "Diffview: toggle file panel" })
      vim.keymap.set("n", "<leader>gq", "<cmd>DiffviewClose<CR>", { desc = "Diffview: close" })
    end,
  },

  {
    "pwntester/octo.nvim",
    cmd = "Octo",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      require("octo").setup({
        picker = "telescope",
        enable_builtin = true,
      })

      local function octo(cmd, desc)
        return { "<cmd>Octo " .. cmd .. "<CR>", { desc = "Octo: " .. desc } }
      end

      local maps = {
        ["<leader>oo"]  = octo("pr", "PR for current branch"),
        ["<leader>opl"] = octo("pr list", "list PRs"),
        ["<leader>opr"] = octo("pr search is:open review-requested:@me", "PRs requesting my review"),
        ["<leader>opm"] = octo("pr search is:open author:@me", "my open PRs"),
        ["<leader>opc"] = octo("pr checkout", "checkout PR"),
        ["<leader>opd"] = octo("pr diff", "PR diff"),
        ["<leader>opk"] = octo("pr checks", "PR checks"),
        ["<leader>opn"] = octo("pr create", "create PR"),
        ["<leader>ors"] = octo("review start", "start review"),
        ["<leader>orr"] = octo("review resume", "resume review"),
        ["<leader>orS"] = octo("review submit", "submit review"),
        ["<leader>orc"] = octo("review comments", "pending review comments"),
        ["<leader>orx"] = octo("review discard", "discard review"),
      }
      for lhs, m in pairs(maps) do
        vim.keymap.set("n", lhs, m[1], m[2])
      end
    end,
  },

  {
    "iamcco/markdown-preview.nvim",
    build = function() vim.fn["mkdp#util#install"]() end,
    config = function()
      vim.keymap.set("n", "<leader>mv", vim.cmd.MarkdownPreviewToggle)
    end,
  },

})
