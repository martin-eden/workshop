-- Parse stream with Graphviz .dot code

--[[
  Author: Martin Eden
  Last mod.: 2026-12-08
]]

local separate_keywords
do
  --[[
    Give list of records of "syntel" or "word" separate keywords,
    lowercase them and produce list of "syntel" or "word" or "keyword".
  ]]
  local is_keyword = request('syntax.tokens.is_keyword')
  local str_lower = string.lower
  local add_to_list = request('!.concepts.list.add_item')
  separate_keywords =
    function(tokens)
      local result = { }
      for _, in_rec in ipairs(tokens) do
        local in_value = in_rec[1]
        if is_keyword(in_value) then
          add_to_list(result, { type = 'keyword', str_lower(in_value) })
        else
          add_to_list(result, { type = in_rec.type, in_value })
        end
      end
      return result
    end
end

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

local tokens_syntax = request('syntax.tokens')
local tokens_accessor = request('syntax.tokens_accessor')
local syntax = request('syntax.lang')

return
  function(input)
    local tokens = parse_syntax(input, tokens_syntax)
    if not tokens then return end
    tokens = separate_keywords(tokens)
    local input_tokens = tokens_accessor.create(tokens)
    return parse_syntax(input_tokens, syntax)
  end

--[[
  2026-12-02
  2026-12-08
]]
