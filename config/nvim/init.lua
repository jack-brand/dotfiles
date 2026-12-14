-- Author: Jack Brand <74jdvb@gmail.com> <https://github.com/jack-brand>
-- Credit: bread <https://github.com/BreadOnPenguins/nvim>

-- Local var access is more efficient than global var access
---@diagnostic disable-next-line: undefined-global
local vim = vim

-- Experimental Lua module loader to decrease startup time
vim.loader.enable()

-- vim.g.start_time = vim.fn.reltime()


-- PLUGINS

vim.pack.add({
    { src = 'https://github.com/neovim/nvim-lspconfig' },
    { src = 'https://github.com/nvim-treesitter/nvim-treesitter' },
    { src = 'https://github.com/numToStr/Comment.nvim' },
    { src = 'https://github.com/blazkowolf/gruber-darker.nvim' },
    { src = 'https://github.com/uZer/pywal16.nvim' },
    { src = 'https://github.com/nvim-lualine/lualine.nvim' },
    { src = 'https://github.com/nvim-tree/nvim-web-devicons' },
    { src = 'https://github.com/folke/which-key.nvim' },
    { src = 'https://github.com/norcalli/nvim-colorizer.lua' },
    { src = 'https://github.com/ibhagwan/fzf-lua' },
    { src = 'https://github.com/emmanueltouzery/decisive.nvim' },
    { src = 'https://github.com/nvim-mini/mini.align' },
    { src = 'https://github.com/nvim-mini/mini.tabline' },
    { src = 'https://github.com/stevearc/conform.nvim' },
})


-- THEME

-- Current theme is saved for persistence on restart.
-- Lualine theme is stored separately due to possible naming difference.

local lualine_config

local theme_file = vim.fn.stdpath('config') .. '/current_theme'

_G.load_theme = function()
    local file = io.open(theme_file, 'r')
    if file then
        local colorscheme = file:read('*l')
        local lualine_theme = file:read('*l')
        file:close()
        vim.cmd.colorscheme(colorscheme)
        local ll_config = vim.deepcopy(lualine_config)
        ll_config.options.theme = lualine_theme
        require('lualine').setup(ll_config)
    end
end

local themes = {
    { 'gruber-darker', 'auto' },
    { 'pywal16', 'pywal16-nvim' },
}

local current_theme = 1

_G.switch_theme = function()
    current_theme = current_theme % #themes + 1
    local colorscheme, lualine_theme = table.unpack(themes[current_theme])
    vim.cmd('colorscheme ' .. colorscheme)
    local ll_config = vim.deepcopy(lualine_config)
    ll_config.options.theme = lualine_theme
    require('lualine').setup(ll_config)
    local file = io.open(theme_file, 'w')
    if file then
        file:write(colorscheme .. '\n' .. lualine_theme)
        file:close()
    end
end


-- MAPPINGS / KEYBINDS
-- 'n' => Normal
-- 'i' => Insert
-- 'v' => Visual | Select
-- 'x' => Visual
-- 's' => Select
-- 'o' => Operator-pending
-- 't' => Terminal
-- 'c' => Command-line
-- ''  => Normal | Visual | Select | Operator-pending | Terminal
-- '!' => Insert | Command-line

local function map(mode, key, val, desc)
    vim.keymap.set(mode, key, val, {
        desc = desc,
        noremap = true,
        silent = true
    })
end

local function trim_whitespace()
    local view = vim.fn.winsaveview()
    vim.cmd([[keeppatterns %s/\s\+$//e]])
    vim.fn.winrestview(view)
end

vim.api.nvim_create_user_command("TrimWhitespace", trim_whitespace, {})

-- Leader
map('', '<Space>', '<Nop>')
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Buffers
map('n', '<leader>q', '<Cmd>bd<CR>', 'Close buffer')
map('n', '<leader>Q', '<Cmd>bd!<CR>', 'Force close buffer')
map('n', '<S-l>', '<Cmd>bn<CR>', 'Next buffer')
map('n', '<S-h>', '<Cmd>bp<CR>', 'Previous buffer')

-- Windows
map('n', '<leader>x', '<Cmd>close<CR>', 'Close window')
map('n', '<leader>X', '<Cmd>close!<CR>', 'Force close window')

map('n', '<C-h>', '<C-w>h')
map('n', '<C-j>', '<C-w>j')
map('n', '<C-k>', '<C-w>k')
map('n', '<C-l>', '<C-w>l')

map({ 'i', 't' }, '<C-h>', '<C-\\><C-n><C-w>h')
map({ 'i', 't' }, '<C-j>', '<C-\\><C-n><C-w>j')
map({ 'i', 't' }, '<C-k>', '<C-\\><C-n><C-w>k')
map({ 'i', 't' }, '<C-l>', '<C-\\><C-n><C-w>l')

map('', '<C-=>', '<C-w>+')
map('', '<C-->', '<C-w>-')
map('', '<C-.>', '<C-w>>')
map('', '<C-,>', '<C-w><')

-- Tabs
map('n', '<leader>t', '<Cmd>tabnew<CR>', 'New tab')
map('n', '<leader>T', '<Cmd>tabclose<CR>', 'Close tab')

-- Fzf
map('n', '<leader>f', '<Cmd>lua require("fzf-lua").files()<CR>', 'Fuzzy find')
map('n', '<leader>Fh', '<Cmd>lua require("fzf-lua").files({ cwd = "~/" })<CR>', 'Fuzzy find home')
map('n', '<leader>Fc', '<Cmd>lua require("fzf-lua").files({ cwd = "~/.config" })<CR>', 'Fuzzy find config')
map('n', '<leader>Fp', '<Cmd>lua require("fzf-lua").files({ cwd = ".." })<CR>', 'Fuzzy find parent')
map('n', '<leader>Fr', '<Cmd>lua require("fzf-lua").resume()<CR>', 'Fuzzy find last search')
map('n', '<leader>g', '<Cmd>lua require("fzf-lua").grep()<CR>', 'Grep')
map('n', '<leader>G', '<Cmd>lua require("fzf-lua").grep_cword()<CR>', 'Grep under cursor')

-- Csv
map('n', '<leader>ca', function()
    local sep = vim.fn.input('separator=')
    if sep ~= '' then
        require("decisive").align_csv({ csv_separator = sep})
    end
end, 'Align csv')
map('n', '<leader>cA', '<Cmd>lua require("decisive").align_csv_clear({})<CR>', 'Unalign csv')
map('', '[c', '<Cmd>lua require("decisive").align_csv_prev_col()<CR>', 'Csv previous column')
map('', ']c', '<Cmd>lua require("decisive").align_csv_next_col()<CR>', 'Csv next column')

-- Other plugins
-- map('n', '<leader>t', '<Cmd>NvimTreeToggle<CR>', 'Toggle file tree')
-- map('n', '<leader>o', '<Cmd>Gitsigns toggle_signs<CR>', 'Toggle git signs')

-- Misc
map('n', '<leader>p', switch_theme, 'Switch theme')
map('n', 'U', '<C-r>', 'Redo')
map('n', '<leader>w', '<Cmd>w<CR>', 'Write')
map('n', '<leader>s', ':%s//g<Left><Left>', 'Replace all')
map('n', '<leader>r', ':%s//gc<Left><Left><Left>', 'Replace all interactive')
map('n', '<leader>m', ':!mv % ', 'Move file')
map('n', '<leader>u', 'gx', 'Open link')
map('v', '<leader>i', '=gv', 'Auto-indent selection')
map('n', '<leader>i', '==', 'Auto-indent line')
map('n', '<leader>W', '<Cmd>set wrap!<CR>', 'Toggle line wrap')
map('n', '<leader>y', '<Cmd>%y<CR>', 'Yank buffer')
map('n', '<leader>z', '<Cmd>terminal<CR>', 'Open terminal')
map('t', '<Esc>', '<C-\\><C-n>', 'Exit terminal mode')
map('n', '<leader>e', '<Cmd>Lexplore<CR>', 'File tree')
map('v', '<leader>/', '<Esc>/\\%V', 'Search in selection')
map('v', '<leader>s', '<Esc>:%s/\\%V/g<Left><Left>', 'Replace all in selection')
map('v', '<leader>r', '<Esc>:%s/\\%V/gc<Left><Left><Left>', 'Replace all in selection interactive')

-- Diagnostics
map('n', '<leader>d', vim.diagnostic.open_float, 'Diagnostic')
map('n', '[d', vim.diagnostic.goto_prev, 'Previous diagnostic')
map('n', ']d', vim.diagnostic.goto_next, 'Next diagnostic')
map('n', '<leader>l', vim.diagnostic.setloclist, 'Diagnostic list')

-- Run make
map('n', '<leader>k', function()
    local bufdir = vim.fn.expand('%:p:h')
    vim.cmd('lcd ' .. bufdir)
    vim.cmd('!make %')
end, 'Compile file')

-- Toggle relative vs absolute line numbers
map('n', '<leader>n', function()
    if vim.wo.relativenumber then
        vim.wo.relativenumber = false
        vim.wo.number = true
    else
        vim.wo.relativenumber = true
    end
end, 'Toggle relative line nums')


-- OPTIONS

vim.opt.termguicolors = true
vim.g.c_syntax_for_h = true

vim.opt.laststatus = 2  -- status line for each window
vim.opt.showtabline = 1  -- show tabline if >1 tabs open
vim.opt.showmode = false  -- not needed due to lualine
vim.opt.showcmd = false
vim.opt.title = true -- window titlebar
vim.opt.shortmess:append('I')

vim.opt.ruler = false  -- disable extra numbering
vim.opt.wrap = true
vim.opt.cursorline = true  -- highlight current line
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.colorcolumn = "80"

vim.opt.mouse = 'a'  -- enable mouse
vim.opt.clipboard = 'unnamedplus'  -- system clipboard

vim.opt.history = 100
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undofile = true

vim.opt.ttyfast = true  -- fast scrolling
vim.opt.smoothscroll = true

vim.opt.numberwidth = 4
vim.opt.smarttab = true
vim.opt.autoindent = false
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.conceallevel = 0
vim.opt.concealcursor = 'nc'

vim.opt.splitkeep = 'screen'  -- stabilise window open/close

vim.opt.hlsearch = false
vim.opt.incsearch = true

vim.opt.list = true
vim.opt.listchars = {
    space = "·",
    tab = "▸ ",
    trail = "·",
    nbsp = "␣",
    extends = "›",
    precedes = "‹",
}
vim.opt.fillchars = { eob = ' ' }

vim.opt.autocomplete = true
vim.opt.complete:append('o')
vim.opt.completeopt = { 'menuone', 'noselect' }
vim.o.pumheight = 4
-- vim.o.pumborder = 'rounded'
vim.diagnostic.config({
    signs = false,
})

vim.g.netrw_liststyle = 3  -- tree view
vim.g.netrw_banner = 0  -- hide header
vim.g.netrw_winsize = 42  -- width


-- AUTOCMD

-- Close nvim when the last buffer is closed
-- vim.api.nvim_create_autocmd('BufDelete', {
--     callback = function()
--         vim.schedule(function()
--             local buffers = vim.tbl_filter(function(buf)
--                 return vim.api.nvim_buf_is_valid(buf)
--                     and vim.bo[buf].buflisted
--                     and vim.bo[buf].buftype == ''
--                     and vim.api.nvim_buf_get_name(buf) ~= ''
--             end, vim.api.nvim_list_bufs())
--
--             if #buffers == 0 then
--                 vim.cmd('quit')
--             end
--         end)
--     end,
-- })

-- Disable automatic comment on newline
vim.api.nvim_create_autocmd('FileType', {
    callback = function()
        vim.opt_local.formatoptions:remove({ 'c', 'r', 'o' })
    end,
})

-- Highlight text on yank
vim.api.nvim_create_autocmd('TextYankPost', {
    callback = function()
    vim.hl.on_yank({ timeout = 300 })
    end,
})

-- Restore cursor position on file open
vim.api.nvim_create_autocmd('BufReadPost', {
    callback = function()
        local line = vim.fn.line('""')
        if line > 1 and line <= vim.fn.line('$') then
            vim.cmd('normal! g""')
        end
    end,
})

-- Startup time
-- vim.api.nvim_create_autocmd('VimEnter', {
    -- callback = function()
    --     local startuptime = vim.fn.reltimefloat(vim.fn.reltime(vim.g.start_time))
        -- vim.g.startup_time_ms = string.format('%.2f ms', startuptime * 1000)
    -- end,
-- })

-- Turn off relative line numbers when in the command line
vim.api.nvim_create_autocmd('CmdlineEnter', {
    callback = function()
        if vim.o.nu then
            vim.wo.relativenumber = false
            -- Conditional from `https://github.com/rockyzhang24/dotfiles/
            -- commit/03dd14b5d43f812661b88c4660c03d714132abcf`
            -- Workaround for `https://github.com/neovim/neovim/issues/32068`
            if not vim.tbl_contains({ '@', '-' }, vim.v.event.cmdtype) then
                vim.cmd 'redraw'
            end
        end
    end,
})
vim.api.nvim_create_autocmd('CmdlineLeave', {
    callback = function()
        if vim.o.nu then
            vim.wo.relativenumber = true
        end
    end,
})

-- Turn off cursor line background highlighting
vim.api.nvim_create_autocmd('ColorScheme', {
    callback = function()
        vim.api.nvim_set_hl(0, 'CursorLine', { bg = 'NONE' })
    end,
})

-- Configure whitespace for specific file types
vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'javascript', 'typescript', 'css' },
    callback = function()
        vim.opt_local.tabstop = 2
        vim.opt_local.softtabstop = 2
        vim.opt_local.shiftwidth = 2
    end,
})
vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'go' },
    callback = function()
        vim.opt_local.expandtab = false
    end,
})

-- Configure terminal emulator
vim.api.nvim_create_autocmd('TermOpen', {
    callback = function()
        vim.opt_local.list = false
    end,
})

vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(e)
        local client = assert(vim.lsp.get_client_by_id(e.data.client_id))
        if client:supports_method('textDocument/completion') then
            vim.lsp.completion.enable(true, client.id, e.buff,
                { autotrigger = true })
        end
    end
})


-- PLUGINS

-- Lsp

vim.lsp.config('clangd', {
    filetypes = { 'c', 'cpp', 'objc', 'objcpp' },
})

vim.lsp.config('ltex_plus', {
    filetypes = { 'asciidoc', 'bib', 'context', 'gitcommit', 'html', 'org',
        'pandoc', 'plaintex', 'quarto', 'mail', 'rmd', 'rnoweb', 'rst',
        'superhtml', 'tex', 'latex', 'text', 'typst', 'xhtml' },
})

vim.lsp.enable({
    'clangd',
    'rust_analyzer',
    'lua_ls',
    'fortls',
    'ltex_plus',
    'superhtml',
    'ty',
    'oxlint',
    'texlab',
    'wolfram_lsp',
})


-- Formatting

require('conform').setup({
    formatters_by_ft = {
        c = { 'clang-format' },
        cpp = { 'clang-format' },
        objc = { 'clang-format' },
        lua = { 'stylua' },
        python = { 'ruff_fix', 'ruff_format' },
        rust = { 'rustfmt' },
        javascript = { 'oxfmt' },
        typescript = { 'oxfmt' },
        json = { 'oxfmt' },
        jsonc = { 'oxfmt' },
        json5 = { 'oxfmt' },
        tex = { 'tex-fmt' },
        html = { 'superhtml' },
        sh = { 'shfmt' },
        bash = { 'shfmt' },
        zsh = { 'shfmt' },
        fortran = { 'findent' },
        f90 = { 'findent' },
        f95 = { 'findent' },
        f03 = { 'findent' },
        f08 = { 'findent' },
    },
    format_on_save = {
        lsp_format = 'fallback',
    }
})


-- Tabline / Bufferline

require('mini.tabline').setup({
    show_icons = false,
    tabpage_section = 'right',
})


-- Colorizer

require('colorizer').setup({
    user_default_options = {
        RGB = true,  -- #RGB hex codes
        RRGGBB = true,  -- #RRGGBB hex codes
        names = false,  -- 'Name' codes like Blue
        RRGGBBAA = true,  -- #RRGGBBAA hex codes
        rgb_fn = true,  -- CSS rgb() and rgba() functions
        hsl_fn = true,  -- CSS hsl() and hsla() functions
        css = true,  -- Enable all CSS features: rgb_fn, hsl_fn, names, RGB, RRGGBB
        css_fn = true,  -- Enable all CSS functions: rgb_fn, hsl_fn
    }
})


-- Colorscheme

require('gruber-darker').setup({
    bold = true,
    invert = {
        signs = false,
        tabline = false,
        visual = false,
    },
    italic = {
        strings = false,
        comments = true,
        operators = false,
        folds = true,
    },
    undercurl = true,
    underline = true,
})


-- Comment

require('Comment').setup({
    -- Add a space b/w comment and the line
    padding = true,
    -- Whether the cursor should stay at its position
    sticky = true,
    -- Lines to be ignored while comment toggle
    ignore = nil,
    -- LHS of toggle mappings in NORMAL mode
    toggler = {
        line = 'gcc',
        block = 'gb',
    },
    -- LHS of operator-pending mappings in NORMAL and VISUAL mode
    opleader = {
        line = 'gcc',
        block = 'gb',
    },
    -- LHS of extra mappings
    extra = {
        above = 'gcO',
        below = 'gco',
        eol = 'gcA',
    },
    -- Keybindings (can be `false`)
    mappings = {
        -- Operator-pending mapping; `gcc` `gbc` `gc[count]{motion}` `gb[count]{motion}`
        basic = true,
        -- Extra mapping; `gco`, `gcO`, `gcA`
        extra = true,
    },
    -- Function to call before comment toggle
    pre_hook = nil,
    -- Function to call after comment toggle
    post_hook = nil,
})


-- Fzf

require('fzf-lua').setup({
    file_icon_padding = ' ',
    -- fzf_bin = ...,
    -- winopts = { ... },  -- UI Options
    -- keymap = { ... },  -- Neovim keymaps / fzf binds
    -- actions = { ... },  -- Fzf 'accept' binds
    -- fzf_opts = { ... },  -- Fzf CLI flags
    -- fzf_colors = { ... },  -- Fzf `--color` specification
    -- hls = { ... },  -- Highlights
    -- previewers = { ... },  -- Previewers options
    -- files = { ... },
    keymap = {
        builtin = {
            -- neovim `:tmap` mappings for the fzf window
            ['<M-Esc>']     = 'hide',  -- `:FzfLua resume` to continue
            ['<F1>']        = 'toggle-help',
            ['<F2>']        = 'toggle-fullscreen',
            -- Only valid with the 'builtin' previewer
            ['<F3>']        = 'toggle-preview-wrap',
            ['<F4>']        = 'toggle-preview',
            -- Rotate preview clockwise/counter-clockwise
            ['<F5>']        = 'toggle-preview-ccw',
            ['<F6>']        = 'toggle-preview-cw',
            -- `ts-ctx` binds require `nvim-treesitter-context`
            ['<F7>']        = 'toggle-preview-ts-ctx',
            ['<F8>']        = 'preview-ts-ctx-dec',
            ['<F9>']        = 'preview-ts-ctx-inc',
            ['<S-Left>']    = 'preview-reset',
            ['<S-down>']    = 'preview-page-down',
            ['<S-up>']      = 'preview-page-up',
            ['<M-S-down>']  = 'preview-down',
            ['<M-S-up>']    = 'preview-up',
        },
        fzf = {
            -- fzf '--bind=' options
            ['ctrl-z']      = 'abort',
            ['ctrl-u']      = 'unix-line-discard',
            ['ctrl-f']      = 'half-page-down',
            ['ctrl-b']      = 'half-page-up',
            ['ctrl-a']      = 'beginning-of-line',
            ['ctrl-e']      = 'end-of-line',
            ['alt-a']       = 'toggle-all',
            ['alt-g']       = 'first',
            ['alt-G']       = 'last',
            -- Only valid with fzf previewers (bat/cat/git/etc)
            ['f3']          = 'toggle-preview-wrap',
            ['f4']          = 'toggle-preview',
            ['shift-down']  = 'preview-page-down',
            ['shift-up']    = 'preview-page-up',
        },
    },
})


-- Git signs

-- require('gitsigns').setup({
--     signs = {
--         add          = { text = '┃' },
--         change       = { text = '┃' },
--         delete       = { text = '_' },
--         topdelete    = { text = '‾' },
--         changedelete = { text = '~' },
--         untracked    = { text = '┆' },
--     },
--     signs_staged = {
--         add          = { text = '┃' },
--         change       = { text = '┃' },
--         delete       = { text = '_' },
--         topdelete    = { text = '‾' },
--         changedelete = { text = '~' },
--         untracked    = { text = '┆' },
--     },
--     signs_staged_enable = true,
--     signcolumn = false,   -- Toggle with `:Gitsigns toggle_signs`
--     numhl = false,  -- Toggle with `:Gitsigns toggle_numhl`
--     linehl = false,  -- Toggle with `:Gitsigns toggle_linehl`
--     word_diff = false,  -- Toggle with `:Gitsigns toggle_word_diff`
--     watch_gitdir = {
--         follow_files = true
--     },
--     auto_attach = true,
--     attach_to_untracked = false,
--     current_line_blame = false,  -- Toggle with `:Gitsigns toggle_current_line_blame`
--     current_line_blame_opts = {
--         virt_text = true,
--         virt_text_pos = 'eol',  -- 'eol' | 'overlay' | 'right_align'
--         delay = 1000,
--         ignore_whitespace = false,
--         virt_text_priority = 100,
--         use_focus = true,
--     },
--     current_line_blame_formatter = '<author>, <author_time:%R> - <summary>',
--     sign_priority = 6,
--     update_debounce = 100,
--     status_formatter = nil,  -- `nil` => default
--     max_file_length = 40000,
--     preview_config = {
--         -- Options passed to nvim_open_win
--         border = 'single',
--         style = 'minimal',
--         relative = 'cursor',
--         row = 0,
--         col = 1
--     },
-- })


-- Status line

local diagnostics = {
    'diagnostics',
    sources = { 'nvim_diagnostic' },
    sections = { 'error', 'warn' },
    symbols = { error = ' ', warn = ' ' },
    colored = true,
    update_in_insert = false,
    always_visible = false,
    cond = function()
        return vim.bo.filetype ~= 'markdown'
    end,
}

lualine_config = {
    options = {
        icons_enabled = true,
        theme = 'auto',
        component_separators = { left = '', right = '' },
        section_separators = { left = '', right = '' },
        disabled_filetypes = { 'alpha', 'dashboard' },
        always_divide_middle = true,
    },
    sections = {
        lualine_a = { 'mode' },
        lualine_b = { 'branch' },
        lualine_c = { 'filename' },
        lualine_x = { diagnostics, 'encoding', 'fileformat' },
        lualine_y = { 'filetype' },
        lualine_z = { function() return '%l:%v' end },
    },
    inactive_winbar = {},
    -- extensions = { 'nvim-tree' },
}

-- Transparency override for old pywal; not needed with pywal16
--vim.api.nvim_set_hl(0, 'lualine_c_normal', { bg = 'none' })
--vim.api.nvim_set_hl(0, 'lualine_c_inactive', { bg = 'none' })
--vim.api.nvim_set_hl(0, 'lualine_x_normal', { bg = 'none' })
--vim.api.nvim_set_hl(0, 'lualine_x_inactive', { bg = 'none' })



-- Linting

-- local lint = require('lint')
--
-- lint.linters_by_ft = {
--     lua = { 'selene' },
--     python = { 'ruff', 'ty' },
--     sh = { 'bash' },
--     c = { 'cppcheck' },
--     html = { 'htmlhint' },
--     javascript = { 'oxlint' },
--     typescript = { 'oxlint' },
-- }
--
-- lint.linters.ty = {
--     cmd = 'ty',
--     stdin = false,
--     args = { 'check', '--output-format', 'concise', '--no-progress' },
--     stream = 'stdout',
--     ignore_exitcode = true,
--     parser = require('lint.parser').from_errorformat(
--         '%f:%l:%c: %m',
--         { source = 'ty', severity = vim.diagnostic.severity.ERROR }
--     ),
-- }
--
-- for ft, names in pairs(lint.linters_by_ft) do
--     for _, name in ipairs(names) do
--         if not lint.linters[name] then
--             vim.notify(
--                 ('Linter "%s" for %s is not registered'):format(name, ft),
--                 vim.log.levels.WARN
--             )
--         end
--     end
-- end

-- Lint when file is written to
-- `try_lint` without arguments runs the linters defined in `linters_by_ft` for
-- the current filetype on write
-- vim.api.nvim_create_autocmd('BufWritePost', {
--     callback = function()
--         require('lint').try_lint()
--     end,
-- })


-- Treesitter

local treesitter = require('nvim-treesitter')

local languages = { 'bash', 'c', 'css', 'cpp', 'fortran', 'go', 'html', 'java',
    'javascript', 'json', 'latex', 'lua', 'markdown', 'markdown_inline',
    'python', 'rust', 'tsx', 'typescript', 'zsh' }

treesitter.setup()

treesitter.install(languages)

vim.api.nvim_create_autocmd('FileType', {
    pattern = languages,

    callback = function()
        vim.treesitter.start()
        vim.bo.indentexpr = 'v:lua.require("nvim-treesitter").indentexpr()'
    end,
})


-- Keymap popup

local which_key = require('which-key')

which_key.add({
    { '<leader>F', group = 'Fuzzy find' },
    { '<leader>c', group = 'Csv' },
})

which_key.setup({
    keys = {
        scroll_down = '<C-j>',
        scroll_up = '<C-k>',
    }
})


-- Align text

require('mini.align').setup()


load_theme()
