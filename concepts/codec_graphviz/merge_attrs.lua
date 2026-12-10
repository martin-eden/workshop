-- Merge attributes lists

--[[
  Author: Martin Eden
  Last mod.: 2026-12-10
]]

-- Implementation changes input table

local add_to_list = request('!.concepts.list.add_item')
local tbl_remove = table.remove
local tbl_insert = table.insert

local process
process =
  function(node)
    if (node.type == 'statement') then
      local attrs
      local first_attr_idx
      for idx, subnode in ipairs(node) do
        if (subnode.type == 'attr_shell') then
          first_attr_idx = idx
          break
        end
      end
      if first_attr_idx then
        attrs = { type = 'attr_shell' }
        local idx = first_attr_idx
        while true do
          local subnode = node[idx]
          if not subnode then break end
          if (subnode.type ~= 'attr_shell') then break end
          for _, subvalue in ipairs(subnode) do
            add_to_list(attrs, subvalue)
          end
          tbl_remove(node, idx)
        end
        tbl_insert(node, first_attr_idx, attrs)
      end
    end
    for _, subnode in ipairs(node) do
      process(subnode)
    end
  end

return
  function(ast)
    process(ast)
  end

--[[
  2026-12-10
]]
