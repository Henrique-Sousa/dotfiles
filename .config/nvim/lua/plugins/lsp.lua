return {
  -- Development helper to dynamically map workspace paths for lua_ls
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {}
  },

  -- Install the package manager
  {
    "williamboman/mason.nvim",
    opts = {}
  },

  -- Setup the Language Server
  {
    'mfussenegger/nvim-jdtls',
    dependencies = 'hrsh7th/cmp-nvim-lsp'
  },

  -- Get code completion
  {
    "hrsh7th/nvim-cmp",
    version = false,              -- Ignore tags because nvim-cmp has a very old tag
    dependencies = {
      'L3MON4D3/LuaSnip',         -- Snippet engine
      'saadparwaiz1/cmp_luasnip', -- Snippet engine adapter
      'hrsh7th/cmp-nvim-lsp'      -- Source for LSP completion
    },
    config = function()
      local cmp = require('cmp')
      local luasnip = require('luasnip')

      cmp.setup({
        snippet = {
          expand = function(args)
            require('luasnip').lsp_expand(args.body)
          end
        },
        mapping = {
          ['<C-c>'] = cmp.mapping.abort(),
          ['<CR>'] =  cmp.mapping.confirm(),
          ['<C-n>'] = cmp.mapping.select_next_item(),
          ['<C-p>'] = cmp.mapping.select_prev_item(),

          -- Jump to the next argument / snippet placeholder
          ['<Tab>'] = cmp.mapping(function(fallback)
            if luasnip.expand_or_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, { 'i', 's' }),

          -- Jump to the previous argument / snippet placeholder
          ['<S-Tab>'] = cmp.mapping(function(fallback)
            if luasnip.jumpable(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, { 'i', 's' }),
        },
        sources = {
          { name = 'nvim_lsp' },
          { name = 'luasnip' }
        }
      })
    end
  },

  -- Native LSP config
  {
    "neovim/nvim-lspconfig",
    config = function()
      -- Tell Neovim where Mason stores its binaries so "texlab" can execute
      vim.env.PATH = vim.fn.stdpath("data") .. "/mason/bin:" .. vim.env.PATH

      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      -- Force capability support for code actions & completion text edits
      capabilities.textDocument.completion.completionItem.additionalTextEditsSupport = true

      -- vim.lsp.config("pyright", { capabilities = capabilities })
      -- vim.lsp.config("lua_ls", { capabilities = capabilities })

      vim.lsp.config('ts_ls', {
        cmd = { "typescript-language-server", "--stdio" },
        filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
        -- This is a hint to tell nvim to find your project root from a file within the tree
        root_dir = vim.fs.root(0, { 'package.json', '.git' }),
        capabilities = capabilities,
        -- Hide all ts_ls diagnostics on JS files (server still computes them,
        -- which keeps <leader>ci "add missing imports" working)
        handlers = {
          ['textDocument/publishDiagnostics'] = function(err, result, ctx, config)
            if result and result.uri:match('%.js[x]?$') then
              return
            end
            return vim.lsp.handlers['textDocument/publishDiagnostics'](err, result, ctx, config)
          end,
        },
        settings = {
          javascript = {
            suggest = {
              autoImports = true, -- Enables the auto-import suggestion engine
            },
            updateImportsOnFileMove = { enabled = "always" },
          },
          typescript = {
            suggest = {
              autoImports = true,
            },
            updateImportsOnFileMove = { enabled = "always" },
          },
        },
      })

      vim.lsp.config('eslint', {
        cmd = { "vscode-eslint-language-server", "--stdio" },
        filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
        root_dir = vim.fs.root(0, { 'package.json', '.git' }),
        capabilities = capabilities,
        settings = {
          workingDirectories = { mode = "auto" },
        }
      })

      -- automatically run ESLint --fix whenever you save a file
      vim.api.nvim_create_autocmd("BufWritePre", {
        pattern = { "*.js", "*.jsx", "*.ts", "*.tsx" },
        callback = function(args)
          -- Safely calls formatting only on language servers that support it
          vim.lsp.buf.format({ 
            bufnr = args.buf,
            async = false 
          })
        end,
      })

      vim.lsp.config('clangd', {
        cmd = { '/usr/bin/clangd' },
        filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda', 'proto' },
      })

      vim.lsp.config("texlab", {
        cmd = { "texlab" },
        filetypes = { "tex", "bib" },
        root_dir = function(bufnr, on_dir)
          local path = vim.api.nvim_buf_get_name(bufnr)
          local root = vim.fs.root(path, { '.git', 'main.tex', 'latexmkrc' })
          on_dir(root or vim.fs.dirname(path))
        end,
        settings = {
          texlab = {
            build = {
              executable = "latexmk",
              args = { "-pdf", "-interaction=nonstopmode", "-synctex=1", "%f" },
              onSave = true,
            },
            forwardSearch = {
              executable = "zathura",
              args = { "--synctex-forward", "%l:1:%f", "%p" },
            },
          },
        },
        capabilities = capabilities
      })

      -- -- Start the language server automatically on target filetypes
      vim.lsp.enable({
        "clangd",
        "ts_ls",
        "eslint",
        "texlab",
        -- "lua_ls",
        -- "pyright",
      })

      -- `<leader>ci` needs two separate ts_ls code actions. The second request
      -- is made only after the first edit is applied, so it operates on the
      -- updated buffer instead of stale positions.
      local function apply_ts_code_action(client, bufnr, kind, done, attempt)
        attempt = attempt or 0
        local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
        params.context = { only = { kind }, diagnostics = {} }

        client:request('textDocument/codeAction', params, function(err, actions)
          local action = not err and actions and actions[1]

          -- ts_ls returns a skeleton action with no edit until its own
          -- diagnostics are ready. Retry briefly instead of silently doing
          -- nothing when the key is pressed right after opening a file.
          if action and not action.edit and not action.command
              and not action.disabled and attempt < 6 then
            vim.defer_fn(function()
              apply_ts_code_action(client, bufnr, kind, done, attempt + 1)
            end, 250)
            return
          end

          if action and action.edit then
            vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
          elseif action and action.command then
            client:exec_cmd(action.command, { bufnr = bufnr }, done)
            return
          end
          if done then done() end
        end, bufnr)
      end

      local function add_and_clean_imports(bufnr)
        local client = vim.iter(vim.lsp.get_clients({ bufnr = bufnr })):find(function(c)
          return c.name == 'ts_ls' or c.name == 'vtsls'
        end)
        if not client then return end

        -- 'source.organizeImports.ts' only sorts/combines in ts_ls 5.x;
        -- removal is its own action.
        apply_ts_code_action(client, bufnr, 'source.addMissingImports.ts', function()
          apply_ts_code_action(client, bufnr, 'source.removeUnusedImports.ts')
        end)
      end

      vim.api.nvim_create_autocmd('LspAttach', {
        callback = function(args)
          local bufnr = args.buf

          local base_opts = { buffer = bufnr, remap = false }

          -- Helper to add a description to base options
          local function opts(desc)
            return vim.tbl_extend("force", base_opts, { desc = desc })
          end

          -- Navigation
          vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts("LSP: Go to definition"))
          vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts("LSP: Go to declaration"))
          vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts("LSP: Show references"))
          vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts("LSP: Go to implementation"))
          vim.keymap.set('n', 'gy', vim.lsp.buf.type_definition, opts("LSP: Go to type definition"))

          -- Interaction
          vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts("LSP: Show hover information"))
          vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, opts("LSP: Show signature help"))
          vim.keymap.set('n', '<leader>cr', vim.lsp.buf.rename, opts("LSP: Rename symbol"))
          vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, opts("LSP: Code action"))

          -- Add missing imports, then organize/remove unused ones in one press
          vim.keymap.set('n', '<leader>ci', function()
            add_and_clean_imports(bufnr)
          end, opts("LSP: Add missing + remove unused imports"))
          vim.keymap.set('n', '<leader>cs', vim.lsp.buf.workspace_symbol, opts("LSP: Workspace symbol"))
          vim.keymap.set('n', '<leader>cf', vim.lsp.buf.format, opts("LSP: Format code"))

          -- Diagnostics
          vim.keymap.set('n', '<space>co', vim.diagnostic.open_float, opts("Diagnostics: Open float"))
          vim.keymap.set('n', '<space>cq', vim.diagnostic.setqflist, opts("Diagnostics: Set quickfix list"))
          vim.keymap.set('n', '<space>cl', vim.diagnostic.setloclist, opts("Diagnostics: Set location list"))

          vim.keymap.set('n', '[d', function()
            vim.diagnostic.jump({ count = -1, float = true })
          end, opts("Diagnostics: Jump to previous"))

          vim.keymap.set('n', ']d', function()
            vim.diagnostic.jump({ count = 1, float = true })
          end, opts("Diagnostics: Jump to next"))
        end
      })
    end
  },
}
