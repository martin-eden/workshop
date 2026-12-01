-- Identifier grammar

--[[
  Author: Martin Eden
  Last mod.: 2026-12-03
]]

--[[
  Grammar also matches reserved keywords

  They are separated at later stages.
]]

local handy = request('!.mechs.processor.handy')
local opt = handy.opt
local opt_rep = handy.opt_rep
local cho = handy.cho
local match_regexp = request('!.mechs.parser.handy').match_regexp

local int_10 = match_regexp('%d+')

return
  cho(
    match_regexp('[_A-Za-z\x80-\xff][_A-Za-z\x80-\xff0-9]*'),
    {
      opt('-'),
      cho(
        { '.', int_10 },
        { int_10, opt('.', opt(int_10)) }
      ),
    },
    {
      '"',
      opt_rep(
        cho(
          match_regexp([[[^\"]+]]),
          match_regexp([[\.]])
        )
      ),
      '"',
    },
    match_regexp('%b<>')
  )

--[[
  2026-12-03
]]
