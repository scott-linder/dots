vim.opt.fillchars = { vert = '│', fold = '─', diff = '─' }
vim.opt.listchars = { tab = '»·', trail = '·' }
vim.opt.list = true

vim.opt.wrap = true
vim.opt.linebreak = true

vim.opt.colorcolumn = { '81', '82' }

vim.opt.signcolumn = 'yes:1'
vim.opt.number = true
vim.opt.scrolloff = 2

vim.opt.joinspaces = false
vim.opt.formatoptions:append '2'

vim.opt.undofile = true
vim.opt.backup = false
vim.opt.writebackup = false

vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 2

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = false

vim.opt.comments:remove '://'
vim.opt.comments:append ':///'
vim.opt.comments:append '://'

require('vim._core.ui2').enable {}

-- We need a way to consistently get to normal mode no matter where we are,
-- ideally without having to leave the home row. Pick something that doesn't
-- seem to conflict with any control sequences in terminal emulators or any
-- utilities.
vim.keymap.set({ 'i', 't', 'c' }, '<C-j>', '<C-\\><C-n>')

-- Some plugins use terminal buffers, leave them be
local term_likely_managed = function(buf)
  local b = vim.b[buf]
  local bo = vim.bo[buf]
  return not bo.buflisted or b.guh or bo.filetype:match("^Telescope.*")
end
local term_group = vim.api.nvim_create_augroup('UserTerm', {})
vim.api.nvim_create_autocmd('TermOpen', {
  group = term_group,
  callback = function(ev)
    if term_likely_managed(ev.buf) then
      return
    end
    vim.opt_local.signcolumn = 'no'
    vim.opt_local.number = false
    vim.opt_local.scrolloff = 0
    vim.cmd('keepalt file term-' .. vim.fn.rand())
    pcall(vim.cmd, 'DisableWhitespace')
  end,
})
-- Replace the default TermClose behavior in the nvim.terminal augroup with our
-- own vim-bbye-like behavior
vim.api.nvim_clear_autocmds({ group = 'nvim.terminal', event = 'TermClose' })
vim.api.nvim_create_autocmd('TermClose', {
  group = term_group,
  callback = function(ev)
    if term_likely_managed(ev.buf) then
      return
    end
    -- FIXME: mimic bbye more accurately by finding all other active windows
    -- with the same now-closing term buffer and giving them a new buffer too.
    --
    -- Alternatively, scrape the scrollback into a temporary buffer a-la
    -- discreesteakmachine in
    -- https://www.reddit.com/r/neovim/comments/1se2x4q/differences_in_how_terminal_closing_is_handled/
    vim.cmd.enew()
    vim.cmd.bd('#')
    vim.bo.swapfile = false
    vim.bo.bufhidden = 'wipe'
    vim.bo.buftype = ''
    vim.bo.buflisted = false
  end,
})

-- If the stars don't align attempts to use osc52 result in long timeouts and
-- error messages, so just disable it
local termfeatures = vim.g.termfeatures or {}
termfeatures.osc52 = false
vim.g.termfeatures = termfeatures
-- When we do have a clipboard, it is nice to have shortcuts to the + register
vim.keymap.set({ 'n' }, '<C-S-v>', '"+p')
vim.keymap.set({ 'i', 'c' }, '<C-S-v>', '<C-r>+')
vim.keymap.set({ 't' }, '<C-S-v>', '<C-\\><C-n>"+pi')
vim.keymap.set({ 'n' }, 'YY', '"+yy')
vim.keymap.set({ 'n' }, 'Y', '"+y')
vim.keymap.set({ 'v' }, 'Y', '"+y')

-- Neovide
vim.g.neovide_fullscreen = false
vim.keymap.set("n", "<M-CR>", function() vim.g.neovide_fullscreen = not vim.g.neovide_fullscreen end)
vim.o.winborder = 'rounded'
vim.g.neovide_floating_corner_radius = 0.1
vim.opt.guifont = 'CommitMono Nerd Font Mono:h12:w0:#e-antialias:#h-full'
local get_hl = function(name)
  return vim.api.nvim_get_hl(0, {id=vim.api.nvim_get_hl_id_by_name(name)})
end
vim.g.neovide_title_background_color = string.format("%x", get_hl('Normal').bg)
vim.g.neovide_title_text_color = string.format("%x", get_hl('Normal').fg)
vim.g.neovide_detach_on_quit = 'always_detach'
vim.g.neovide_hide_mouse_when_typing = true
vim.g.neovide_cursor_animation_length = 0
vim.g.neovide_scroll_animation_length = 0.1
local start_scale = 0.9
vim.g.neovide_scale_factor = start_scale
local change_scale_factor = function(delta)
  vim.g.neovide_scale_factor = vim.g.neovide_scale_factor * delta
end
vim.keymap.set("n", "<C-0>", function() vim.g.neovide_scale_factor = start_scale end)
vim.keymap.set("n", "<C-=>", function() change_scale_factor(1.25) end)
vim.keymap.set("n", "<C-->", function() change_scale_factor(1/1.25) end)

-- screen-like tab management
vim.keymap.set({ 'n', 't', 'i' }, '<C-a>c', function() vim.cmd.tabnew() end)
vim.keymap.set({ 'n', 't', 'i' }, '<C-a>d', function() vim.cmd.tabclose() end)
vim.keymap.set({ 'n', 't', 'i' }, '<C-a>n', function() vim.cmd.tabnext() end)
vim.keymap.set({ 'n', 't', 'i' }, '<C-a>p', function() vim.cmd.tabprev() end)
for i = 1, 9 do
  vim.keymap.set({ 'n', 't', 'i' }, '<C-a>' .. i, function() vim.cmd.tabnext(i) end)
end

local windowkeys = vim.split('hjklHJKLTvstbrR=-+<>', '')
for _, key in ipairs(windowkeys) do
  vim.keymap.set({ 'n' }, '<space>w' .. key, '<C-w>' .. key)
  -- "unmap" the ctrl version as a learning aide
  --vim.keymap.set({ 'n' }, '<C-w>' .. key, '<Nop>')
end
vim.keymap.set({ 'n' }, '<space>wd', '<C-w>c')

-- workaround to force sync contents of windows after reattaching
-- likely due to https://github.com/neovide/neovide/issues/3013 ?
vim.keymap.set({ 'n' }, '<space>we', '<C-w>v<C-w>c')

vim.keymap.set({ 'n' }, '<space>wp', ':b#<cr>')
vim.keymap.set({ 'n', 't', 'i' }, '<M-p>', function()
  vim.api.nvim_put({ vim.fn.bufname('#') }, "c", true, true)
end)

-- jump to previous shell prompt
-- TODO support proper prompt markers when available
vim.keymap.set({ 'n', 'x' }, '<space>c', 'k?^[❮❯]<CR>')

vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'gitcommit', 'gitrebase' },
  callback = function(ev)
    vim.bo[ev.buf].bufhidden = 'delete'
  end,
})

local delta_goto_file_at_line_number = function()
  local linenumber = vim.fn.expand('<cword>')
  local deltaline = vim.fn.search('Δ ', 'bn')
  if deltaline == 0 then return end
  local filename = string.gsub(vim.fn.getline(deltaline), 'Δ ', "", 1)
  vim.cmd(string.format('e +:%s %s', linenumber, filename))
end
vim.keymap.set({ 'n' }, '<space>gf', delta_goto_file_at_line_number)


--[[
-- Plugin Configs
--
-- (Everything above should work with a stock neovim install.)
--]]

-- Our plugins are managed as a pack by home-manager; if it hasn't installed
-- them there is nothing for us to do.
if not vim.fn.isdirectory(vim.fn.stdpath('data') .. 'site/pack/hm') then
  return
end

-- 'sainnhe/sonokai',
vim.o.termguicolors = true
vim.g.sonokai_style = 'default'
vim.g.sonokai_better_performance = 0
vim.g.sonokai_dim_inactive_windows = 0
vim.g.sonokai_diagnostic_virtual_text = 'colored'
vim.cmd.colorscheme('sonokai')
-- 'nvim-lualine/lualine.nvim',
vim.opt.laststatus = 3
vim.opt.showmode = false
local tabline_config = {
  lualine_a = {
    {
      'tabs',
      mode = 2,
      show_modified_status = false,
      fmt = function(name, context)
        return vim.fs.basename(vim.fn.getcwd(-1, context.tabnr))
      end,
    }
  },
  lualine_b = {},
  lualine_c = {},
  lualine_x = {},
  lualine_y = {},
  lualine_z = {},
}
local sections_config = {
  lualine_a = { 'mode' },
  lualine_b = { 'branch', 'diff', 'diagnostics' },
  lualine_c = {},
  lualine_x = { 'encoding', 'fileformat', 'filetype' },
  lualine_y = { 'progress' },
  lualine_z = { 'location' },
}
local winbar_config = {
  lualine_a = {},
  lualine_b = {},
  lualine_c = { { 'filename', path = 1 } },
  lualine_x = {},
  lualine_y = {},
  lualine_z = {},
}
require('lualine').setup {
  options = {
    theme = 'sonokai',
    always_show_tabline = true,
  },
  tabline = tabline_config,
  sections = sections_config,
  inactive_sections = sections_config,
  winbar = winbar_config,
  inactive_winbar = winbar_config,
}
-- 'nvim-telescope/telescope.nvim',
local telescope = require 'telescope'
local actions = require 'telescope.actions'
local action_state = require 'telescope.actions.state'
local builtin = require 'telescope.builtin'
local sorters = require 'telescope.sorters'
local put = function(prompt_bufnr)
  local current_picker = action_state.get_current_picker(prompt_bufnr)
  local v = ''
  if #current_picker:get_multi_selection() > 0 then
    local values = vim.iter(ipairs(current_picker:get_multi_selection())):map(function(_, v)
      return v.value
    end):totable()
    v = table.concat(values, ' ')
  else
    v = action_state.get_selected_entry().value
  end
  actions.close(prompt_bufnr)
  vim.api.nvim_put({v}, 'c', true, true)
end
telescope.setup {
  defaults = {
    mappings = {
      i = {
        ['<C-j>'] = function(_)
          vim.cmd.stopinsert()
        end,
        ['<C-p>'] = put,
        ['<C-s>'] = actions.select_all,
        ['<C-d>'] = actions.drop_all,
      },
      n = {
        ['<C-p>'] = put,
        ['<C-s>'] = actions.select_all,
        ['<C-d>'] = actions.drop_all,
      },
    },
  },
  pickers = {
    builtin = {
      previewer = false,
    },
    buffers = {
      ignore_current_buffer = true,
      sort_mru = true,
    },
    git_commits = {
      git_command = { 'git', 'log', '-16', '--pretty=oneline', '--decorate' },
      sorter = sorters.fuzzy_with_index_bias {},
    },
  },
}
for _, ext in ipairs({ 'find_pickers', 'undo', 'fzf', 'yank_history' }) do
  telescope.load_extension(ext)
end
vim.cmd.cnoreabbrev('T', 'Telescope')
vim.keymap.set({ 'n', 't', 'i' }, '<C-f>', function()
  telescope.extensions.find_pickers.find_pickers {}
end)
vim.keymap.set({ 'n', 't', 'i' }, '<C-o>', function()
  builtin.buffers { only_cwd = true }
end)
vim.keymap.set({ 'n', 't', 'i' }, '<C-S-o>', function()
  builtin.buffers {}
end)
vim.keymap.set({ 'n' }, '<space><space>f', builtin.find_files)
vim.keymap.set({ 'n' }, '<space><space>g', builtin.live_grep)
vim.keymap.set({ 'n' }, '<space><space>r', builtin.registers)
vim.keymap.set({ 'n' }, '<space><space>h', builtin.help_tags)
vim.keymap.set({ 'n' }, '<space><space>u', function()
  telescope.extensions.undo.undo {}
end)
vim.keymap.set({ 'n' }, '<space><space>y', function()
  telescope.extensions.yank_history.yank_history {}
end)
-- 'moll/vim-bbye',
vim.keymap.set({ 'n' }, '<space>d', ':Bdelete<cr>')
for _, name in ipairs({ 'Bd', 'BD' }) do
  vim.api.nvim_create_user_command(name, 'Bdelete<bang>', {
    nargs = '?',
    bang = true,
    complete = 'buffer',
  })
end
-- 'neovim/nvim-lspconfig',
vim.keymap.set({ 'n' }, '[d', function() vim.diagnostic.jump({ count = -1 }) end)
vim.keymap.set({ 'n' }, ']d', function() vim.diagnostic.jump({ count = 1 }) end)
vim.keymap.set({ 'n' }, '[e', function() vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR }) end)
vim.keymap.set({ 'n' }, ']e', function() vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR }) end)
vim.keymap.set({ 'n' }, '<space>e', vim.diagnostic.open_float)
vim.keymap.set({ 'n' }, '<space>le', vim.diagnostic.setloclist)
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspConfig', {}),
  callback = function(ev)
    vim.bo[ev.buf].omnifunc = 'v:lua.vim.lsp.omnifunc'
    local bufopts = { silent = true, buffer = ev.buf }
    vim.keymap.set({ 'n' }, 'gD', vim.lsp.buf.declaration, bufopts)
    vim.keymap.set({ 'n' }, 'gd', vim.lsp.buf.definition, bufopts)
    vim.keymap.set({ 'n' }, 'K', vim.lsp.buf.hover, bufopts)
    vim.keymap.set({ 'n' }, 'gi', vim.lsp.buf.implementation, bufopts)
    vim.keymap.set({ 'n' }, 'gr', vim.lsp.buf.references, bufopts)
    vim.keymap.set({ 'n' }, '<C-k>', vim.lsp.buf.signature_help, bufopts)
    vim.keymap.set({ 'n' }, '<space>lD', vim.lsp.buf.type_definition, bufopts)
    vim.keymap.set({ 'n' }, '<space>lr', vim.lsp.buf.rename, bufopts)
    vim.keymap.set({ 'n' }, '<space>la', vim.lsp.buf.code_action, bufopts)
    vim.keymap.set({ 'n', 'v' }, '<space>li', function()
      local opts = { bufnr = 0 }
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(opts), opts)
    end, bufopts)
    vim.api.nvim_create_user_command('A', 'ClangdSwitchSourceHeader', {})
  end,
})
vim.lsp.enable('clangd')
vim.lsp.enable('lua_ls')
vim.lsp.enable('rust_analyzer')
vim.lsp.config('tblgen_lsp_server', {
  cmd = { 'tblgen-lsp-server', '--tablegen-compilation-database=tablegen_compile_commands.yml' },
})
-- 'stevearc/conform.nvim',
require('conform').setup({
  formatters_by_ft = {
    cpp = { 'clang-format' },
    rust = { 'rustfmt' },
    ['*'] = { 'trim_whitespace' },
  },
})
vim.o.formatexpr = 'v:lua.require("conform").formatexpr()'
-- 'folke/lazydev.nvim'
require('lazydev').setup({})
-- 'gbprod/yanky.nvim',
require('yanky').setup({})
vim.keymap.set({ 'n', 'x' }, 'p',     '<Plug>(YankyPutAfter)')
vim.keymap.set({ 'n', 'x' }, 'P',     '<Plug>(YankyPutBefore)')
vim.keymap.set({ 'n', 'x' }, 'gp',    '<Plug>(YankyGPutAfter)')
vim.keymap.set({ 'n', 'x' }, 'gP',    '<Plug>(YankyGPutBefore)')
vim.keymap.set({ 'n' }, '<c-p>', '<Plug>(YankyPreviousEntry)')
vim.keymap.set({ 'n' }, '<c-n>', '<Plug>(YankyNextEntry)')
-- 'p00f/clangd_extensions.nvim',
require('clangd_extensions').setup({
  ring = {
    update_register_on_cycle = true,
  },
})
-- "https://codeberg.org/andyg/leap.nvim",
local leap = require('leap')
vim.keymap.set({'n', 'x', 'o'}, 's', '<Plug>(leap)')
vim.keymap.set({ 'n' },             'S', '<Plug>(leap-from-window)')
leap.opts.preview_filter =
    function(ch0, ch1, ch2)
      return not (
        ch1:match('%s') or
        ch0:match('%a') and ch1:match('%a') and ch2:match('%a')
      )
    end
leap.opts.equivalence_classes = { ' \t\r\n', '([{', ')]}', '\'"`' }
leap.opts.safe_labels = {}
leap.opts.labels = 'hjklhgfdsaqwerpoizxcv/.,mn'
-- 'nvim-treesitter/nvim-treesitter',
require('nvim-treesitter').setup({})
-- 'nvim-treesitter/nvim-treesitter-context',
require('treesitter-context').setup({
  enable = false,
  mode = 'topline',
})
vim.keymap.set({ 'n', 'v' }, '<space>lc', '<cmd>TSContext toggle<cr>')
-- 'justinmk/guh.nvim'
--[[
vim.api.nvim_set_hl(0, 'GuhDiffFile', { link = 'DiffChange' })
vim.keymap.set({ 'n' }, 'go', '<cmd>tab Guh .<cr>')
--]]
