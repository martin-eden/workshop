-- Format list of tokens as tree

--[[
  Author: Martin Eden
  Last mod.: 2026-12-07
]]

local is_group_start
local is_group_end
local is_group_sep
local margin

local render_variative
do
  local render_oneline
  local render_multiline
  do
    local render =
      function(str, printer)
        if not printer:on_clean_line() then
          printer:add_to_curline(' ')
        end
        printer:add_to_curline(str)
      end

    render_oneline =
      function(list, start_idx, printer)
        local idx = start_idx
        while true do
          if (idx > #list) then break end
          local item = list[idx]
          if is_group_start[item] then
            render(item, printer)
            idx = render_oneline(list, idx + 1, printer)
            idx = idx + 1
          elseif is_group_end[item] then
            render(item, printer)
            return idx
          else
            render(item, printer)
            idx = idx + 1
          end
        end
      end

    render_multiline =
      function(list, start_idx, printer)
        local idx = start_idx
        while true do
          if (idx > #list) then break end
          local item = list[idx]
          printer:request_clean_line()
          if is_group_start[item] then
            render(item, printer)
            printer:inc_indent()
            idx = render_variative(list, idx + 1, printer)
            printer:dec_indent()
            idx = idx + 1
          elseif is_group_end[item] then
            printer:dec_indent()
            render(item, printer)
            printer:inc_indent()
            return idx
          elseif is_group_sep[item] then
            printer:dec_indent()
            render(item, printer)
            printer:inc_indent()
            idx = idx + 1
          else
            render(item, printer)
            idx = idx + 1
          end
        end
      end
  end

  local try =
    function(render_fn, item, start_idx, printer)
      local trial = printer:seed()
      local end_idx = render_fn(item, start_idx, trial)
      if (trial:get_width() > margin) then return end
      printer:graft(trial)
      return true, end_idx
    end

  render_variative =
    function(list, start_idx, printer)
      local is_ok, end_idx = try(render_oneline, list, start_idx, printer)
      if is_ok then return end_idx end
      return render_multiline(list, start_idx, printer)
    end
end

local map_values = request('!.table.map_values')
local default_margin = 64
local text_block = request('!.concepts.text_block')

return
  function(list, options)
    options = options or { }
    margin = options.margin or default_margin
    local openers = options.openers or { }
    is_group_start = map_values(openers)
    local enders = options.enders or { }
    is_group_end = map_values(enders)
    local separators = options.separators or { }
    is_group_sep = map_values(separators)
    local printer = text_block.create('  ')

    render_variative(list, 1, printer)

    printer:request_clean_line()

    return printer:get_text()
  end

--[[
  2026-12-06
  2026-12-07
]]
