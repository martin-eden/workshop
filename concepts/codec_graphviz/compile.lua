-- Compile Graphviz AST

--[[
  Author: Martin Eden
  Last mod.: 2026-12-05
]]

local add_to_list = request('!.concepts.list.add_item')

local str_lower = string.lower

local handlers_before =
  {
    ['graph_type'] =
      function(node, result)
        add_to_list(result, str_lower(node[1]))
      end,
    ['subgraph'] =
      function(node, result)
        add_to_list(result, 'subgraph')
      end,
    ['id'] =
      function(node, result)
        add_to_list(result, node[1])
      end,
    ['graph'] =
      function(node, result)
        add_to_list(result, '{')
      end,
    ['subgraph'] =
      function(node, result)
        add_to_list(result, 'subgraph')
        add_to_list(result, '{')
      end,
  }

local handlers_after =
  {
    ['graph'] =
      function(node, result)
        add_to_list(result, '}')
      end,
    ['subgraph'] =
      function(node, result)
        add_to_list(result, '}')
      end,
  }

local traverse = request('!.mechs.graph.dfs')

local t2s = request('!.concepts.format_tree')

return
  function(ast)
    print(t2s(ast))
    local result

    local before =
      function(node)
        local handler = handlers_before[node.type]
        if not handler then return end
        handler(node, result)
      end

    local after =
      function(node)
        local handler = handlers_after[node.type]
        if not handler then return end
        handler(node, result)
      end

    result = { }

    traverse(ast, { handle_discovery = before, handle_leave = after })

    return t2s(result)
  end

--[[
  2026-12-05
]]
