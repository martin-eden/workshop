-- Compile Graphviz AST

--[[
  Author: Martin Eden
  Last mod.: 2026-12-06
]]

local add_to_list = request('!.concepts.list.add_item')

local type_handlers =
  {
    ['id'] =
      function(node, result)
        add_to_list(result, node[1])
      end,
  }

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

local str_lower = string.lower

local traverse = request('!.mechs.graph.dfs')

local t2s = request('!.concepts.format_tree')
local t2s = request('!.convert.table_to_str')

return
  function(ast)
    print(t2s(ast))
    local result = { }

    local at_visit =
      function(node)
        local node_type = node.type
        if not node_type then return end

        local handler
        if (node_type == 'token') then
          add_to_list(result, node[1])
        elseif (node_type == 'keyword') then
          add_to_list(result, str_lower(node[1]))
        else
          handler = type_handlers[node_type]
        end
        if not handler then return end

        handler(node, result)
      end

    local at_exit = function(node) end

    stack = { }

    traverse(
      ast, { handle_discovery = at_visit, handle_leave = at_exit }
    )

    return t2s(result)
  end

--[[
  2026-12-05
  2026-12-06
]]
