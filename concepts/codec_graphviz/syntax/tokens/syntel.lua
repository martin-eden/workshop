-- Syntax elements grammar (punctuation)

--[[
  Author: Martin Eden
  Last mod.: 2026-12-03
]]

local charset = request('!.lua.regexp.charset')
local match_regexp = request('!.mechs.parser.handy').match_regexp
local cho = request('!.mechs.processor.handy').cho

return
  cho(
    '->',
    '--',
    match_regexp(charset({ '{', '}', '[', ']', ';', '=', ',', ':' }))
  )

--[[
  2026-12-02
  2026-12-03
]]
