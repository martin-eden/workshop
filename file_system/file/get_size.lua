-- Return file size in bytes

--[[
  Author: Martin Eden
  Last mod.: 2026-12-16
]]

local open_file = request('open')

return
  function(file_name)
    local result
    do
      local file = open_file(file_name, 'rb')
      result = file:seek('end')
      file:close()
    end
    return result
  end

--[[
  2016
  2017
  2026 #
]]
