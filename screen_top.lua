--[[
    Top half of the lockscreen: Quote display
--]]

local Font = require("ui/font")
local Blitbuffer = require("ffi/blitbuffer")
local CenterContainer = require("ui/widget/container/centercontainer")
local VerticalGroup = require("ui/widget/verticalgroup")
local TextWidget = require("ui/widget/textwidget")
local TextBoxWidget = require("ui/widget/textboxwidget")
local VerticalSpan = require("ui/widget/verticalspan")

local ScreenTop = {}

function ScreenTop:create(screen_width, half_height, quote_data)
  -- Create quote text widget (multiline, wrapped)
  local quote_text = TextBoxWidget:new {
    text = quote_data.quote,
    face = Font:getFace("cfont", 28),
    width = screen_width * 0.85,
    alignment = "center",
    fgcolor = Blitbuffer.COLOR_BLACK,
  }

  -- Create author text widget
  local author_text = TextWidget:new {
    text = "— " .. quote_data.author,
    face = Font:getFace("cfont", 24),
    fgcolor = Blitbuffer.COLOR_BLACK,
  }

  -- Group quote and author
  local quote_group = VerticalGroup:new {
    align = "center",
    quote_text,
    VerticalSpan:new { width = 10 },
    author_text,
  }

  -- Center quote in top half
  return CenterContainer:new {
    dimen = {
      w = screen_width,
      h = half_height,
    },
    quote_group,
  }
end

return ScreenTop
