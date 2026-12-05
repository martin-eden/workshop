-- Compile Graphviz AST

--[[
  Author: Martin Eden
  Last mod.: 2026-12-06
]]

local is_token
local is_keyword
do
  local starts_with = request('!.string.starts_with')
  is_token =
    function(node_type)
      return starts_with(node_type, 'tok_')
    end
  is_keyword =
    function(node_type)
      return starts_with(node_type, 'kw_')
    end
end

local add_to_list = request('!.concepts.list.add_item')

local handle_token =
  function(node, result)
    add_to_list(result, node[1])
  end

local handle_keyword
do
  local str_lower = string.lower
  handle_keyword =
    function(node, result)
      add_to_list(result, str_lower(node[1]))
    end
end

local type_handlers =
  {
    ['id'] =
      function(node, result)
        add_to_list(result, node[1])
      end,
  }

local traverse = request('!.mechs.graph.dfs')

local t2s = request('!.concepts.format_tree')
-- local t2s = request('!.convert.table_to_str')

return
  function(ast)
    print(t2s(ast))
    local result = { }

    local at_visit =
      function(node)
        local node_type = node.type
        if not node_type then return end

        local handler
        if is_token(node_type) then
          handler = handle_token
        elseif is_keyword(node_type) then
          handler = handle_keyword
        else
          handler = type_handlers[node_type]
        end
        if not handler then return end

        handler(node, result)
      end

    local at_exit = function(node) end

    traverse(
      ast, { handle_discovery = at_visit, handle_leave = at_exit }
    )

    return t2s(result)
  end

--[[
  2026-12-05
  2026-12-06
]]
