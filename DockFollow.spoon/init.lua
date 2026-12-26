--- === DockFollow ===
---
--- Automatically moves the macOS Dock to the monitor with the focused window or active screen.
---
--- When focus moves to a different display, DockFollow briefly blocks physical mouse drift, swipes downward into the bottom-center edge of the target screen with synthetic `mouseMoved` events until macOS migrates the Dock, and then restores the pointer.
---
--- Download: [https://github.com/theaielwaste/DockFollow.spoon](https://github.com/theaielwaste/DockFollow.spoon)

local obj = {}
obj.__index = obj

-- Metadata
obj.name = "DockFollow"
obj.version = "1.2"
obj.author = "Andrew Bell"
obj.homepage = "https://github.com/theaielwaste/DockFollow.spoon"
obj.license = "MIT - https://opensource.org/licenses/MIT"

--- DockFollow.logger
--- Variable
--- Logger object used within the Spoon. Can be accessed to set the default log level for the messages coming from the Spoon.
obj.logger = hs.logger.new("DockFollow")

--- DockFollow.maxPushDuration
--- Variable
--- Maximum seconds to pulse downward `mouseMoved` events against the bottom edge before giving up and restoring the pointer. Defaults to `0.8`.
obj.maxPushDuration = 0.8

--- DockFollow.pushInterval
--- Variable
--- Interval in seconds between downward `mouseMoved` pulses. Defaults to `0.04`.
obj.pushInterval = 0.04

--- DockFollow.dockHeightThreshold
--- Variable
--- Minimum vertical inset (in points, `fullFrame().h - frame().h`) used to detect when the Dock is present on a screen (for non-autohide bottom Docks). Defaults to `60`.
obj.dockHeightThreshold = 60

obj.windowFilter = nil
obj.screenWatcher = nil
obj.mouseBlocker = nil
obj.lastScreenID = nil
obj.isSummoning = false
obj.timers = {}

local SYNTHETIC_TAG = 0x444F434B -- "DOCK"

local function cancelSummon(self)
    for _, timer in ipairs(self.timers) do
        timer:stop()
    end
    self.timers = {}
    if self.mouseBlocker then
        self.mouseBlocker:stop()
        self.mouseBlocker = nil
    end
    self.isSummoning = false
end

local function screenHasDock(self, screen)
    local full = screen:fullFrame()
    local vis = screen:frame()
    return (full.h - vis.h) > self.dockHeightThreshold
end

local function postMove(pt, deltaY)
    local ev = hs.eventtap.event.newMouseEvent(hs.eventtap.event.types.mouseMoved, pt)
    ev:setProperty(hs.eventtap.event.properties.mouseEventDeltaY, deltaY)
    ev:setProperty(hs.eventtap.event.properties.eventSourceUserData, SYNTHETIC_TAG)
    ev:post()
end

local function summonDockToScreen(self, screen)
    if not screen or self.isSummoning then return end
    local screenID = screen:id()
    if screenID == self.lastScreenID and screenHasDock(self, screen) then
        return
    end
    self.lastScreenID = screenID

    -- Already on this screen (non-autohide bottom Dock)
    if screenHasDock(self, screen) then
        return
    end

    cancelSummon(self)
    self.isSummoning = true

    local originalMousePos = hs.mouse.absolutePosition()
    local frame = screen:fullFrame()
    local centerX = math.floor(frame.x + (frame.w / 2))
    local bottomY = math.floor(frame.y + frame.h - 1)
    local bottomEdge = { x = centerX, y = bottomY }

    -- Temporarily block physical mouseMoved events so hand movement doesn't pull cursor off the edge
    self.mouseBlocker = hs.eventtap.new({ hs.eventtap.event.types.mouseMoved }, function(ev)
        if ev:getProperty(hs.eventtap.event.properties.eventSourceUserData) == SYNTHETIC_TAG then
            return false
        end
        return true
    end)
    self.mouseBlocker:start()

    -- Approach the bottom edge smoothly from 12px above, then push downward
    for offset = 12, 0, -4 do
        postMove({ x = centerX, y = bottomY - offset }, 4)
    end

    local maxSteps = math.max(1, math.floor(self.maxPushDuration / self.pushInterval))
    local count = 0

    local pulseTimer
    pulseTimer = hs.timer.doEvery(self.pushInterval, function()
        count = count + 1
        postMove(bottomEdge, 25)

        if screenHasDock(self, screen) or count >= maxSteps then
            pulseTimer:stop()
            cancelSummon(self)
            hs.mouse.absolutePosition(originalMousePos)
        end
    end)
    table.insert(self.timers, pulseTimer)
end

--- DockFollow:start()
--- Method
--- Starts watching for window focus and active screen changes, moving the Dock to the newly active monitor. If DockFollow is already running, it is stopped and started again.
---
--- Parameters:
---  * None
---
--- Returns:
---  * The DockFollow object
function obj:start()
    if self.windowFilter or self.screenWatcher then
        self:stop()
    end

    self.lastScreenID = nil

    self.windowFilter = hs.window.filter.new()
    self.windowFilter:subscribe(hs.window.filter.windowFocused, function(win)
        if not win then return end
        summonDockToScreen(self, win:screen())
    end)

    self.screenWatcher = hs.screen.watcher.newWithActiveScreen(function(activeScreenChanged)
        if activeScreenChanged then
            summonDockToScreen(self, hs.screen.mainScreen())
        end
    end)
    self.screenWatcher:start()

    return self
end

--- DockFollow:stop()
--- Method
--- Stops watching for window focus and active screen changes, cancels any pending summon, and resets the remembered screen.
---
--- Parameters:
---  * None
---
--- Returns:
---  * The DockFollow object
function obj:stop()
    if self.windowFilter then
        self.windowFilter:unsubscribeAll()
        self.windowFilter = nil
    end
    if self.screenWatcher then
        self.screenWatcher:stop()
        self.screenWatcher = nil
    end
    cancelSummon(self)
    self.lastScreenID = nil
    return self
end

return obj
