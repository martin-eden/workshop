-- Graphviz language grammar

--[[
  Author: Martin Eden
  Last mod.: 2026-12-04
]]

local handy = request('!.mechs.processor.handy')
local opt = handy.opt
local rep = handy.rep
local cho = handy.cho
local list = handy.list

local tokens_accessor = request('tokens_accessor')

local id = { name = 'id', tokens_accessor.is_word }

local kw
do
  -- Some internals-touching stuff to match keywords case-insensitive
  local str_lower = string.lower
  kw =
    function(keyword)
      return
        function(input)
          local pos = input:get_position()
          local token = input:get_sequence()[pos]
          if
            token and
            (token.type == 'word') and
            (str_lower(token[1]) == keyword)
          then
            input:set_position(pos + 1)
            return true
          end
        end
    end
end

local attr_assignment = { name = 'attr_assignment', id, '=', id }

local attr_list =
  {
    name = 'attr_list',
    rep('[', opt(rep(attr_assignment, opt(cho(',', ';')))), ']'),
  }

local attr_stmt =
  {
    name = 'attr_stmt',
    cho(kw('graph'), kw('node'), kw('edge')),
    attr_list,
  }

local graph_shell =
  { '{', '>statements', '}' }

local node =
  cho(
    { name = 'subgraph', opt(kw('subgraph'), opt(id)), graph_shell },
    { name = 'node', id, opt({ ':', id, opt(':', id) }) }
  )

local chain =
  {
    name = 'chain',
    list(node, cho('->', '--')),
    opt(attr_list),
  }

local statements
do
  local statement = cho(attr_assignment, attr_stmt, chain)
  statements =
    {
      name = 'statements',
      inner_name = 'statements',
      opt(rep(statement, opt(';'))),
    }
end

local grammar =
  {
    name = 'graph',
    opt(kw('strict')),
    { name = 'graph_type', cho(kw('graph'), kw('digraph')) },
    opt(id),
    graph_shell,
  }

do
  local link = request('!.mechs.processor.link')
  link(grammar, { statements = statements })
end

do
  local optimize = request('!.mechs.processor.optimize')
  optimize(grammar)
end

-- Export:
return grammar

--[[
  2026 # # #
]]
