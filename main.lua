--[[
    Z Lockscreen Plugin for KOReader

    Displays custom content on the sleep screen.
--]]

local WidgetContainer = require("ui/widget/container/widgetcontainer")
local UIManager = require("ui/uimanager")
local Device = require("device")
local Screen = Device.screen
local Blitbuffer = require("ffi/blitbuffer")
local ScreenSaverWidget = require("ui/widget/screensaverwidget")
local CenterContainer = require("ui/widget/container/centercontainer")
local VerticalGroup = require("ui/widget/verticalgroup")
local logger = require("logger")

-- Load quotes and screen components
local quotes = require("scripts/quotes")
local ScreenTop = require("screen_top")
local ScreenBottom = require("screen_bottom")

local ZLockscreen = WidgetContainer:extend {
  name = "zlockscreen",
}

function ZLockscreen:init()
  self.ui.menu:registerToMainMenu(self)
  self:patchDofile()
  self:patchScreensaver()
end

function ZLockscreen:addToMainMenu(menu_items)
  menu_items.zlockscreen = {
    text = "Z Lockscreen",
    callback = function()
      local InfoMessage = require("ui/widget/infomessage")
      UIManager:show(InfoMessage:new {
        text = "Z Lockscreen plugin active.\n\nGo to Settings > Screen > Sleep screen > Wallpaper to enable.",
        timeout = 5,
      })
    end,
    sorting_hint = "tools",
  }
end

function ZLockscreen:patchDofile()
  -- Patch the screensaver menu to add zlockscreen option
  if not _G._orig_dofile_before_zlockscreen then
    local orig_dofile = dofile
    _G._orig_dofile_before_zlockscreen = orig_dofile

    _G.dofile = function(filepath)
      local result = orig_dofile(filepath)

      -- Check if this is the screensaver menu being loaded
      if filepath and filepath:match("screensaver_menu%.lua$") then
        logger.dbg("ZLockscreen: Patching screensaver menu")

        if result and result[1] and result[1].sub_item_table then
          local wallpaper_submenu = result[1].sub_item_table

          local function genMenuItem(text, setting, value)
            return {
              text = text,
              checked_func = function()
                return G_reader_settings:readSetting(setting) == value
              end,
              callback = function()
                G_reader_settings:saveSetting(setting, value)
              end,
              radio = true,
            }
          end

          -- Add zlockscreen option
          local zlockscreen_item = genMenuItem("Show zlockscreen on sleep screen", "screensaver_type", "zlockscreen")

          -- Insert before "Leave screen as-is" option (position 6)
          table.insert(wallpaper_submenu, 6, zlockscreen_item)

          logger.dbg("ZLockscreen: Added zlockscreen option to screensaver menu")
        end

        -- Restore original dofile after patching
        _G.dofile = orig_dofile
        _G._orig_dofile_before_zlockscreen = nil
      end

      return result
    end
  end
end

function ZLockscreen:patchScreensaver()
  local plugin_instance = self
  local Screensaver = require("ui/screensaver")

  -- Save original show method if not already saved
  if not Screensaver._orig_show_before_zlockscreen then
    Screensaver._orig_show_before_zlockscreen = Screensaver.show
  end

  Screensaver.show = function(screensaver_instance)
    if screensaver_instance.screensaver_type == "zlockscreen" then
      logger.dbg("ZLockscreen: zlockscreen screensaver activated")

      -- Close any existing screensaver widget
      if screensaver_instance.screensaver_widget then
        UIManager:close(screensaver_instance.screensaver_widget)
        screensaver_instance.screensaver_widget = nil
      end

      -- Set device to screen saver mode
      Device.screen_saver_mode = true

      -- Handle rotation if needed
      local rotation_mode = Screen:getRotationMode()
      Device.orig_rotation_mode = rotation_mode
      local bit = require("bit")
      if bit.band(Device.orig_rotation_mode, 1) == 1 then
        Screen:setRotationMode(Screen.DEVICE_ROTATED_UPRIGHT)
      else
        Device.orig_rotation_mode = nil
      end

      -- Create the widget
      local screen_widget = plugin_instance:createWidget()

      if screen_widget then
        logger.dbg("ZLockscreen: Widget created successfully")

        screensaver_instance.screensaver_widget = ScreenSaverWidget:new {
          widget = screen_widget,
          background = Blitbuffer.COLOR_WHITE,
          covers_fullscreen = true,
        }
        screensaver_instance.screensaver_widget.modal = true
        screensaver_instance.screensaver_widget.dithered = true

        UIManager:show(screensaver_instance.screensaver_widget, "full")
        logger.dbg("ZLockscreen: Widget displayed")
      else
        logger.warn("ZLockscreen: Failed to create widget, falling back")
        screensaver_instance.screensaver_type = "disable"
        Screensaver._orig_show_before_zlockscreen(screensaver_instance)
      end
    else
      Screensaver._orig_show_before_zlockscreen(screensaver_instance)
    end
  end
end

function ZLockscreen:createWidget()
  logger.dbg("ZLockscreen: Creating widget")

  local screen_width = Screen:getWidth()
  local screen_height = Screen:getHeight()
  local half_height = math.floor(screen_height / 2)

  -- Pick a random quote
  math.randomseed(os.time())
  local random_quote = quotes[math.random(#quotes)]

  -- Create top and bottom halves
  local top_half = ScreenTop:create(screen_width, half_height, random_quote)
  local bottom_half = ScreenBottom:create(screen_width, half_height)

  -- Combine top and bottom halves
  local content = VerticalGroup:new {
    align = "center",
    top_half,
    bottom_half,
  }

  -- Wrap in full-screen container
  local widget = CenterContainer:new {
    dimen = {
      w = screen_width,
      h = screen_height,
    },
    content,
  }

  logger.dbg("ZLockscreen: Widget created")
  return widget
end

return ZLockscreen
