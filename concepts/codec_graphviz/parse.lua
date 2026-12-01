-- Parse stream with Graphviz .dot code

--[[
  Author: Martin Eden
  Last mod.: 2026-12-03
]]

local tokens_syntax = request('syntax.tokens')
local tokens_accessor = request('syntax.tokens_accessor')
local syntax = request('syntax.lang')

local parse_syntax
do
  local really_parse_syntax = request('!.mechs.parser.parse')
  parse_syntax =
    function(input, syntax)
      local is_ok, result = really_parse_syntax(input, syntax)
      if not is_ok then return end
      return result
    end
end

return
  function(input)
    local tokens = parse_syntax(input, tokens_syntax)
    if not tokens then return end
    local input_tokens = tokens_accessor.create(tokens)
    return parse_syntax(input_tokens, syntax)
  end

--[[
  2026-12-02
]]
