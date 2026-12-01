-- Delimiters grammar (whitespace and comments)

--[[
  Author: Martin Eden
  Last mod.: 2026-12-03
]]

--[[
  Graphviz comments:

    Line comments: ( // # )
    Block comments: ( ( /* */ ) )
]]

local match_regexp = request('!.mechs.parser.handy').match_regexp
local handy = request('!.mechs.processor.handy')
local cho = handy.cho
local opt_rep = handy.opt_rep

local space = match_regexp('[ \t\n\r]+')

local comment =
  cho(
    match_regexp('//[^\n\r]*'),
    match_regexp('#[^\n\r]*'),
    match_regexp('/%*.-%*/')
  )

return opt_rep(cho(space, comment))

--[[
  2026-12-01
]]
