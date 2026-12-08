-- Compile Graphviz AST

--[[
  Author: Martin Eden
  Last mod.: 2026-12-08
]]

local stack = { }

local stack_add =
  function(node)
    stack[#stack + 1] = node
  end

local stack_get =
  function()
    return stack[#stack]
  end

local stack_remove =
  function()
    stack[#stack] = nil
  end

local group_types
do
  group_types =
    {
      'statement',
      'attr_assignment',
      'attr_shells',
      'graph_shell',
      'chain',
      'node_subgraph',
      'node_id',
    }
  local map_values = request('!.table.map_values')
  group_types = map_values(group_types)
end

local add_to_list = request('!.concepts.list.add_item')

local result = { }

local group_start =
  function()
    stack_add(result)
    result = { }
  end

local group_end =
  function()
    local inner_result = result
    result = stack_get()
    stack_remove()
    add_to_list(result, inner_result)
  end

local str_lower = string.lower

local traverse = request('!.mechs.graph.dfs')

local t2s = request('!.convert.table_to_str')
local format_list = request('!.concepts.format_list')
local format_tree = request('!.concepts.format_tree')

return
  function(ast)
    print(t2s(ast))

    local at_visit =
      function(node)
        local node_type = node.type
        if not node_type then return end

        if (node_type == 'keyword') then
          add_to_list(result, str_lower(node[1]))
          return
        end

        if group_types[node_type] then
          group_start()
          if (node_type == 'graph_shell') then
            result.starter = '{'
          elseif (node_type == 'attr_shells') then
            result.starter = '['
          end
        else
          if (#node == 1) and is_string(node[1]) then
            add_to_list(result, node[1])
          end
        end
      end

    local at_exit
    do
      local tbl_insert = table.insert
      at_exit =
        function(node)
          local node_type = node.type
          if not node_type then return end
          if not group_types[node_type] then return end

          if (node_type == 'statement') then
            add_to_list(result, ';')
          elseif (node_type == 'attr_assignment') then
            tbl_insert(result, 2, '=')
            add_to_list(result, ',')
          elseif (node_type == 'chain') then
            for i = #result, 2, -1 do
              tbl_insert(result, i, '->')
            end
          elseif (node_type == 'node_id') then
            for i = #result, 2, -1 do
              tbl_insert(result, i, ':')
            end
          elseif (node_type == 'graph_shell') then
            result.ender = '}'
          elseif (node_type == 'attr_shells') then
            result.ender = ']'
          end
          group_end()
        end
    end

    stack = { }
    result = { }

    traverse(
      ast, { handle_discovery = at_visit, handle_leave = at_exit }
    )

    print(t2s(result))

    --[[
    return
      format_list(
        result,
        {
          margin = 20,
          openers = { '{', '[' },
          enders = { '}', ']' },
          separators = { ';', ',', '=' },
        }
      )
    --]]
    return format_tree(result, { margin = 30 })
  end

--[[
  2026-12-05
  2026-12-06
]]
