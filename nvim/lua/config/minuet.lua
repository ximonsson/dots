-- Minuet AI configuration
-- Migrated from init.lua

require('minuet').setup{
  virtualtext = {
    auto_trigger_ft = {},
    keymap = {
      -- accept whole completion
      accept = '<C-m>',
      -- accept one line
      accept_line = '<A-a>',
      -- accept n lines (prompts for number)
      -- e.g. "A-z 2 CR" will accept 2 lines
      accept_n_lines = '<A-z>',
      -- Cycle to prev completion item, or manually invoke completion
      prev = '<C-k>',
      -- Cycle to next completion item, or manually invoke completion
      next = '<A-]>',
      dismiss = '<A-e>',
    },
  },
  provider_options = {
    openai_compatible = {
      name = 'llama.cpp',
      -- llama-server ignores this unless started with --alias
      model = 'qwen2.5-coder-7b-instruct',
      end_point = 'http://localhost:8080/v1/chat/completions',
      api_key = function () return 'llama' end,
      stream = true,
      optional = {
        max_tokens = 256,
        temperature = 0,
      },
      system = {
        -- Written by the pi "hold-my-beer" skill, read fresh on each completion.
        guidelines = function ()
          local f = io.open(vim.fn.getcwd() .. '/.pi/completion-context.md', 'r')
          if not f then return '' end
          local content = f:read('*a')
          f:close()
          return '# Session context\n' .. content
        end,
      },
    },
  },
  provider = 'openai_compatible',
}
