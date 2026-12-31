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
    codestral = {
      model = 'codestral-latest',
      end_point = "http://localhost:4000/mistral/v1/fim/completions",
      api_key = function () return "xxx" end,
      stream = true,
      --template = {
        --prompt = "See [Prompt Section for default value]",
        --suffix = "See [Prompt Section for default value]",
      --},
      optional = {
        max_tokens = 256,
        stop = { '\n\n' },
        top_p = 1,
        temperature = 0,
      },
    },
    openai_compatible = {
      name = 'llama.cpp',
      -- router picks the GGUF from this field; must match /v1/models
      model = 'qwen2.5-coder-3b-instruct-q2_k',
      end_point = 'http://localhost:8080/v1/chat/completions',
      api_key = function () return 'llama' end,
      stream = true,
      optional = {
        max_tokens = 256,
        temperature = 0,
      },
      system = {
        -- Written by the "hold-my-beer" skill, read fresh on each completion.
        guidelines = function ()
          local f = io.open(vim.fn.getcwd() .. '/.tmp/hold-my-beer.md', 'r')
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

-- Models served by the llama.cpp router, offered by :Minuet change_model.
-- Names must match http://localhost:8080/v1/models exactly.
require('minuet.modelcard').models.openai_compatible['llama.cpp'] = {
  'qwen2.5-coder-0.5b-instruct-q2_k',
  'qwen2.5-coder-1.5b-instruct-q2_k',
  'qwen2.5-coder-3b-instruct-q2_k',
}
