-- Open file for reading

--[[
  Author: Martin Eden
  Last mod.: 2026-12-16
]]

--[[
  On error explodes. Else returns file object.
]]

local open_file = request('open')

return
  function(pathname)
    return open_file(pathname, 'rb')
  end

--[[
  2024 #
  2026 # #
]]
