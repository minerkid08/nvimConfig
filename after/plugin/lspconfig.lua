vim.opt.signcolumn = 'yes'

require("mason").setup();
require("mason-lspconfig").setup();

local lspconfig_defaults = require('lspconfig').util.default_config
lspconfig_defaults.capabilities = vim.tbl_deep_extend(
  'force',
  lspconfig_defaults.capabilities,
  require('cmp_nvim_lsp').default_capabilities()
)

vim.api.nvim_create_autocmd('LspAttach', {
  desc = 'LSP actions',
  callback = function(event)
    local opts = { buffer = event.buf }

    vim.keymap.set('n', '<leader>h', '<cmd>lua vim.lsp.buf.hover()<cr>', opts)
    vim.keymap.set('n', '<leader>gd', '<cmd>lua vim.lsp.buf.definition()<cr>', opts)
    vim.keymap.set('n', '<leader>gD', '<cmd>lua vim.lsp.buf.declaration()<cr>', opts)
    vim.keymap.set('n', '<leader>gi', '<cmd>lua vim.lsp.buf.implementation()<cr>', opts)
    vim.keymap.set('n', '<leader>go', '<cmd>lua vim.lsp.buf.type_definition()<cr>', opts)
    vim.keymap.set('n', '<leader>gr', '<cmd>lua vim.lsp.buf.references()<cr>', opts)
    vim.keymap.set('n', '<leader>gs', '<cmd>lua vim.lsp.buf.signature_help()<cr>', opts)
    vim.keymap.set('n', '<leader>r', '<cmd>lua vim.lsp.buf.rename()<cr>', opts)
    vim.keymap.set('n', '<leader>fm', '<cmd>lua vim.lsp.buf.format({async = true})<cr>', opts)
    vim.keymap.set('n', '<leader>ca', '<cmd>lua vim.lsp.buf.code_action()<cr>', opts)
  end,
})

local luasnip = require('luasnip')
local cmp = require('cmp')

cmp.setup({
  sources = {
    { name = 'nvim_lsp' },
  },
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body);
    end
  },
  mapping = cmp.mapping.preset.insert({
    ["<Tab>"] = cmp.mapping(function(fallback)
      if (cmp.visible()) then
        cmp.select_next_item()
      elseif (luasnip.locally_jumpable(1)) then
        luasnip.jump(1)
      else
        fallback();
      end
    end, { "i" }),
    ["<S-Tab>"] = cmp.mapping(function(fallback)
      if (cmp.visible()) then
        cmp.select_prev_item()
      elseif (luasnip.locally_jumpable(-1)) then
        luasnip.jump(-1)
      else
        fallback();
      end
    end, { "i" }),
    ["<CR>"] = cmp.mapping(function(fallback)
      if (cmp.visible()) then
        if (luasnip.expandable()) then
          luasnip.expand()
        else
          cmp.confirm({ behavior = cmp.ConfirmBehavior.insert, select = true })
        end
      else
        fallback();
      end
    end, { "i" }),
  }),
})

require("lspconfig").lua_ls.setup({})
require("lspconfig").clangd.setup({})
require("lspconfig").kotlin_language_server.setup({})
