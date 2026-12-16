-- Return list of file names in given directory and subdirectories

--[[
  Author: Martin Eden
  Last mod.: 2026-12-16
]]

local add_separator = request('!.concepts.path_name.add_separator')
local get_files = request('get_files_list')
local normalize = request('!.concepts.path_name.normalize')
local add_to_list = request('!.concepts.list.add_item')
local get_dirs = request('get_directories_list')

local retrieve
retrieve =
  function(base_dir, result)
    base_dir = add_separator(base_dir)

    local files = get_files(base_dir)
    for _, file_name in ipairs(files) do
      add_to_list(result, normalize(base_dir .. file_name))
    end

    local dirs = get_dirs(base_dir)
    for _, dir_name in ipairs(dirs) do
      retrieve(normalize(base_dir .. dir_name), result)
    end
  end

return
  function(base_dir)
    local result = { }
    retrieve(normalize(base_dir), result)
    return result
  end

--[[
  2026-09-23
]]
