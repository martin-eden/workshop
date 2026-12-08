-- Check that string is keyword

--[[
  Author: Martin Eden
  Last mod.: 2026-12-08
]]

local is_keyword
do
  local keywords = request('keywords')
  local map_values = request('!.table.map_values')
  is_keyword = map_values(keywords)
end

local str_lower = string.lower

return
  function(str)
    return is_keyword[str_lower(str)]
  end

--[[
  2026-12-08
]]
