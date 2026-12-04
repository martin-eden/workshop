-- Serialize Graphviz AST

--[[
  Author: Martin Eden
  Last mod.: 2026-12-05
]]

local compile = request('!.concepts.codec_graphviz.compile')

return
  function(ast)
    return compile(ast)
  end

--[[
  2026-12-05
]]
