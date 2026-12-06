-- ==========================================
-- 1. CORE OPTIONS & VARIABLES
-- ==========================================
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = false

local opt = vim.opt
opt.fixeol = false
opt.guicursor = 'n-v-c-sm:block,i-ci-ve:ver25,r-cr-o:hor20,a:blinkwait700-blinkoff400-blinkon250-Cursor/lCursor'
opt.number = true
opt.mouse = 'a'
opt.showmode = false
opt.breakindent = true
opt.undofile = true
opt.ignorecase = true
opt.smartcase = true
opt.signcolumn = 'yes'
opt.updatetime = 250
opt.timeoutlen = 300
opt.splitright = true
opt.splitbelow = true
opt.list = true
opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
opt.inccommand = 'split'
opt.cursorline = true
opt.scrolloff = 10
opt.confirm = true
opt.tabstop = 8
opt.shiftwidth = 8
opt.expandtab = false
opt.softtabstop = -1
opt.conceallevel = 0

vim.o.termguicolors = true
vim.cmd.colorscheme 'habamax'

vim.schedule(function() vim.opt.clipboard = 'unnamedplus' end)

vim.api.nvim_create_autocmd('TextYankPost', {
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function() vim.hl.on_yank() end,
})

-- ==========================================
-- 2. KEYMAPS & DIAGNOSTICS
-- ==========================================
local map = vim.keymap.set

map('n', '<Esc>', '<cmd>nohlsearch<CR>')
map('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic Quickfix list' })
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })
map('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
map('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
map('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
map('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

vim.diagnostic.config {
  update_in_insert = false,
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = vim.diagnostic.severity.ERROR },
  virtual_text = true,
  jump = { float = true },
}

-- ==========================================
-- 3. PLUGIN MANAGER BOOTSTRAP
-- ==========================================
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system { 'git', 'clone', '--filter=blob:none', 'https://github.com/folke/lazy.nvim.git', '--branch=stable', lazypath }
end
vim.opt.rtp:prepend(lazypath)

-- ==========================================
-- 4. PLUGINS
-- ==========================================
require('lazy').setup({
  -- Compilation and Navigation
  {
    'mg979/vim-visual-multi',
  },
  {
    'pohlrabi404/compile.nvim',
    opts = {
      -- Give your terminal a custom name.
      term_win_name = 'CompileTerm',
      ---@type vim.api.keyset.win_config
      term_win_opts = {
        -- The split direction for the terminal window. "below" places it at the bottom.
        split = 'right',
        -- The height of the terminal window as a percentage (0.4 = 40%).
        -- Any number >= 1 will use that amount of lines as height
        height = 1.0,
        width = 0.4, -- the same applied for width
        -- Or you can make it float, adding borders, etc. check :h win_config
      },

      ---@type vim.api.keyset.win_config
      normal_win_opts = {
        -- The split direction for the normal window. "above" places it at the top.
        split = 'left',
        -- similar to term_win_opts
        height = 1.0,
        width = 0.6, -- the same applied for width
      },

      ---@type boolean
      -- Set this to `true` if you want to jump into the terminal when you run compile command
      enter = true,

      highlight_under_cursor = {
        -- Enable or disable highlighting the error under your cursor. It’s a great visual cue!
        enabled = true,
        -- The timeout in milliseconds for the highlight to appear in the terminal.
        timeout_term = 500,
        -- The timeout in milliseconds for the highlight in a normal buffer.
        timeout_normal = 200,
      },

      cmds = {
        -- The default command to run when you compile. Change this if you use a different build tool!
        -- I will make it possible to have dynamic default for each project types soon~
        default = 'make',
      },

      patterns = {
        -- A table of patterns to match compiler output. This is how the plugin finds
        -- files, lines, and columns for errors. The "123" and "12" refer to the
        -- capture groups in the regex.
        -- 1 stands for filename
        -- 2 stands for row number
        -- 3 stands for col number (can be omitted if the language doesn't support)
        -- For example: col:filename:row will be "312" instead
        rust = { '(%S+%.%a+):(%d+):(%d+)', '123' },
        csharp = { '(%S+%.%a+)%((%d+),(%d+)%)', '123' },
        Makefile = { '%[(%S+):(%d+):.+%]', '12' },
        -- I will also add more regex for different error types soon
      },

      colors = {
        -- Customize the highlight colors for different parts of the error message.
        -- These correspond to Neovim highlight groups.
        file = 'WarningMsg',
        row = 'CursorLineNr',
        col = 'CursorLineNr',
      },

      keys = {
        -- Here's where you define all the handy keybindings!
        global = {
          -- Normal mode keybindings, you can group modes by writing them next to each other
          -- eg: ["nvi"] for normal, select and insert mode keybinding
          ['n'] = {
            -- start compile/recompile, will also open the terminal
            ['<localleader>cc'] = "require('compile').compile()",
            ['<localleader>cn'] = "require('compile').next_error()",
            ['<localleader>cp'] = "require('compile').prev_error()",
            ['<localleader>cl'] = "require('compile').last_error()",
            ['<localleader>cf'] = "require('compile').first_error()",
            -- jump to terminal buffer
            ['<localleader>cj'] = "require('compile').term.jump_to()",
          },
        },
        term = {
          -- Keybindings specific to the terminal buffer.
          -- Global keybinding for terminal will work everywhere but will be removed
          -- when you close the terminal buffer
          global = {
            ['n'] = {
              -- clears the terminal
              ['<localleader>cr'] = "require('compile').clear()",
              -- quits the terminal buffer.
              ['<localleader>cq'] = "require('compile').destroy()",
            },
          },
          -- This one will only work INSIDE the terminal buffer
          buffer = {
            ['n'] = {
              ['r'] = "require('compile').clear()",
              ['c'] = "require('compile').compile()",
              -- quit the terminal.
              ['q'] = "require('compile').destroy()",
              ['n'] = "require('compile').next_error()",
              ['p'] = "require('compile').prev_error()",
              ['0'] = "require('compile').first_error()",
              ['$'] = "require('compile').last_error()",
              -- Jump to the nearest error under or before your cursor
              ['<Cr>'] = "require('compile').nearest_error()",
            },
            -- Tricks to clear warning/error list
            ['t'] = {
              -- Press `<CR>` in terminal mode to send a command and clear highlights.
              ['<CR>'] = "require('compile').clear_hl()",
              -- This sends the command to the terminal without clearing the error list!
              ['<C-j>'] = "require('compile.term').send_cmd('')",
            },
          },
        },
      },
    },
  },
  -- Environment Tools (LaTeX, Markdown, C)
  {
    'lervag/vimtex',
    lazy = false,
    init = function()
      vim.g.vimtex_compiler_method = 'latexmk'
      vim.g.vimtex_view_general_viewer = 'zathura'
      vim.g.vimtex_quickfix_mode = 0
      -- vim.g.vimtex_syntax_conceal_disable = 1
      vim.g.vimtex_compiler_latexmk = {
        options = {
          '-shell-escape',
          '-verbose',
          '-file-line-error',
          '-synctex=1',
          '-interaction=nonstopmode',
        },
      }
    end,
  },
  {
    'iamcco/markdown-preview.nvim',
    cmd = { 'MarkdownPreviewToggle', 'MarkdownPreview', 'MarkdownPreviewStop' },
    ft = { 'markdown', 'c' },
    -- Use the plugin's native Vimscript installer instead of a raw shell command.
    -- This forces it to download the pre-compiled binary or run npm correctly.
    build = function() vim.fn['mkdp#util#install']() end,
    init = function()
      vim.g.mkdp_filetypes = { 'markdown', 'c' }
      vim.g.mkdp_theme = 'dark'

      -- The WSLg Bypass: Force Neovim to launch Firefox natively
      vim.cmd [[
      function! OpenBrowserWSL(url)
        call jobstart(['firefox', a:url], {'detach': v:true})
      endfunction
    ]]
      vim.g.mkdp_browserfunc = 'OpenBrowserWSL'
    end,
    keys = {
      { '<leader>mp', '<cmd>MarkdownPreviewToggle<cr>', desc = 'Toggle Markdown Preview' },
    },
  },
  {
    'MeanderingProgrammer/render-markdown.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
    opts = {
      file_types = { 'markdown', 'c' },
      win_options = { conceallevel = { default = 0, rendered = 0 } },
      mark = { enabled = false },
      signs = { enabled = false },
    },
  },

  -- UI & Syntax
  -- {
  --   'folke/tokyonight.nvim',
  --   priority = 1000,
  --   config = function()
  --     require('tokyonight').setup { styles = { comments = { italic = false } } }
  --     vim.cmd.colorscheme 'tokyonight-night'
  --   end,
  -- },

  {
    'nvim-treesitter/nvim-treesitter',
    config = function()
      local filetypes = { 'bash', 'c', 'diff', 'html', 'lua', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc', 'latex' }
      require('nvim-treesitter').install(filetypes)
      vim.api.nvim_create_autocmd('FileType', {
        pattern = filetypes,
        callback = function() vim.treesitter.start() end,
      })
    end,
  },
  { 'folke/todo-comments.nvim', event = 'VimEnter', dependencies = { 'nvim-lua/plenary.nvim' }, opts = { signs = false } },
  { 'NMAC427/guess-indent.nvim', opts = {} },
  {
    'lewis6991/gitsigns.nvim',
    opts = { signs = { add = { text = '+' }, change = { text = '~' }, delete = { text = '_' }, topdelete = { text = '‾' }, changedelete = { text = '~' } } },
  },
  {
    'nvim-mini/mini.nvim',
    config = function()
      require('mini.ai').setup { n_lines = 500 }
      require('mini.surround').setup()
      local statusline = require 'mini.statusline'
      statusline.setup { use_icons = vim.g.have_nerd_font }
      statusline.section_location = function() return '%2l:%-2v' end
    end,
  },
  {
    'folke/which-key.nvim',
    event = 'VimEnter',
    opts = {
      delay = 0,
      icons = { mappings = vim.g.have_nerd_font },
      spec = { { '<leader>s', group = '[S]earch' }, { '<leader>t', group = '[T]oggle' }, { '<leader>h', group = 'Git [H]unk' } },
    },
  },

  -- LSP & Formatting
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      { 'mason-org/mason.nvim', opts = {} },
      'WhoIsSethDaniel/mason-tool-installer.nvim',
      { 'j-hui/fidget.nvim', opts = {} },
      'saghen/blink.cmp',
    },
    config = function()
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end
          map('grn', vim.lsp.buf.rename, 'Rename')
          map('gra', vim.lsp.buf.code_action, 'Code Action', { 'n', 'x' })
          map('grD', vim.lsp.buf.declaration, 'Goto Declaration')

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method('textDocument/inlayHint', event.buf) then
            map('<leader>th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end, 'Toggle Inlay Hints')
          end
        end,
      })

      local capabilities = require('blink.cmp').get_lsp_capabilities()
      local servers = { clangd = {}, texlab = {}, pyright = {} }

      local ensure_installed = vim.tbl_keys(servers)
      vim.list_extend(ensure_installed, { 'lua-language-server', 'stylua' })
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      for name, server in pairs(servers) do
        server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
        vim.lsp.config(name, server)
        vim.lsp.enable(name)
      end

      vim.lsp.config('lua_ls', {
        settings = {
          Lua = {
            -- Add this diagnostics block to silence the warning
            diagnostics = {
              globals = { 'vim' },
            },
            workspace = {
              checkThirdParty = false,
            },
          },
        },
      })
      vim.lsp.enable 'lua_ls'
    end,
  },
  {
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    keys = {
      { '<leader>f', function() require('conform').format { async = true, lsp_format = 'fallback' } end, desc = 'Format buffer' },
    },
    opts = {
      notify_on_error = false,
      format_on_save = function(bufnr)
        local disable_filetypes = { c = false, cpp = true }
        if disable_filetypes[vim.bo[bufnr].filetype] then return nil end
        return { timeout_ms = 500, lsp_format = 'fallback' }
      end,
      formatters_by_ft = {
        lua = { 'stylua' },
        python = { 'black' },
        c = { 'clang-format' },
        tex = { 'latexindent' },
        latex = { 'latexindent' },
      },
    },
  },

  -- Telescope & Completion
  {
    'nvim-telescope/telescope.nvim',
    event = 'VimEnter',
    dependencies = {
      'nvim-lua/plenary.nvim',
      { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make', cond = function() return vim.fn.executable 'make' == 1 end },
      { 'nvim-telescope/telescope-ui-select.nvim' },
      { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },
    },
    config = function()
      require('telescope').setup { extensions = { ['ui-select'] = { require('telescope.themes').get_dropdown() } } }
      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')

      local builtin = require 'telescope.builtin'
      vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = 'Search Help' })
      vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = 'Search Keymaps' })
      vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = 'Search Files' })
      vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = 'Search Select Telescope' })
      vim.keymap.set({ 'n', 'v' }, '<leader>sw', builtin.grep_string, { desc = 'Search current Word' })
      vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = 'Search by Grep' })
      vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = 'Search Diagnostics' })
      vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = 'Search Resume' })
      vim.keymap.set('n', '<leader>sn', function() builtin.find_files { cwd = vim.fn.stdpath 'config' } end, { desc = 'Search Neovim files' })
      vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })

      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('telescope-lsp-attach', { clear = true }),
        callback = function(event)
          local buf = event.buf
          vim.keymap.set('n', 'grr', builtin.lsp_references, { buffer = buf, desc = 'Goto References' })
          vim.keymap.set('n', 'gri', builtin.lsp_implementations, { buffer = buf, desc = 'Goto Implementation' })
          vim.keymap.set('n', 'grd', builtin.lsp_definitions, { buffer = buf, desc = 'Goto Definition' })
          vim.keymap.set('n', 'gO', builtin.lsp_document_symbols, { buffer = buf, desc = 'Open Document Symbols' })
          vim.keymap.set('n', 'grt', builtin.lsp_type_definitions, { buffer = buf, desc = 'Goto Type Definition' })
        end,
      })
    end,
  },
  {
    'saghen/blink.cmp',
    event = 'VimEnter',
    version = '1.*',
    dependencies = {
      {
        'L3MON4D3/LuaSnip',
        version = '2.*',
        build = (function()
          if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then return end
          return 'make install_jsregexp'
        end)(),
        opts = {},
      },
    },
    opts = {
      keymap = { preset = 'default' },
      appearance = { nerd_font_variant = 'mono' },
      completion = { documentation = { auto_show = false } },
      sources = { default = { 'lsp', 'path', 'snippets' } },
      snippets = { preset = 'luasnip' },
      fuzzy = { implementation = 'lua' },
      signature = { enabled = true },
    },
  },
}, {
  ui = {
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘',
      config = '🛠',
      event = '📅',
      ft = '📂',
      init = '⚙',
      keys = '🗝',
      plugin = '🔌',
      runtime = '💻',
      require = '🌙',
      source = '📄',
      start = '🚀',
      task = '📌',
      lazy = '💤 ',
    },
  },
})
