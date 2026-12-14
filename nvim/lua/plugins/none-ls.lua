return {
  'nvimtools/none-ls.nvim',
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    local null_ls = require 'null-ls'

    -- Look for .clang-format in project root
    local function find_clang_format()
      local dir = vim.fn.expand '%:p:h'

      while true do
        local file = dir .. '/.clang-format'

        if vim.fn.filereadable(file) == 1 then
          return file
        end

        if dir == '/' then
          break
        end

        dir = vim.fn.fnamemodify(dir, ':h')
      end

      return nil
    end

    -- Select project configuration or global fallback
    local function clang_format_args()
      local project_config = find_clang_format()

      if project_config then
        return { '--style=file' }
      end
    end

    -- Setup none-ls
    null_ls.setup {
      sources = {
        null_ls.builtins.formatting.clang_format.with {
          extra_args = clang_format_args,
          to_stdin = true,
        },
      },

      on_attach = function(client, bufnr)
        if client:supports_method 'textDocument/formatting' then
          vim.keymap.set('n', '<leader>cf', function()
            vim.lsp.buf.format {
              bufnr = bufnr,
              async = false,
              filter = function(format_client)
                return format_client.name == 'null-ls'
              end,
            }
          end, {
            buffer = bufnr,
            desc = 'Format with clang-format',
          })
        end
      end,
    }
  end,
}
