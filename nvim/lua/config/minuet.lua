-- Minuet AI configuration
-- Migrated from init.lua

local fim_defaults = require('minuet.config').default_fim_template

local function read_brief()
  local f = io.open(vim.fn.getcwd() .. '/.tmp/hold-my-beer.md', 'r')
  if not f then return '' end
  local content = f:read('*a')
  f:close()
  return content
end

-- Minuet has no generic comment helper, so wrap each line in vim's commentstring.
local function as_comments(text)
  if text == '' then return '' end
  local cs = vim.bo.commentstring
  if cs == nil or cs == '' then cs = '# %s' end
  local out = text:gsub('[^\n]+', function (line)
    return cs:gsub('%%s', function () return line end)
  end)
  return out .. '\n'
end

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
          local brief = read_brief()
          if brief == '' then return '' end
          return '# Session context\n' .. brief
        end,
      },
    },
    openai_fim_compatible = {
      name = 'llama.cpp-base',
      end_point = 'http://localhost:8080/v1/completions',
      model = 'Qwen2.5-Coder-1.5B.Q2_K',
      api_key = function () return 'llama' end,
      stream = true,
      optional = {
        max_tokens = 256,
        temperature = 0,
      },
      template = {
        prompt = function (before, after, opts)
          return '<|fim_prefix|>' .. as_comments(read_brief())
            .. fim_defaults.prompt(before, after, opts)
            .. '<|fim_suffix|>' .. fim_defaults.suffix(before, after, opts)
            .. '<|fim_middle|>'
        end,
        suffix = false, -- llama.cpp needs the FIM tokens inline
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

require('minuet.modelcard').models.openai_fim_compatible['llama.cpp-base'] = {
  'Qwen2.5-Coder-0.5B.Q2_K',
  'Qwen2.5-Coder-1.5B.Q2_K',
  'Qwen2.5-Coder-3B.Q2_K',
  'codegemma-2b-Q2_K',
}
