-- Merge graph attributes into one "graph []" attribute statement

--[[
  Author: Martin Eden
  Last mod.: 2026-12-17
]]

local add_to_list = request('!.concepts.list.add_item')
local tbl_remove = table.remove
local tbl_insert = table.insert

local merge_graph_attrs
merge_graph_attrs =
  function(node)
    if not is_table(node) then return end
    for _, subnode in ipairs(node) do
      merge_graph_attrs(subnode)
    end
    local node_type = node.type
    if (node_type ~= 'graph_shell') then return end

    local graph_attrs_ghost = { type = 'attr_shell' }
    local graph_attrs_shell =
      {
        type = 'statement',
        [1] =
          {
            type = 'keyword',
            [1] = 'graph',
          },
        [2] = graph_attrs_ghost,
      }
    local statement_idx

    -- Match for "a = b"
    statement_idx = 1
    while true do
      if (statement_idx > #node) then break end
      local statement = node[statement_idx]
      local substatement = statement[1]
      if (substatement.type == 'attr_assignment') then
        add_to_list(graph_attrs_ghost, substatement)
        tbl_remove(node, statement_idx)
      else
        statement_idx = statement_idx + 1
      end
    end

    -- Match for "graph [a = b]"
    statement_idx = 1
    while true do
      if (statement_idx > #node) then break end
      local statement = node[statement_idx]
      local substatement = statement[1]
      if
        (substatement.type == 'keyword') and
        (substatement[1] == 'graph')
      then
        for _, attr_assignment in ipairs(statement[2]) do
          add_to_list(graph_attrs_ghost, attr_assignment)
        end
        tbl_remove(node, statement_idx)
      else
        statement_idx = statement_idx + 1
      end
    end

    if (#graph_attrs_ghost >= 1) then
      tbl_insert(node, 1, graph_attrs_shell)
    end
  end

-- Export:
return merge_graph_attrs

--[[
  2026-12-17
]]
