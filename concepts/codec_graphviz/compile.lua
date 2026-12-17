-- Compile Graphviz AST

--[[
  Author: Martin Eden
  Last mod.: 2026-12-17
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
      'attr_shell',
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

-- local t2s = request('!.convert.table_to_str')
local merge_attrs = request('merge_attrs')
local merge_graph_attrs = request('merge_graph_attrs')
local format_settings =
  {
    ['graph_shell'] =
      {
        starter = '{',
        ender = '}',
        separator = { str = ';', glue = true, may_hang = true },
        do_not_wrap = true,
      },
    ['attr_shell'] =
      {
        starter = '[',
        ender = ']',
        separator = { str = ',', glue = true, may_hang = true },
        do_not_wrap = true,
      },
    ['chain'] =
      { separator = { str = '->', glue = false, may_hang = false } },
    ['node_id'] =
      { separator = { str = ':', glue = false, may_hang = false } },
    ['attr_assignment'] =
      { separator = { str = '=', glue = false, may_hang = false } },
  }
local traverse = request('!.mechs.graph.dfs')
local format_tree = request('!.concepts.format_tree')

return
  function(ast, margin)
    --[[
      Here we are receiving syntax tree (subtrees have .type) and
      creating another tree for format_tree() (subtrees contain
      what needs to be indented).

      Graphviz allows you to define attributes as separate lists:
      "[a1 = v1] [a2 = v2]". We want to merge it to one list:
      "[a1 = v1, a2 = v2]".
    ]]

    merge_attrs(ast)
    merge_graph_attrs(ast)

    -- print(t2s(ast))

    local at_visit =
      function(node)
        local node_type = node.type
        if not node_type then return end

        if group_types[node_type] then
          group_start()
          result.options = format_settings[node_type]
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
          group_end()
        end
    end

    stack = { }
    result = { }

    local edge_settings
    do
      local is_directed
      do
        local idx = 1
        if (ast[idx][1] == 'strict') then idx = idx + 1 end
        is_directed = (ast[idx][1] == 'digraph')
      end
      if is_directed then
        edge_str = '->'
      else
        edge_str = '--'
      end
    end
    format_settings['chain'].separator.str = edge_str

    traverse(
      ast, { handle_discovery = at_visit, handle_leave = at_exit }
    )

    -- print(t2s(result))

    return format_tree(result, { margin = margin })
  end

--[[
  2026-12-05
  2026-12-06
]]
