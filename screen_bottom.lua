--[[
    Bottom half of the lockscreen: Hello and date display
--]]

local Font = require("ui/font")
local Blitbuffer = require("ffi/blitbuffer")
local CenterContainer = require("ui/widget/container/centercontainer")
local VerticalGroup = require("ui/widget/verticalgroup")
local TextWidget = require("ui/widget/textwidget")
local VerticalSpan = require("ui/widget/verticalspan")

local ScreenBottom = {}

function ScreenBottom:create(screen_width, half_height)
  -- Create "Hello, Duong!" text widget
  local hello_text = TextWidget:new {
    text = "Hello, Duong!",
    face = Font:getFace("cfont", 64),
    bold = true,
    fgcolor = Blitbuffer.COLOR_BLACK,
  }

  -- Create date text widget (format: "Today is: MMM DD")
  local date_text = TextWidget:new {
    text = "Today is " .. os.date("%b %d"),
    face = Font:getFace("cfont", 48),
    fgcolor = Blitbuffer.COLOR_BLACK,
  }

  -- Group hello and date
  local hello_group = VerticalGroup:new {
    align = "center",
    hello_text,
    VerticalSpan:new { width = 10 },
    date_text,
  }

  -- Center hello/date in bottom half
  return CenterContainer:new {
    dimen = {
      w = screen_width,
      h = half_height,
    },
    hello_group,
  }
end

return ScreenBottom
