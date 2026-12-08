-- Format strings tree to wrapped text

--[[
  Author: Martin Eden
  Last mod.: 2026-12-08
]]

--[[
  Contract

    Group is list. Item is string or group.

    String item tried to be rendered two ways:

      * current_line space item
      * current_line newline
        item

    Group item tried to be rendered three ways:

      * current_line space [ starter space ] render(item) [ space ender ]
      * current_line newline
        [ starter space ] render(item) [ space ender ]
      * current_line newline
        [ starter ] newline
        space space render(item) newline
        [ ender ]

    Fallback is the last way.
]]

--[[
  Input

    1 [t] -- strings tree
      starter [?s] -- group opener
      ender [?s] -- group ender
    2 [?t] -- options
      margin [?i] -- max line width
]]

local separator = ' '

local margin

local try =
  function(render_fn, item, printer)
    local trial = printer:seed()
    render_fn(item, trial)
    if (trial:get_width() > margin) then return end
    printer:graft(trial)
    return true
  end

local render_string =
  function(str, printer)
    if not str then return end
    if not printer:on_clean_line() then
      printer:add_to_curline(separator)
    end
    printer:add_to_curline(str)
  end

local render_shell_oneline
do
  local render_ghost_oneline =
    function(list, printer)
      for _, item in ipairs(list) do
        if is_string(item) then
          render_string(item, printer)
        elseif is_table(item) then
          render_shell_oneline(item, printer)
        end
      end
    end
  render_shell_oneline =
    function(list, printer)
      local prefix = list.starter
      local postfix = list.ender
      local has_bounds = prefix and postfix
      if has_bounds then
        render_string(prefix, printer)
      end
      render_ghost_oneline(list, printer)
      if has_bounds then
        render_string(postfix, printer)
      end
    end
end

local render_ghost_variative
do
  local render_shell_multiliine =
    function(list, printer)
      local prefix = list.starter
      local postfix = list.ender
      local has_bounds = prefix and postfix
      if has_bounds then
        render_string(prefix, printer)
        printer:inc_indent()
      end
      printer:request_clean_line()
      render_ghost_variative(list, printer)
      printer:request_clean_line()
      if has_bounds then
        printer:dec_indent()
        render_string(postfix, printer)
        printer:request_clean_line()
      end
    end

  render_ghost_variative =
    function(list, printer)
      for _, item in ipairs(list) do
        if is_string(item) then
          if not try(render_string, item, printer) then
            printer:request_clean_line()
            render_string(item, printer)
          end
        elseif is_table(item) then
          if not try(render_shell_oneline, item, printer) then
            printer:request_clean_line()
            if not try(render_shell_oneline, item, printer) then
              render_shell_multiliine(item, printer)
            end
          end
        end
      end
    end
end

local default_margin = 64
local text_block = request('!.concepts.text_block')

return
  function(tree, options)
    options = options or { }
    margin = options.margin or default_margin
    local printer = text_block.create('  ')

    render_ghost_variative(tree, printer)

    printer:request_clean_line()

    return printer:get_text()
  end

--[[
  2026-11-06
  2026-11-09
  2026-12-08
]]
