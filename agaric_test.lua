
--[[
 AGARIC TOUCH
]]

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

-- Remove both names used by earlier versions.
for _, oldName in ipairs({"AgaricTouchPro", "AgaricTouch", "AgaricVirusNoClip"}) do
    local previous = pg:FindFirstChild(oldName)
    if previous then previous:Destroy() end
end

local network = RS:WaitForChild("Gameplay"):WaitForChild("Network")
local InputAction = network:WaitForChild("Input_Action")
local BuyItemEvent = network:WaitForChild("BuyItemEvent")

assert(InputAction:IsA("RemoteEvent"))
assert(BuyItemEvent:IsA("RemoteEvent"))


local FEED_HOLD          = 0.05
local FEED_GAP           = 0.02
local SPLIT_DELAY        = 0.05
local SPLIT_LOOP_DELAY   = 0.15
local SPLIT_BUSY         = 0.07

local enabled = true
local feedMode = "off"
local feedToken = 0
local feedHeld = false
local splitLoop = false
local splitToken = 0
local splitBusy = false
local destroyed = false

-- Virus no-clip state. Only locally named virus-like BaseParts are changed.
local virusNoClipEnabled = false
local virusPartRecords = setmetatable({}, {__mode = "k"})
local virusPartsFound = 0
local virusAddedConnection = nil

-- REMOTE REQUESTS
local function sendAction(action)
    local ok, err = pcall(function()
        InputAction:FireServer(action)
    end)

    if not ok then
        warn("[Agaric]", action, err)
    end

    return ok
end

local function buyItem(item)
    if not enabled then return false end

    local ok, err = pcall(function()
        BuyItemEvent:FireServer(item, 1)
    end)

    if not ok then
        warn("[Agaric] Purchase:", err)
    end

    return ok
end

-- UI HELPERS
local gui = Instance.new("ScreenGui")
gui.Name = "AgaricTouchPro"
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
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = color
    b.BorderSizePixel = 0
    b.AutoButtonColor = true
    b.Parent = parent
    corner(b, 8)
    return b
end

-- MAIN PANEL
local panel = Instance.new("Frame")
panel.Name = "MainPanel"
panel.Size = UDim2.fromOffset(320,490)
panel.Position = UDim2.fromOffset(12,55)
panel.BackgroundColor3 = Color3.fromRGB(20,24,36)
panel.BorderSizePixel = 0
panel.ClipsDescendants = true
panel.Parent = gui
corner(panel,12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(60,100,155)
stroke.Thickness = 1.2
stroke.Parent = panel

local scale = Instance.new("UIScale")
scale.Scale = 1
scale.Parent = panel

local function getMaxScale()
    local camera = workspace.CurrentCamera
    if not camera then return 1 end

    local v = camera.ViewportSize

    return math.max(0.45, math.min(
        1.20,
        (v.X - 16) / 320,
        (v.Y - 16) / 490
    ))
end

local function clampUI(target)
    local camera = workspace.CurrentCamera
    if not camera then return end

    local v = camera.ViewportSize
    local s = target.AbsoluteSize

    local x = math.clamp(
        target.Position.X.Offset,
        0,
        math.max(0,v.X-s.X)
    )

    local y = math.clamp(
        target.Position.Y.Offset,
        0,
        math.max(0,v.Y-s.Y)
    )

    target.Position = UDim2.fromOffset(x,y)
end

local maxScale = getMaxScale()
scale.Scale = math.min(1,maxScale)

local function updateSize()
    maxScale = getMaxScale()
    scale.Scale = math.clamp(
        scale.Scale,
        math.min(0.55,maxScale),
        maxScale
    )

    clampUI(panel)
end

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal(
        "ViewportSize"
    ):Connect(updateSize)
end

-- HEADER
local header = Instance.new("Frame")
header.Size = UDim2.new(1,0,0,42)
header.BackgroundColor3 = Color3.fromRGB(39,48,68)
header.BorderSizePixel = 0
header.Parent = panel
corner(header,10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,-125,1,0)
title.Position = UDim2.fromOffset(11,0)
title.BackgroundTransparency = 1
title.Text = "AGARIC TOUCH PRO"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.Active = true
title.Parent = header

local smaller = makeButton(
    header,"A−",
    UDim2.fromOffset(27,27),
    UDim2.new(1,-102,0,7),
    Color3.fromRGB(75,85,110)
)

local bigger = makeButton(
    header,"A+",
    UDim2.fromOffset(27,27),
    UDim2.new(1,-70,0,7),
    Color3.fromRGB(75,85,110)
)

local hide = makeButton(
    header,"×",
    UDim2.fromOffset(27,27),
    UDim2.new(1,-36,0,7),
    Color3.fromRGB(165,65,70)
)

smaller.Activated:Connect(function()
    local minScale = math.min(0.55,getMaxScale())
    scale.Scale = math.max(minScale,scale.Scale-0.10)
    clampUI(panel)
end)

bigger.Activated:Connect(function()
    scale.Scale = math.min(getMaxScale(),scale.Scale+0.10)
    clampUI(panel)
end)

-- POWER
local power = makeButton(
    panel,"POWER: ON",
    UDim2.new(1,-18,0,30),
    UDim2.fromOffset(9,49),
    Color3.fromRGB(35,140,90)
)

-- SCROLLABLE ACTION LIST
local scroll = Instance.new("ScrollingFrame")
scroll.Name = "ActionList"
scroll.Position = UDim2.fromOffset(9,87)
scroll.Size = UDim2.new(1,-18,1,-158)
scroll.BackgroundColor3 = Color3.fromRGB(27,32,46)
scroll.BackgroundTransparency = 0
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 7
scroll.ScrollBarImageColor3 = Color3.fromRGB(90,125,175)
scroll.ScrollingEnabled = true
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0,0,0,0)
scroll.Active = true
scroll.Parent = panel
corner(scroll,9)

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0,7)
padding.PaddingBottom = UDim.new(0,7)
padding.PaddingLeft = UDim.new(0,7)
padding.PaddingRight = UDim.new(0,7)
padding.Parent = scroll

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0,6)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = scroll

-- STATUS
local status = Instance.new("TextLabel")
status.Position = UDim2.new(0,9,1,-59)
status.Size = UDim2.new(1,-18,0,48)
status.BackgroundColor3 = Color3.fromRGB(40,47,63)
status.TextColor3 = Color3.fromRGB(225,230,240)
status.Text = "Ready."
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextWrapped = true
status.Parent = panel
corner(status,7)

local function say(message)
    status.Text = message
end


-- =================================================
-- VIRUS NOCLIP (LOCAL COLLISION TOGGLE)
-- =================================================
-- This detects parts whose own name or an ancestor's name contains one
-- of these words. It cannot bypass server-side virus/position checks.
local virusKeywords = {"virus", "spike", "thorn", "hazard"}

local function isVirusPart(part)
    if not part:IsA("BasePart") then
        return false
    end

    local current = part
    while current and current ~= workspace do
        -- Never change player character parts.
        if current:IsA("Model") and Players:GetPlayerFromCharacter(current) then
            return false
        end

        local objectName = string.lower(current.Name)
        for _, keyword in ipairs(virusKeywords) do
            if string.find(objectName, keyword, 1, true) then
                return true
            end
        end

        current = current.Parent
    end

    return false
end

local function applyVirusNoClip(part)
    if not virusNoClipEnabled or not part or not part.Parent then
        return false
    end

    if not isVirusPart(part) then
        return false
    end

    if not virusPartRecords[part] then
        local okCollide, oldCollide = pcall(function()
            return part.CanCollide
        end)
        local okTouch, oldTouch = pcall(function()
            return part.CanTouch
        end)

        if not okCollide then
            return false
        end

        virusPartRecords[part] = {
            CanCollide = oldCollide,
            CanTouch = okTouch and oldTouch or nil,
        }
    end

    pcall(function()
        part.CanCollide = false
    end)
    pcall(function()
        part.CanTouch = false
    end)

    return true
end

local function scanVirusParts()
    if not virusNoClipEnabled then
        return 0
    end

    local count = 0
    for _, object in ipairs(workspace:GetDescendants()) do
        if object:IsA("BasePart") and applyVirusNoClip(object) then
            count += 1
        end
    end

    virusPartsFound = count
    return count
end

local function restoreVirusParts()
    virusNoClipEnabled = false

    for part, original in pairs(virusPartRecords) do
        if part and part.Parent then
            pcall(function()
                part.CanCollide = original.CanCollide
            end)

            if original.CanTouch ~= nil then
                pcall(function()
                    part.CanTouch = original.CanTouch
                end)
            end
        end
    end

    virusPartRecords = setmetatable({}, {__mode = "k"})
    virusPartsFound = 0
end

local function toggleVirusNoClip()
    if not enabled then
        say("Turn POWER ON first.")
        return
    end

    if virusNoClipEnabled then
        restoreVirusParts()
        say("Virus NoClip OFF - original collision restored.")
    else
        virusNoClipEnabled = true
        local count = scanVirusParts()

        if count > 0 then
            say("Virus NoClip ON - " .. count .. " matching parts.")
        else
            say("No virus-named parts found. Detection may need game names.")
        end
    end
end

-- FLOATING AG ICON
local opener = makeButton(
    gui,"AG",
    UDim2.fromOffset(50,50),
    UDim2.fromOffset(12,55),
    Color3.fromRGB(35,125,210)
)
round = corner
round(opener,25)
opener.Visible = false

-- =================================================
-- DRAG HANDLING FOR PANEL AND FLOATING ICON
-- =================================================

local drag = nil

local function beginDrag(handle,target,input,onTap)
    if input.UserInputType ~= Enum.UserInputType.Touch
        and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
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
    beginDrag(title,panel,input,nil)
end)

opener.InputBegan:Connect(function(input)
    beginDrag(opener,opener,input,function()
        panel.Position = UDim2.fromOffset(
            opener.Position.X.Offset,
            opener.Position.Y.Offset
        )

        clampUI(panel)
        panel.Visible = true
        opener.Visible = false
    end)
end)

UIS.InputChanged:Connect(function(input)
    local d = drag
    if not d then return end

    local matches =
        input == d.input
        or (
            d.input.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement
        )

    if not matches then return end

    local delta = input.Position-d.start

    if math.abs(delta.X)+math.abs(delta.Y)>7 then
        d.moved = true
    end

    if d.moved then
        local x = d.origin.X.Offset+delta.X
        local y = d.origin.Y.Offset+delta.Y

        local target = d.target
        local camera = workspace.CurrentCamera

        if camera then
            local v = camera.ViewportSize
            local size = target.AbsoluteSize

            x = math.clamp(x,0,math.max(0,v.X-size.X))
            y = math.clamp(y,0,math.max(0,v.Y-size.Y))

            target.Position = UDim2.fromOffset(x,y)
        end
    end
end)

UIS.InputEnded:Connect(function(input)
    local d = drag
    if not d then return end

    local matches =
        input == d.input
        or (
            d.input.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseButton1
        )

    if not matches then return end

    drag = nil

    if not d.moved and d.onTap then
        d.onTap()
    end
end)

-- =================================================
-- FEED SYSTEM
-- =================================================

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

    task.delay(FEED_HOLD,function()
        if feedToken == token and feedMode == "pulse" then
            setFeed(false)
            feedMode = "off"
            say("Quick Feed finished.")
        end
    end)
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
end

local function toggleFastFeed()
    if not enabled then return end

    if feedMode == "fast" then
        stopFeed()
        say("Fast Feed OFF")
        return
    end

    stopFeed()

    feedMode = "fast"
    feedToken += 1

    local token = feedToken
    say("Fast Feed ON - repeated pulses.")

    task.spawn(function()
        while enabled
            and feedMode == "fast"
            and feedToken == token
            and not destroyed do

            setFeed(true)
            task.wait(FEED_HOLD)

            if feedToken ~= token or feedMode ~= "fast" then
                break
            end

            setFeed(false)
            task.wait(FEED_GAP)
        end

        if feedToken == token and feedMode == "fast" then
            stopFeed()
        end
    end)
end

-- =================================================
-- SPLIT SYSTEM
-- =================================================

local function quickSplit()
    if not enabled or splitBusy then return end

    sendAction("Split")
    say("Quick Split request sent.")
end

local function multiSplit(count)
    if not enabled or splitBusy then return end

    splitBusy = true

    task.spawn(function()
        for i=1,count do
            if not enabled or destroyed then break end

            sendAction("Split")

            if i<count then
                task.wait(MULTI_DELAY)
            end
        end

        splitBusy = false
        say(count.."X Split requests sent.")
    end)
end

local function toggleSplitLoop()
    if not enabled then return end

    if splitLoop then
        splitLoop = false
        splitToken += 1
        say("Split Loop OFF")
        return
    end

    splitLoop = true
    splitToken += 1

    local token = splitToken
    say("Split Loop ON")

    task.spawn(function()
        while splitLoop
            and enabled
            and splitToken == token
            and not destroyed do

            sendAction("Split")
            task.wait(SPLIT_LOOP_DELAY)
        end
    end)
end

-- =================================================
-- SPEED AND MERGE
-- =================================================

local function useSpeed()
    if not enabled then return end
    sendAction("Speed")
    say("Speed activation request sent.")
end

local function useMerge()
    if not enabled then return end
    sendAction("Merge")
    say("Merge activation request sent.")
end

local function buy(item)
    if not enabled then return end

    buyItem(item)
    say(item.." purchase request sent.")
end

-- =================================================
-- ACTION BUTTON BUILDER
-- =================================================

local function addAction(label,callback,color,order)
    local b = makeButton(
        scroll,
        label,
        UDim2.new(1,-4,0,43),
        UDim2.new(),
        color or Color3.fromRGB(48,91,145)
    )

    b.LayoutOrder = order
    b.TextSize = 13

    -- Some buttons are connected later so their visual state can
    -- update in the SAME callback. Avoid duplicate toggle handlers.
    if callback then
        b.Activated:Connect(callback)
    end

    return b
end

local feedLockButton
local fastFeedButton
local splitLoopButton
local virusNoClipButton

addAction("QUICK SPLIT",quickSplit,
    Color3.fromRGB(190,100,40),1)

addAction("QUICK FEED",quickFeed,
    Color3.fromRGB(165,125,35),2)

addAction("2X SPLIT",function() multiSplit(2) end,nil,3)
addAction("3X SPLIT",function() multiSplit(3) end,nil,4)
addAction("4X SPLIT",function() multiSplit(4) end,nil,5)
addAction("5X SPLIT",function() multiSplit(5) end,nil,6)

-- These three toggle buttons are connected ONCE below,
-- after updateStates() is defined.
feedLockButton = addAction("FEED LOCK: OFF",nil,
    Color3.fromRGB(40,125,90),7)

fastFeedButton = addAction("FAST FEED: OFF",nil,
    Color3.fromRGB(105,75,145),8)

splitLoopButton = addAction("SPLIT LOOP: OFF",nil,
    Color3.fromRGB(105,75,145),9)

virusNoClipButton = addAction("VIRUS NOCLIP: OFF",nil,
    Color3.fromRGB(115,85,155),10)

addAction("BUY SPEED",function()
    buy("Speed")
end,Color3.fromRGB(45,105,155),11)

addAction("USE SPEED",useSpeed,
    Color3.fromRGB(35,135,170),12)

addAction("BUY MERGE",function()
    buy("Merge")
end,Color3.fromRGB(45,105,155),13)

addAction("USE MERGE",useMerge,
    Color3.fromRGB(35,135,170),14)

addAction("STOP ALL",function()
    stopFeed()

    splitLoop = false
    splitToken += 1
    restoreVirusParts()

    feedLockButton.Text = "FEED LOCK: OFF"
    fastFeedButton.Text = "FAST FEED: OFF"
    splitLoopButton.Text = "SPLIT LOOP: OFF"

    feedLockButton.BackgroundColor3 = Color3.fromRGB(40,125,90)
    fastFeedButton.BackgroundColor3 = Color3.fromRGB(105,75,145)
    splitLoopButton.BackgroundColor3 = Color3.fromRGB(105,75,145)
    virusNoClipButton.Text = "VIRUS NOCLIP: OFF"
    virusNoClipButton.BackgroundColor3 = Color3.fromRGB(115,85,155)

    say("Repeating actions stopped; NoClip restored.")
end,Color3.fromRGB(155,65,70),15)

-- Update toggle button labels.
local function updateStates()
    feedLockButton.Text =
        feedMode == "lock" and "FEED LOCK: ON" or "FEED LOCK: OFF"

    fastFeedButton.Text =
        feedMode == "fast" and "FAST FEED: ON" or "FAST FEED: OFF"

    splitLoopButton.Text =
        splitLoop and "SPLIT LOOP: ON" or "SPLIT LOOP: OFF"

    feedLockButton.BackgroundColor3 =
        feedMode == "lock" and Color3.fromRGB(35,145,90)
        or Color3.fromRGB(40,125,90)

    fastFeedButton.BackgroundColor3 =
        feedMode == "fast" and Color3.fromRGB(35,145,90)
        or Color3.fromRGB(105,75,145)

    splitLoopButton.BackgroundColor3 =
        splitLoop and Color3.fromRGB(35,145,90)
        or Color3.fromRGB(105,75,145)

    virusNoClipButton.Text = virusNoClipEnabled
        and "VIRUS NOCLIP: ON" or "VIRUS NOCLIP: OFF"

    virusNoClipButton.BackgroundColor3 = virusNoClipEnabled
        and Color3.fromRGB(35,145,90)
        or Color3.fromRGB(115,85,155)
end

-- Each toggle has exactly ONE Activated connection.
feedLockButton.Activated:Connect(function()
    toggleFeedLock()
    updateStates()
end)

fastFeedButton.Activated:Connect(function()
    toggleFastFeed()
    updateStates()
end)

splitLoopButton.Activated:Connect(function()
    toggleSplitLoop()
    updateStates()
end)

virusNoClipButton.Activated:Connect(function()
    toggleVirusNoClip()
    updateStates()
end)

-- POWER
power.Activated:Connect(function()
    enabled = not enabled

    if not enabled then
        stopFeed()

        splitLoop = false
        splitToken += 1
        restoreVirusParts()

        power.Text = "POWER: OFF"
        power.BackgroundColor3 = Color3.fromRGB(165,65,70)
        say("Automation stopped.")
    else
        power.Text = "POWER: ON"
        power.BackgroundColor3 = Color3.fromRGB(35,140,90)
        say("Controls enabled.")
    end

    updateStates()
end)

-- HIDE MENU
hide.Activated:Connect(function()
    panel.Visible = false

    opener.Position = UDim2.fromOffset(
        panel.Position.X.Offset,
        panel.Position.Y.Offset
    )

    clampUI(opener)
    opener.Visible = true
end)

-- STOP REPEATING ON SCRIPT REMOVAL
-- Newly spawned virus parts are handled while NoClip is enabled.
virusAddedConnection = workspace.DescendantAdded:Connect(function(object)
    if not virusNoClipEnabled or not object:IsA("BasePart") then
        return
    end

    task.defer(function()
        if virusNoClipEnabled and object.Parent then
            applyVirusNoClip(object)
        end
    end)
end)

-- Periodic rescan catches parts whose virus-named ancestor is assigned later.
task.spawn(function()
    while gui.Parent and not destroyed do
        if enabled and virusNoClipEnabled then
            scanVirusParts()
            updateStates()
        end
        task.wait(2)
    end
end)

gui.Destroying:Connect(function()
    destroyed = true
    stopFeed()
    splitLoop = false
    splitToken += 1
    restoreVirusParts()

    if virusAddedConnection then
        virusAddedConnection:Disconnect()
        virusAddedConnection = nil
    end
end)

print("[Agaric Touch Pro V8 + Virus NoClip] Loaded.")
say("Ready. Virus NoClip is OFF. Swipe to scroll.")
say("Ready. Swipe to scroll, drag title, use A+ / A-.")
