-- Graphviz tokens grammar

--[[
  Author: Martin Eden
  Last mod.: 2026-12-03
]]

local delim = request('tokens.delim')
local syntel = request('tokens.syntel')
local word = request('tokens.word')

local handy = request('!.mechs.processor.handy')
local cho = handy.cho
local opt_rep = handy.opt_rep

return
  {
    delim,
    opt_rep(
      cho(
        { name = 'syntel', syntel },
        { name = 'word', word }
      ),
      delim
    ),
  }

--[[
  2026-12-02
]]
