--[[
    Bottom half of the lockscreen: Calendar display (bottom-right)
--]]

local Font = require("ui/font")
local Blitbuffer = require("ffi/blitbuffer")
local RightContainer = require("ui/widget/container/rightcontainer")
local BottomContainer = require("ui/widget/container/bottomcontainer")
local FrameContainer = require("ui/widget/container/framecontainer")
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

-- Create a day cell widget (with optional inverted style for today)
local function createDayCell(day_num, is_today, mono_face)
  local day_str = day_num and string.format("%3d", day_num) or "   "

  local text_widget = TextWidget:new {
    text = day_str,
    face = mono_face,
    fgcolor = is_today and Blitbuffer.COLOR_WHITE or Blitbuffer.COLOR_BLACK,
  }

  if is_today then
    -- Wrap in black frame for inverted effect
    return FrameContainer:new {
      background = Blitbuffer.COLOR_BLACK,
      bordersize = 0,
      padding = 0,
      margin = 0,
      text_widget,
    }
  else
    return text_widget
  end
end

-- Build calendar as structured data (array of weeks, each week is array of day numbers or nil)
local function buildCalendarData()
  local now = os.date("*t")
  local year = now.year
  local month = now.month
  local today = now.day

  local days_in_month = getDaysInMonth(year, month)
  local first_weekday = getFirstWeekday(year, month)

  local weeks = {}
  local current_week = {}

  -- Pad first week with nils for days before the 1st
  for i = 1, first_weekday - 1 do
    table.insert(current_week, nil)
  end

  -- Fill in the days
  for day = 1, days_in_month do
    table.insert(current_week, day)

    -- Check if we've completed a week (7 days)
    if #current_week == 7 then
      table.insert(weeks, current_week)
      current_week = {}
    end
  end

  -- Add final partial week if any
  if #current_week > 0 then
    table.insert(weeks, current_week)
  end

  return weeks, today
end

function ScreenBottom:create(screen_width, half_height)
  local weeks, today = buildCalendarData()
  local font_size = 28
  local mono_face = Font:getFace("infont", font_size)

  -- Build vertical group of text widgets
  local calendar_widgets = VerticalGroup:new {
    align = "right",
  }

  -- Title: "MMM YYYY"
  local title_widget = TextWidget:new {
    text = os.date("%b %Y"),
    face = mono_face,
    fgcolor = Blitbuffer.COLOR_BLACK,
  }
  table.insert(calendar_widgets, title_widget)
  table.insert(calendar_widgets, VerticalSpan:new { width = 8 })

  -- Header: "Mon Tue Wed Thu Fri Sat Sun"
  local header_widget = TextWidget:new {
    text = "Mon Tue Wed Thu Fri Sat Sun",
    face = mono_face,
    fgcolor = Blitbuffer.COLOR_BLACK,
  }
  table.insert(calendar_widgets, header_widget)

  -- Create a spacer widget for consistent cell width
  local space_widget = TextWidget:new {
    text = " ",
    face = mono_face,
  }
  local space_width = space_widget:getSize().w

  -- Build week rows
  for _, week in ipairs(weeks) do
    local row = HorizontalGroup:new {}

    for i = 1, 7 do
      local day_num = week[i]
      local is_today = (day_num == today)
      local cell = createDayCell(day_num, is_today, mono_face)
      table.insert(row, cell)

      -- Add space between cells (except after last)
      if i < 7 then
        table.insert(row, HorizontalSpan:new { width = space_width })
      end
    end

    table.insert(calendar_widgets, row)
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
