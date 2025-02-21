vim.opt.signcolumn = "yes"

require("mason").setup();
require("mason-lspconfig").setup();

local lspconfig_defaults = require("lspconfig").util.default_config
lspconfig_defaults.capabilities = vim.tbl_deep_extend(
  "force",
  lspconfig_defaults.capabilities,
  require("cmp_nvim_lsp").default_capabilities()
)

vim.api.nvim_create_autocmd("LspAttach", {
  desc = "LSP actions",
  callback = function(event)
    local opts = { buffer = event.buf }

    vim.keymap.set("n", "<leader>h", vim.lsp.buf.hover, opts)
    vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, opts)
    vim.keymap.set("n", "<leader>gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "<leader>gD", vim.lsp.buf.declaration, opts)
    vim.keymap.set("n", "<leader>gi", vim.lsp.buf.implementation, opts)
    vim.keymap.set("n", "<leader>go", vim.lsp.buf.type_definition, opts)
    vim.keymap.set("n", "<leader>gr", vim.lsp.buf.references, opts)
    vim.keymap.set("n", "<leader>gs", vim.lsp.buf.signature_help, opts)
    vim.keymap.set("n", "<leader>r", vim.lsp.buf.rename, opts)
    vim.keymap.set("n", "<leader>fm", vim.lsp.buf.format, opts)
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
  end,
})

local luasnip = require("luasnip")
local cmp = require("cmp")

cmp.setup({
  sources = {
    { name = "nvim_lsp" },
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

require("lspconfig").clangd.setup({})
require("lspconfig").kotlin_language_server.setup({})
require("lspconfig").ts_ls.setup({})
require("lspconfig").jsonls.setup({})
require("lspconfig").lua_ls.setup {
  on_init = function(client)
    if client.workspace_folders then
      local path = client.workspace_folders[1].name
      if path ~= vim.fn.stdpath("config") and (vim.loop.fs_stat(path.."/.luarc.json") or vim.loop.fs_stat(path.."/.luarc.jsonc")) then
        return
      end
    end

    client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
      runtime = {
        -- Tell the language server which version of Lua you"re using
        -- (most likely LuaJIT in the case of Neovim)
        version = "LuaJIT"
      },
      -- Make the server aware of Neovim runtime files
      workspace = {
        checkThirdParty = false,
        library = {
          vim.env.VIMRUNTIME
          -- Depending on the usage, you might want to add additional paths here.
          -- "${3rd}/luv/library"
          -- "${3rd}/busted/library",
        }
        -- or pull in all of "runtimepath". NOTE: this is a lot slower and will cause issues when working on your own configuration (see https://github.com/neovim/nvim-lspconfig/issues/3189)
        -- library = vim.api.nvim_get_runtime_file("", true)
      }
    })
  end,
  settings = {
    Lua = {}
  }
}
