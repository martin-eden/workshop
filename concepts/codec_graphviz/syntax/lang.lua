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
        {
          name = 'kw_' .. keyword,
          [1] =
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
            end,
        }
    end
end

local tok =
  function(syntel)
    return { name = 'tok_' .. syntel, syntel }
  end

local graph_shell =
  {
    name = 'graph_shell',
    tok('{'),
    opt(rep('>statement')),
    tok('}'),
  }

local node =
  cho(
    { opt(kw('subgraph'), opt(id)), graph_shell },
    { id, opt({ tok(':'), id, opt(tok(':'), id) }) }
  )

local attr_assignment = { name = 'attr_assignment', id, tok('='), id }

local attr_shell =
  {
    name = 'attr_shell',
    rep(
      tok('['),
      opt(rep(attr_assignment, opt(cho(tok(','), tok(';'))))),
      tok(']')
    ),
  }

local chain =
  {
    list(node, cho(tok('->'), tok('--'))),
    opt(attr_shell),
  }

local attr_stmt =
  {
    cho(kw('graph'), kw('node'), kw('edge')),
    attr_shell,
  }

local statement =
  {
    name = 'statement',
    inner_name = 'statement',
    cho(attr_assignment, attr_stmt, chain),
    opt(tok(';')),
  }

local grammar =
  {
    opt(kw('strict')),
    { name = 'graph_type', cho(kw('graph'), kw('digraph')) },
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
