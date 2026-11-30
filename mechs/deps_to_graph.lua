-- Save dependecies from [observe_modules] to .dot format

--[[
  Author: Martin Eden
  Last mod.: 2026-11-30
]]

-- Experimental module

--[[
  [observe_modules] returns dependencies as second argument
  in table like

    { ['a.b'] = { ['c.d'] = true, ['e'] = true } ... }

  We want to convert it to graph in format like this:

    {
      [1] = { [1] = 'a.b', [2] = 'c.d', [3] = 'e' ... },
      [2] = { [1] = { 2, 3 } ... },
    }
]]

local add_to_list = request('!.concepts.list.add_item')
local tbl_sort = table.sort
local invert = request('!.table.invert')

return
  function(deps)
    local labels = { }
    do
      local used_labels = { }

      local add_label =
        function(label)
          if used_labels[label] then return end
          add_to_list(labels, label)
          used_labels[label] = true
        end

      for src_module, module_deps in pairs(deps) do
        add_label(src_module)
        for dest_module in pairs(module_deps) do
          add_label(dest_module)
        end
      end

      tbl_sort(labels)
    end

    local id_from_label = invert(labels)

    local links = { }
    do
      for src_module, module_deps in pairs(deps) do
        local node_links = { }
        for dest_module in pairs(module_deps) do
          add_to_list(node_links, id_from_label[dest_module])
        end
        links[id_from_label[src_module]] = node_links
      end
    end

    return { labels, links }
  end

--[[
  2026 # #
]]
