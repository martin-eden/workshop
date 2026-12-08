-- Graphviz language grammar

--[[
  Author: Martin Eden
  Last mod.: 2026-12-08
]]

local handy = request('!.mechs.processor.handy')
local opt = handy.opt
local rep = handy.rep
local cho = handy.cho
local list = handy.list

local tokens_accessor = request('tokens_accessor')

local id = { name = 'id', tokens_accessor.is_word }

local kw =
  function(keyword)
    return { name = 'keyword', keyword }
  end

local graph_shell =
  {
    name = 'graph_shell',
    '{',
    opt(rep('>statement')),
    '}',
   }

local node =
  cho(
    { name = 'node_subgraph', opt(kw('subgraph'), opt(id)), graph_shell },
    { name = 'node_id', id, opt({ ':', id, opt(':', id) }) }
  )

local attr_assignment = { name = 'attr_assignment', id, '=', id }

local attr_shells =
  {
    name = 'attr_shells',
    rep(
      '[',
      opt(rep(attr_assignment, opt(cho(',', ';')))),
      ']'
    ),
  }

local chain =
  {
    { name = 'chain', list(node, cho('->', '--')), },
    opt(attr_shells),
  }

local statement =
  {
    name = 'statement',
    inner_name = 'statement',
    cho(
      attr_assignment,
      { cho(kw('graph'), kw('node'), kw('edge')), attr_shells },
      chain
    ),
    opt(';'),
  }

local grammar =
  {
    name = 'graphviz',
    opt(kw('strict')),
    cho(kw('graph'), kw('digraph')),
    opt(id),
    graph_shell,
  }

do
  local link = request('!.mechs.processor.link')
  link(grammar, { statement = statement })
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
