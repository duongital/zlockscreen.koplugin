--[[
    Bottom half of the lockscreen: Calendar display (bottom-right)
--]]

local Font = require("ui/font")
local Blitbuffer = require("ffi/blitbuffer")
local RightContainer = require("ui/widget/container/rightcontainer")
local BottomContainer = require("ui/widget/container/bottomcontainer")
local VerticalGroup = require("ui/widget/verticalgroup")
local TextWidget = require("ui/widget/textwidget")
local VerticalSpan = require("ui/widget/verticalspan")
local HorizontalSpan = require("ui/widget/horizontalspan")
local HorizontalGroup = require("ui/widget/horizontalgroup")

local ScreenBottom = {}

-- Get number of days in a given month
local function getDaysInMonth(year, month)
  -- Go to first day of next month, then subtract 1 day
  local next_month = month + 1
  local next_year = year
  if next_month > 12 then
    next_month = 1
    next_year = year + 1
  end
  local first_of_next = os.time({ year = next_year, month = next_month, day = 1 })
  local last_of_current = os.date("*t", first_of_next - 86400)
  return last_of_current.day
end

-- Get weekday of first day of month (Mon=1, Tue=2, ..., Sun=7)
local function getFirstWeekday(year, month)
  local first_day = os.time({ year = year, month = month, day = 1 })
  local wday = os.date("*t", first_day).wday -- Sunday=1, Monday=2, ..., Saturday=7
  -- Convert to Mon=1, Tue=2, ..., Sun=7
  return wday == 1 and 7 or wday - 1
end

-- Build calendar lines as array of strings
local function buildCalendarLines()
  local now = os.date("*t")
  local year = now.year
  local month = now.month
  local today = now.day

  local days_in_month = getDaysInMonth(year, month)
  local first_weekday = getFirstWeekday(year, month)

  local lines = {}

  -- Title: "MMM YYYY"
  table.insert(lines, os.date("%b %Y"))

  -- Header: "Mon Tue Wed Thu Fri Sat Sun"
  table.insert(lines, "Mon Tue Wed Thu Fri Sat Sun")

  -- Build week rows
  local current_day = 1
  local row = ""

  -- Pad first row with empty spaces for days before the 1st
  for i = 1, first_weekday - 1 do
    row = row .. "    " -- 4 chars per cell
  end

  -- Fill in the days
  while current_day <= days_in_month do
    -- Format day as 3 chars right-aligned + 1 space
    local day_str = string.format("%3d ", current_day)
    row = row .. day_str
    current_day = current_day + 1

    -- Check if we've completed a week (7 days)
    local position = first_weekday - 1 + current_day - 1
    if position % 7 == 0 then
      table.insert(lines, row:sub(1, -2)) -- Remove trailing space
      row = ""
    end
  end

  -- Add final partial week if any
  if #row > 0 then
    table.insert(lines, row:sub(1, -2)) -- Remove trailing space
  end

  return lines
end

function ScreenBottom:create(screen_width, half_height)
  local calendar_lines = buildCalendarLines()
  local font_size = 28
  local mono_face = Font:getFace("infont", font_size)

  -- Build vertical group of text widgets
  local calendar_widgets = VerticalGroup:new {
    align = "right",
  }

  for i, line in ipairs(calendar_lines) do
    local text_widget = TextWidget:new {
      text = line,
      face = mono_face,
      fgcolor = Blitbuffer.COLOR_BLACK,
    }

    table.insert(calendar_widgets, text_widget)

    -- Add small spacing after title
    if i == 1 then
      table.insert(calendar_widgets, VerticalSpan:new { width = 8 })
    end
  end

  -- Add right padding
  local padded_group = HorizontalGroup:new {
    calendar_widgets,
    HorizontalSpan:new { width = 40 },
  }

  -- Align to right
  local right_aligned = RightContainer:new {
    dimen = {
      w = screen_width,
      h = calendar_widgets:getSize().h,
    },
    padded_group,
  }

  -- Align to bottom with padding
  local bottom_padded = VerticalGroup:new {
    align = "right",
    right_aligned,
    VerticalSpan:new { width = 40 },
  }

  -- Position at bottom of the half
  return BottomContainer:new {
    dimen = {
      w = screen_width,
      h = half_height,
    },
    bottom_padded,
  }
end

return ScreenBottom
