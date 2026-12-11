-- Format strings tree to wrapped text

--[[
  Author: Martin Eden
  Last mod.: 2026-12-11
]]

--[[
  Input

    1 [t] -- strings tree
      options [?t] -- formatting settinng for this list
        starter [?s] -- group opener
        ender [?s] -- group ender
        separator [?t] -- items separator
          str [s] -- separator string
          glue [b] -- add to last string without adding space?
          may_hang [b] -- may be present after last item?
        do_not_wrap [b] -- don't wrap, expand
      0+ [s/t] -- item
    2 [?t] -- options
      margin [?i] -- max line width
]]

--[[
  Contract

    It's hard to write readably in generic form. We'll use examples.

    We assume "(" as starter, ")" as ender,
    ( str:"," glue:true may_hang:true ) as separator.

    Next are formatted text transitions by decreasing margin length.

    * a, ( a, ( a, a ), a ), a
    * a,
      ( a, ( a, a ), a ),
      a,
    * a,
      (
        a, ( a, a ), a
      ),
      a,
    * a,
      (
        a,
        ( a, a ),
        a,
      ),
      a,
    * a,
      (
        a,
        (
          a, a,
        ),
        a,
      ),
      a,
    * a,
      (
        a,
        (
          a,
          a,
        ),
        a,
      ),
      a,
]]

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
      printer:add_to_curline(' ')
    end
    printer:add_to_curline(str)
  end

local render_ghost_oneline
local render_shell_oneline
do
  render_ghost_oneline =
    function(item, printer)
      if is_string(item) then
        render_string(item, printer)
      elseif is_table(item) then
        render_shell_oneline(item, printer)
      end
    end

  render_shell_oneline =
    function(list, printer)
      local prefix = list.options and list.options.starter
      local postfix = list.options and list.options.ender
      local has_bounds = prefix and postfix
      local sep_str
      local glue_sep
      do
        local separator = list.options and list.options.separator
        sep_str = separator and separator.str
        glue_sep = separator and separator.glue
      end

      if has_bounds then
        render_string(prefix, printer)
      end
      for idx, item in ipairs(list) do
        if (idx > 1) and sep_str then
          if not glue_sep then
            printer:add_to_textline(' ')
          end
          printer:add_to_textline(sep_str)
        end
        render_ghost_oneline(item, printer)
      end
      if has_bounds then
        render_string(postfix, printer)
      end
    end
end

local render_ghost_variative
local render_shell_variative
do
  render_ghost_variative =
    function(item, printer)
      if is_string(item) then
        if not try(render_ghost_oneline, item, printer) then
          printer:request_clean_line()
          render_ghost_oneline(item, printer)
        end
      elseif is_table(item) then
        if not try(render_shell_oneline, item, printer) then
          printer:request_clean_line()
          if not try(render_shell_oneline, item, printer) then
            render_shell_variative(item, printer)
            printer:request_clean_line()
          end
        end
      end
    end

  render_shell_variative =
    function(list, printer)
      local prefix = list.options and list.options.starter
      local postfix = list.options and list.options.ender
      local has_bounds = prefix and postfix
      local do_not_wrap = list.options and list.options.do_not_wrap
      local sep_str
      local glue_sep
      local sep_may_hang
      do
        local separator = list.options and list.options.separator
        if separator then
          sep_str = separator.str
          glue_sep = separator.glue
          sep_may_hang = separator.may_hang and has_bounds
        end
      end

      if has_bounds then
        printer:request_clean_line()
        render_string(prefix, printer)
        printer:inc_indent()
      end
      printer:request_clean_line()
      for idx, item in ipairs(list) do
        if do_not_wrap then
          printer:request_clean_line()
        end
        if (idx == 2) and not has_bounds then
          printer:inc_indent()
        end
        render_ghost_variative(item, printer)
        if sep_str then
          if (idx < #list) or sep_may_hang then
            if not glue_sep then
              printer:add_to_textline(' ')
            end
            printer:add_to_textline(sep_str)
          end
        end
      end
      if not has_bounds and (#list > 1) then
        printer:dec_indent()
      end
      if has_bounds then
        printer:dec_indent()
        printer:request_clean_line()
        render_string(postfix, printer)
        printer:request_clean_line()
      end
    end
end

local default_margin = 64
local text_block = request('!.concepts.text_block')

return
  function(tree, options)
    margin = options and options.margin or default_margin
    local printer = text_block.create('  ')

    render_ghost_variative(tree, printer)

    printer:request_clean_line()

    return printer:get_text()
  end

--[[
  2026 # # # # #
]]
