-- Typed tokens input stream accessor

--[[
  Author: Martin Eden
  Last mod.: 2026-12-03
]]

--[[
  Here we're extending interface by adding method is_word()

  Technically all tokens are classified as "syntel" or "word".
  Syntel is punctuation. Word is keyword or name.

  Syntax tree compares syntels with literal values. So no generic
  function for them.

  is_word() is used in syntax tree as function reference.
]]

local is_word =
  function(me)
    return me:match_type('word')
  end

local interface
local create
do
  local typed_strings_class =
    request('!.concepts.streams.seekable.input.typed_strings')
  local merge = request('!.table.merge')
  local attach_methods = request('!.table.attach_methods')
  create =
    function(tokens)
      local me = typed_strings_class.create(tokens)
      local base_interface = getmetatable(me).__index
      merge(interface, base_interface)
      attach_methods(me, interface)
      return me
    end
end

interface =
  {
    create = create,
    is_word = is_word,
  }

return interface

--[[
  2026-12-03
]]
