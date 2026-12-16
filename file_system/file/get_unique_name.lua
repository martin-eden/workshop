-- Generate file name that does not exist

--[[
  Author: Martin Eden
  Last mod.: 2026-12-16
]]

--[[
  Contract

  Returns pathname for file in current directory that does not exist.
  On fail: returns nil.
]]

local random = math.random
local str_format = string.format
local file_exists = request('exists')
local max_num_tries = 10

return
  function()
    local result
    local num_tries = 0
    while true do
      result = str_format('%03d.tmp', random(999))
      num_tries = num_tries + 1
      if not file_exists(result) then break end
      if (num_tries > max_num_tries) then return end
    end
    return result
  end

--[[
  Why not "return os.tmpname()" ?

  Pathname from os.tmpname() is in /tmp. Which is in memory.
  So it does not solve case when data structure occupies 80% of RAM
  and raw file data is 40% of RAM.
]]

--[[
  2017
  2026-12-16
]]
