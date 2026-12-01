-- Parse string as Graphviz

--[[
  Author: Martin Eden
  Last mod.: 2026-12-02
]]

local string_input_stream = request('!.concepts.streams.seekable.input.string')
local graphviz_parse = request('!.concepts.codec_graphviz.parse')

return
  function(str)
    return graphviz_parse(string_input_stream.create(str))
  end

--[[
  2026-12-02
]]
