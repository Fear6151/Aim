--[[
    AGARIC TOUCH PRO
  
]]

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

-- Remove earlier versions made by this script.
for _, name in ipairs({"AgaricTouch", "AgaricTouchPro", "AgaricTouchProV9"}) do
    local previous = pg:FindFirstChild(name)
    if previous then
        previous:Destroy()
    end
end

local network = RS:WaitForChild("Gameplay"):WaitForChild("Network")
local InputAction = network:WaitForChild("Input_Action")
local BuyItemEvent = network:WaitForChild("BuyItemEvent")

assert(InputAction:IsA("RemoteEvent"), "Input_Action is not a RemoteEvent")
assert(BuyItemEvent:IsA("RemoteEvent"), "BuyItemEvent is not a RemoteEvent")

-- Timings: conservative defaults; the server may still enforce its own limits.
local FEED_HOLD = 0.10
local FEED_GAP = 0.08
local SPLIT_DELAY = 0.10
local SPLIT_LOOP_DELAY = 0.25

local enabled = true
local feedMode = "off" -- off / pulse / lock / fast
local feedToken = 0
local feedHeld = false
local splitLoop = false
local splitToken = 0
local multiSplitToken = 0
local splitBusy = false
local destroyed = false
local updateStates
local updateVirusLabels
local virusButton, pushVirusButton

-- Remote requests
local function sendAction(action)
    local ok, err = pcall(function()
        InputAction:FireServer(action)
    end)
    if not ok then
        warn("[Agaric] Action error:", action, err)
    end
    return ok
end

local function buyItem(item)
    if not enabled then return false end
    local ok, err = pcall(function()
        BuyItemEvent:FireServer(item, 1)
    end)
    if not ok then
        warn("[Agaric] Purchase request error:", item, err)
    end
    return ok
end

-- Main UI
local gui = Instance.new("ScreenGui")
gui.Name = "AgaricTouchProV9"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 999
gui.Parent = pg

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function makeButton(parent, text, size, position, color)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = position
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextColor3 = Color3.new(1, 1, 1)
    b.BackgroundColor3 = color or Color3.fromRGB(48, 91, 145)
    b.BorderSizePixel = 0
    b.AutoButtonColor = true
    b.Parent = parent
    corner(b, 8)
    return b
end

local panel = Instance.new("Frame")
panel.Name = "MainPanel"
panel.Size = UDim2.fromOffset(320, 490)
panel.Position = UDim2.fromOffset(12, 55)
panel.BackgroundColor3 = Color3.fromRGB(20, 24, 36)
panel.BorderSizePixel = 0
panel.ClipsDescendants = true
panel.Parent = gui
corner(panel, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(60, 100, 155)
stroke.Thickness = 1.2
stroke.Parent = panel

local scale = Instance.new("UIScale")
scale.Scale = 1
scale.Parent = panel

local function getMaxScale()
    local camera = workspace.CurrentCamera
    if not camera then return 1 end
    local v = camera.ViewportSize
    return math.max(0.45, math.min(1.20, (v.X - 16) / 320, (v.Y - 16) / 490))
end

local function clampUI(target)
    local camera = workspace.CurrentCamera
    if not camera then return end
    local v = camera.ViewportSize
    local s = target.AbsoluteSize
    local x = math.clamp(target.Position.X.Offset, 0, math.max(0, v.X - s.X))
    local y = math.clamp(target.Position.Y.Offset, 0, math.max(0, v.Y - s.Y))
    target.Position = UDim2.fromOffset(x, y)
end

local function updateSize()
    local maxScale = getMaxScale()
    scale.Scale = math.clamp(scale.Scale, math.min(0.55, maxScale), maxScale)
    clampUI(panel)
end

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateSize)
end
updateSize()

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundColor3 = Color3.fromRGB(39, 48, 68)
header.BorderSizePixel = 0
header.Parent = panel
corner(header, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -125, 1, 0)
title.Position = UDim2.fromOffset(11, 0)
title.BackgroundTransparency = 1
title.Text = "AGARIC TOUCH PRO V10"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.Active = true
title.Parent = header

local smaller = makeButton(header, "A−", UDim2.fromOffset(27, 27), UDim2.new(1, -102, 0, 7), Color3.fromRGB(75, 85, 110))
local bigger = makeButton(header, "A+", UDim2.fromOffset(27, 27), UDim2.new(1, -70, 0, 7), Color3.fromRGB(75, 85, 110))
local hide = makeButton(header, "×", UDim2.fromOffset(27, 27), UDim2.new(1, -36, 0, 7), Color3.fromRGB(165, 65, 70))

smaller.Activated:Connect(function()
    local minScale = math.min(0.55, getMaxScale())
    scale.Scale = math.max(minScale, scale.Scale - 0.10)
    clampUI(panel)
end)

bigger.Activated:Connect(function()
    scale.Scale = math.min(getMaxScale(), scale.Scale + 0.10)
    clampUI(panel)
end)

-- Master power
local power = makeButton(panel, "POWER: ON", UDim2.new(1, -18, 0, 30), UDim2.fromOffset(9, 49), Color3.fromRGB(35, 140, 90))

-- Scrollable action list
local scroll = Instance.new("ScrollingFrame")
scroll.Name = "ActionList"
scroll.Position = UDim2.fromOffset(9, 87)
scroll.Size = UDim2.new(1, -18, 1, -158)
scroll.BackgroundColor3 = Color3.fromRGB(27, 32, 46)
scroll.BackgroundTransparency = 0
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 7
scroll.ScrollBarImageColor3 = Color3.fromRGB(90, 125, 175)
scroll.ScrollingEnabled = true
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.Active = true
scroll.Parent = panel
corner(scroll, 9)

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 7)
padding.PaddingBottom = UDim.new(0, 7)
padding.PaddingLeft = UDim.new(0, 7)
padding.PaddingRight = UDim.new(0, 7)
padding.Parent = scroll

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 6)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = scroll

-- Status
local status = Instance.new("TextLabel")
status.Position = UDim2.new(0, 9, 1, -59)
status.Size = UDim2.new(1, -18, 0, 48)
status.BackgroundColor3 = Color3.fromRGB(40, 47, 63)
status.TextColor3 = Color3.fromRGB(225, 230, 240)
status.Text = "Ready."
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextWrapped = true
status.Parent = panel
corner(status, 7)

local function say(message)
    status.Text = message
end

-- Floating AG icon
local opener = makeButton(gui, "AG", UDim2.fromOffset(50, 50), UDim2.fromOffset(12, 55), Color3.fromRGB(35, 125, 210))
corner(opener, 25)
opener.Visible = false

-- Drag handling for panel and floating icon
local drag = nil

local function beginDrag(handle, target, input, onTap)
    if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
        return
    end
    drag = {
        target = target,
        input = input,
        start = input.Position,
        origin = target.Position,
        moved = false,
        onTap = onTap
    }
end

title.InputBegan:Connect(function(input)
    beginDrag(title, panel, input, nil)
end)

opener.InputBegan:Connect(function(input)
    beginDrag(opener, opener, input, function()
        panel.Position = UDim2.fromOffset(opener.Position.X.Offset, opener.Position.Y.Offset)
        clampUI(panel)
        panel.Visible = true
        opener.Visible = false
    end)
end)

UIS.InputChanged:Connect(function(input)
    local d = drag
    if not d then return end
    local matches = input == d.input or (d.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
    if not matches then return end

    local delta = input.Position - d.start
    if math.abs(delta.X) + math.abs(delta.Y) > 7 then
        d.moved = true
    end

    if d.moved then
        local target = d.target
        local camera = workspace.CurrentCamera
        if camera then
            local v = camera.ViewportSize
            local size = target.AbsoluteSize
            local x = math.clamp(d.origin.X.Offset + delta.X, 0, math.max(0, v.X - size.X))
            local y = math.clamp(d.origin.Y.Offset + delta.Y, 0, math.max(0, v.Y - size.Y))
            target.Position = UDim2.fromOffset(x, y)
        end
    end
end)

UIS.InputEnded:Connect(function(input)
    local d = drag
    if not d then return end
    local matches = input == d.input or (d.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)
    if not matches then return end
    drag = nil
    if not d.moved and d.onTap then
        d.onTap()
    end
end)

-- Feed system
local function setFeed(holding)
    if holding and not feedHeld then
        if sendAction("Eject_Start") then
            feedHeld = true
        end
    elseif not holding and feedHeld then
        sendAction("Eject_Stop")
        feedHeld = false
    end
end

local function stopFeed()
    feedToken += 1
    feedMode = "off"
    setFeed(false)
end

local function quickFeed()
    if not enabled or feedMode ~= "off" then
        say("Stop the current feed mode first.")
        return
    end
    feedToken += 1
    local token = feedToken
    feedMode = "pulse"
    setFeed(true)
    say("Quick Feed: one pulse.")
    if updateStates then updateStates() end
    task.delay(FEED_HOLD, function()
        if feedToken == token and feedMode == "pulse" then
            setFeed(false)
            feedMode = "off"
            say("Quick Feed finished.")
            if updateStates then updateStates() end
        end
    end)
    updateStates()
end

local function toggleFeedLock()
    if not enabled then return end
    if feedMode == "lock" then
        stopFeed()
        say("Feed Lock OFF")
    else
        stopFeed()
        feedMode = "lock"
        setFeed(true)
        say("Feed Lock ON - holding.")
    end
    if updateStates then updateStates() end
end

local function toggleFastFeed()
    if not enabled then return end
    if feedMode == "fast" then
        stopFeed()
        say("Fast Feed OFF")
        if updateStates then updateStates() end
        return
    end

    stopFeed()
    feedMode = "fast"
    feedToken += 1
    local token = feedToken
    say("Fast Feed ON - repeated pulses.")
    if updateStates then updateStates() end

    task.spawn(function()
        while enabled and feedMode == "fast" and feedToken == token and not destroyed do
            setFeed(true)
            task.wait(FEED_HOLD)
            if feedToken ~= token or feedMode ~= "fast" then break end
            setFeed(false)
            task.wait(FEED_GAP)
        end
        if feedToken == token and feedMode == "fast" then
            stopFeed()
            if updateStates then updateStates() end
        end
    end)
end

-- Split system
local function quickSplit()
    if not enabled then return end
    sendAction("Split")
    say("Quick Split request sent.")
end

local function multiSplit(count)
    if not enabled or splitBusy then return end
    splitBusy = true
    multiSplitToken += 1
    local token = multiSplitToken
    task.spawn(function()
        for i = 1, count do
            if not enabled or destroyed or token ~= multiSplitToken then break end
            sendAction("Split")
            if i < count then task.wait(SPLIT_DELAY) end
        end
        splitBusy = false
        say(count .. "X Split request sequence finished.")
    end)
end

local function toggleSplitLoop()
    if not enabled then return end
    if splitLoop then
        splitLoop = false
        splitToken += 1
        say("Split Loop OFF")
    else
        splitLoop = true
        splitToken += 1
        local token = splitToken
        say("Split Loop ON")
        task.spawn(function()
            while splitLoop and enabled and splitToken == token and not destroyed do
                sendAction("Split")
                task.wait(SPLIT_LOOP_DELAY)
            end
        end)
    end
    updateStates()
end

-- Speed and Merge
local function useSpeed()
    if enabled then
        sendAction("Speed")
        say("Speed activation request sent.")
    end
end

local function useMerge()
    if enabled then
        sendAction("Merge")
        say("Merge activation request sent.")
    end
end

local function buy(item)
    if not enabled then return end
    if buyItem(item) then
        say(item .. " purchase request sent. Check the game response.")
    else
        say(item .. " purchase request failed.")
    end
end

-- Custom Mode Editor virus settings (confirmed TextButtons from Dex screenshots)
local function getCustomSetting(name)
    local root = pg:FindFirstChild("Gui")
    local editor = root and root:FindFirstChild("CustomModeEditor")
    local settings = editor and editor:FindFirstChild("SettingsScroll")
    local button = settings and settings:FindFirstChild(name, true)

    if button and button:IsA("TextButton") then
        return button
    end
    return nil
end

local function getSettingState(button)
    if not button then return "unknown" end
    local text = string.lower(button.Text or "")
    if string.find(text, "off", 1, true) then return "off" end
    if string.find(text, "on", 1, true) then return "on" end
    return "unknown"
end

-- Roblox GuiButton has an Activated EVENT, not an :Activate() method.
-- Delta's signal helpers are used to invoke the existing client-side click
-- handlers. This does not bypass server permissions or purchase checks.
local function fireGuiButton(button)
    if not button or not button.Parent or not button:IsA("GuiButton") then
        return false, "Target is not an available GuiButton."
    end

    -- Preferred: fire the button's Activated signal through the executor.
    if type(firesignal) == "function" then
        local ok, err = pcall(function()
            firesignal(button.Activated)
        end)
        if ok then
            return true, "Activated signal fired"
        end
        warn("[Agaric V10] firesignal failed:", err)
    end

    -- Fallback: invoke the existing connections on Activated.
    if type(getconnections) == "function" then
        local ok, connections = pcall(function()
            return getconnections(button.Activated)
        end)

        if ok and type(connections) == "table" then
            local fired = 0
            for _, connection in ipairs(connections) do
                if connection.Enabled ~= false and type(connection.Fire) == "function" then
                    local firedOK = pcall(function()
                        connection:Fire()
                    end)
                    if firedOK then
                        fired += 1
                    end
                end
            end

            if fired > 0 then
                return true, "Activated connections fired: " .. tostring(fired)
            end
        end
    end

    return false, "Delta did not expose firesignal/getconnections for this button."
end

local function activateSetting(name, label)
    if not enabled then
        say("Power is OFF.")
        return
    end

    local button = getCustomSetting(name)
    if not button then
        say(label .. " not found. Open Custom Mode Editor first.")
        return
    end

    local before = button.Text
    local ok, detail = fireGuiButton(button)

    if not ok then
        say(label .. " click failed: " .. tostring(detail))
        return
    end

    say(label .. ": " .. tostring(detail) .. "; checking setting...")

    task.delay(0.25, function()
        if not gui.Parent then return end
        local current = getCustomSetting(name)
        if not current then
            say(label .. " button disappeared after click.")
            return
        end

        local after = current.Text
        if after ~= before then
            say(label .. " changed: " .. before .. " → " .. after)
        else
            say(label .. " click fired, but text stayed " .. tostring(after) .. ". The editor may be read-only or the game may ignore the click.")
        end
        if updateVirusLabels then updateVirusLabels() end
    end)
end

-- UI button state updater
updateVirusLabels = function()
    if not virusButton or not pushVirusButton then return end

    local virus = getCustomSetting("VirusEnabled")
    local push = getCustomSetting("VirusPushEnabled")

    local virusState = getSettingState(virus)
    local pushState = getSettingState(push)

    virusButton.Text = virusState == "unknown" and "CUSTOM VIRUS: ?" or ("CUSTOM VIRUS: " .. string.upper(virusState))
    pushVirusButton.Text = pushState == "unknown" and "VIRUS PUSH: ?" or ("VIRUS PUSH: " .. string.upper(pushState))
end

-- Action button builder
local function addAction(label, callback, color, order)
    local b = makeButton(scroll, label, UDim2.new(1, -4, 0, 43), UDim2.new(), color or Color3.fromRGB(48, 91, 145))
    b.LayoutOrder = order
    b.TextSize = 13
    if callback then b.Activated:Connect(callback) end
    return b
end

local feedLockButton
local fastFeedButton
local splitLoopButton

addAction("QUICK SPLIT", quickSplit, Color3.fromRGB(190, 100, 40), 1)
addAction("QUICK FEED", quickFeed, Color3.fromRGB(165, 125, 35), 2)
addAction("2X SPLIT", function() multiSplit(2) end, nil, 3)
addAction("3X SPLIT", function() multiSplit(3) end, nil, 4)
addAction("4X SPLIT", function() multiSplit(4) end, nil, 5)
addAction("5X SPLIT", function() multiSplit(5) end, nil, 6)

feedLockButton = addAction("FEED LOCK: OFF", nil, Color3.fromRGB(40, 125, 90), 7)
fastFeedButton = addAction("FAST FEED: OFF", nil, Color3.fromRGB(105, 75, 145), 8)
splitLoopButton = addAction("SPLIT LOOP: OFF", nil, Color3.fromRGB(105, 75, 145), 9)

addAction("BUY SPEED", function() buy("Speed") end, Color3.fromRGB(45, 105, 155), 10)
addAction("USE SPEED", useSpeed, Color3.fromRGB(35, 135, 170), 11)
addAction("BUY MERGE", function() buy("Merge") end, Color3.fromRGB(45, 105, 155), 12)
addAction("USE MERGE", useMerge, Color3.fromRGB(35, 135, 170), 13)

-- These two controls toggle the actual Custom Mode Editor TextButtons.
virusButton = addAction("CUSTOM VIRUS: ?", function()
    activateSetting("VirusEnabled", "Custom Virus")
end, Color3.fromRGB(125, 75, 80), 14)

pushVirusButton = addAction("VIRUS PUSH: ?", function()
    activateSetting("VirusPushEnabled", "Virus Push")
end, Color3.fromRGB(125, 95, 65), 15)

local refreshVirusButton = addAction("REFRESH VIRUS SETTINGS", function()
    local virus = getCustomSetting("VirusEnabled")
    local push = getCustomSetting("VirusPushEnabled")
    if not virus or not push then
        say("Open Custom Mode Editor, then refresh settings.")
    else
        if updateVirusLabels then updateVirusLabels() end
        say("Read current Custom Mode virus settings.")
    end
end, Color3.fromRGB(70, 85, 120), 16)

addAction("STOP ALL", function()
    stopFeed()
    splitLoop = false
    splitToken += 1
    multiSplitToken += 1
    splitBusy = false
    updateStates()
    say("All repeating actions stopped.")
end, Color3.fromRGB(155, 65, 70), 17)

-- Update UI toggles
updateStates = function()
    if not feedLockButton then return end

    feedLockButton.Text = feedMode == "lock" and "FEED LOCK: ON" or "FEED LOCK: OFF"
    fastFeedButton.Text = feedMode == "fast" and "FAST FEED: ON" or "FAST FEED: OFF"
    splitLoopButton.Text = splitLoop and "SPLIT LOOP: ON" or "SPLIT LOOP: OFF"

    feedLockButton.BackgroundColor3 = feedMode == "lock" and Color3.fromRGB(35, 145, 90) or Color3.fromRGB(40, 125, 90)
    fastFeedButton.BackgroundColor3 = feedMode == "fast" and Color3.fromRGB(35, 145, 90) or Color3.fromRGB(105, 75, 145)
    splitLoopButton.BackgroundColor3 = splitLoop and Color3.fromRGB(35, 145, 90) or Color3.fromRGB(105, 75, 145)
end

-- Each stateful action button gets exactly one event connection.
feedLockButton.Activated:Connect(toggleFeedLock)
fastFeedButton.Activated:Connect(toggleFastFeed)
splitLoopButton.Activated:Connect(toggleSplitLoop)

-- STOP ALL is also the reliable one-tap state reset.

-- POWER
power.Activated:Connect(function()
    enabled = not enabled
    if not enabled then
        stopFeed()
        splitLoop = false
        splitToken += 1
        multiSplitToken += 1
        splitBusy = false
        power.Text = "POWER: OFF"
        power.BackgroundColor3 = Color3.fromRGB(165, 65, 70)
        say("Automation stopped.")
    else
        power.Text = "POWER: ON"
        power.BackgroundColor3 = Color3.fromRGB(35, 140, 90)
        say("Controls enabled.")
    end
    updateStates()
end)

-- Hide / show menu
hide.Activated:Connect(function()
    panel.Visible = false
    opener.Position = UDim2.fromOffset(panel.Position.X.Offset, panel.Position.Y.Offset)
    clampUI(opener)
    opener.Visible = true
end)

opener.Activated:Connect(function()
    panel.Position = UDim2.fromOffset(opener.Position.X.Offset, opener.Position.Y.Offset)
    clampUI(panel)
    panel.Visible = true
    opener.Visible = false
end)

-- Initial status; settings may only exist while Custom Mode Editor is open.
updateStates()
updateVirusLabels()

-- Cleanup
local function cleanup()
    if destroyed then return end
    destroyed = true
    stopFeed()
    splitLoop = false
    splitToken += 1
    multiSplitToken += 1
end

gui.Destroying:Connect(cleanup)

print("[Agaric Touch Pro] Loaded.")
say("Ready. buttons control Custom Mode Editor settings.")
