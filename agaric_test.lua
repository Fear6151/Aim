
-- AGARIC TOUCH

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local old = pg:FindFirstChild("AgaricTouchPro")
if old then old:Destroy() end

local network = RS:WaitForChild("Gameplay"):WaitForChild("Network")
local InputAction = network:WaitForChild("Input_Action")
local BuyItemEvent = network:WaitForChild("BuyItemEvent")

assert(InputAction:IsA("RemoteEvent"))
assert(BuyItemEvent:IsA("RemoteEvent"))

-- Configuration
local FEED_HOLD = 0.10
local FEED_GAP = 0.06
local SPLIT_DELAY = 0.09
local SPLIT_LOOP_DELAY = 0.35

local enabled = true
local feedMode = "off"
local feedToken = 0
local feedHeld = false
local splitLoop = false
local splitToken = 0
local splitBusy = false
local destroyed = false

-- Remote requests
local function sendAction(action)
    local ok, err = pcall(function()
        InputAction:FireServer(action)
    end)

    if not ok then
        warn("[Agaric V7] Input error:", err)
    end

    return ok
end

local function buyItem(item)
    if not enabled then return false end

    local ok, err = pcall(function()
        BuyItemEvent:FireServer(item, 1)
    end)

    if not ok then
        warn("[Agaric V7] Purchase error:", err)
    end

    return ok
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "AgaricTouchPro"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = pg

local function round(obj, radius)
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
    b.TextSize = 11
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = color
    b.BorderSizePixel = 0
    b.AutoButtonColor = true
    b.Parent = parent
    round(b, 8)
    return b
end

local panel = Instance.new("Frame")
panel.Name = "Main"
panel.Size = UDim2.fromOffset(300,385)
panel.Position = UDim2.fromOffset(12,55)
panel.BackgroundColor3 = Color3.fromRGB(19,23,34)
panel.BorderSizePixel = 0
panel.Parent = gui
round(panel, 12)

local header = Instance.new("Frame")
header.Size = UDim2.new(1,0,0,36)
header.BackgroundColor3 = Color3.fromRGB(39,47,65)
header.Active = true
header.Parent = panel
round(header, 9)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,-50,1,0)
title.Position = UDim2.fromOffset(10,0)
title.BackgroundTransparency = 1
title.Text = "AGARIC TOUCH PRO V7"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.Active = true
title.Parent = header

local hide = makeButton(
    header, "−",
    UDim2.fromOffset(29,27),
    UDim2.new(1,-34,0,4),
    Color3.fromRGB(165,65,70)
)

local opener = makeButton(
    gui, "AG",
    UDim2.fromOffset(49,49),
    UDim2.fromOffset(12,55),
    Color3.fromRGB(35,125,210)
)
round(opener,25)
opener.Visible = false

local power = makeButton(
    panel, "POWER: ON",
    UDim2.new(1,-18,0,27),
    UDim2.fromOffset(9,42),
    Color3.fromRGB(35,140,90)
)

local grid = Instance.new("Frame")
grid.Position = UDim2.fromOffset(9,76)
grid.Size = UDim2.new(1,-18,0,264)
grid.BackgroundTransparency = 1
grid.Parent = panel

local layout = Instance.new("UIGridLayout")
layout.CellSize = UDim2.new(0.5,-2,0,34)
layout.CellPadding = UDim2.fromOffset(4,4)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = grid

local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(9,347)
status.Size = UDim2.new(1,-18,0,26)
status.BackgroundColor3 = Color3.fromRGB(40,47,63)
status.TextColor3 = Color3.fromRGB(225,230,240)
status.Text = "Connected to game actions."
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.TextWrapped = true
status.Parent = panel
round(status,7)

local function say(text)
    status.Text = text
end

-- ==================================================
-- DRAG SYSTEM
-- Works separately for panel and floating AG icon.
-- A short tap on AG opens the menu; dragging moves it.
-- ==================================================

local dragState = nil

local function clampPosition(target,x,y)
    local camera = workspace.CurrentCamera
    if not camera then return x,y end

    local v = camera.ViewportSize
    local w = target.AbsoluteSize.X
    local h = target.AbsoluteSize.Y

    x = math.clamp(x,0,math.max(0,v.X-w))
    y = math.clamp(y,0,math.max(0,v.Y-h))

    return x,y
end

local function attachDrag(handle,target,onTap)
    handle.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch
            and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
            return
        end

        dragState = {
            handle = handle,
            target = target,
            input = input,
            start = input.Position,
            origin = target.Position,
            moved = false,
            onTap = onTap
        }
    end)
end

-- Main title bar moves the entire menu.
attachDrag(title,panel,nil)

-- Floating AG button can be dragged while hidden.
attachDrag(opener,opener,function()
    panel.Visible = true
    opener.Visible = false
end)

UIS.InputChanged:Connect(function(input)
    local d = dragState
    if not d then return end

    local matching =
        input == d.input
        or (
            d.input.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement
        )

    if not matching then return end

    local delta = input.Position - d.start

    if math.abs(delta.X) + math.abs(delta.Y) > 6 then
        d.moved = true
    end

    if not d.moved then return end

    local x = d.origin.X.Offset + delta.X
    local y = d.origin.Y.Offset + delta.Y

    x,y = clampPosition(d.target,x,y)
    d.target.Position = UDim2.fromOffset(x,y)
end)

UIS.InputEnded:Connect(function(input)
    local d = dragState
    if not d then return end

    local matching =
        input == d.input
        or (
            d.input.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseButton1
        )

    if not matching then return end

    dragState = nil

    if not d.moved and d.onTap then
        d.onTap()
    end
end)

-- Keep both UI objects inside the screen after rotation.
local function clampUI()
    local camera = workspace.CurrentCamera
    if not camera then return end

    for _,obj in ipairs({panel,opener}) do
        local x,y = clampPosition(
            obj,
            obj.Position.X.Offset,
            obj.Position.Y.Offset
        )
        obj.Position = UDim2.fromOffset(x,y)
    end
end

if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal(
        "ViewportSize"
    ):Connect(clampUI)
end

-- ==================================================
-- VISIBILITY
-- ==================================================

hide.Activated:Connect(function()
    panel.Visible = false

    -- AG appears at the last menu position.
    opener.Position = UDim2.fromOffset(
        panel.Position.X.Offset,
        panel.Position.Y.Offset
    )

    opener.Visible = true
end)

-- ==================================================
-- FEED SYSTEM
-- ==================================================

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
        say("Stop other feed mode first.")
        return
    end

    feedToken += 1
    local token = feedToken

    feedMode = "pulse"
    setFeed(true)
    say("Quick Feed requested.")

    task.delay(FEED_HOLD,function()
        if feedToken == token and feedMode == "pulse" then
            setFeed(false)
            feedMode = "off"
            say("Feed stopped.")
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
        say("Feed Lock ON")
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

    task.spawn(function()
        while enabled
            and feedMode == "fast"
            and feedToken == token
            and gui.Parent do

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

    say("Fast Feed ON")
end

-- ==================================================
-- SPLIT SYSTEM
-- ==================================================

local function quickSplit()
    if not enabled or splitBusy then return end

    splitBusy = true
    sendAction("Split")
    say("Split requested.")

    task.delay(0.15,function()
        splitBusy = false
    end)
end

local function multiSplit(count)
    if not enabled or splitBusy then return end

    splitBusy = true

    task.spawn(function()
        for i = 1,count do
            if not enabled or destroyed then break end

            sendAction("Split")

            if i < count then
                task.wait(SPLIT_DELAY)
            end
        end

        splitBusy = false
        say(count.."X Split requested.")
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

    task.spawn(function()
        while splitLoop
            and enabled
            and splitToken == token
            and gui.Parent do

            sendAction("Split")
            task.wait(SPLIT_LOOP_DELAY)
        end
    end)

    say("Split Loop ON")
end

-- ==================================================
-- SPEED / MERGE
-- ==================================================

local function useSpeed()
    if enabled then
        sendAction("Speed")
        say("Speed activation requested.")
    end
end

local function useMerge()
    if enabled then
        sendAction("Merge")
        say("Merge activation requested.")
    end
end

local function buy(item)
    if not enabled then return end

    buyItem(item)
    say(item.." purchase request sent. Check game response.")
end

-- ==================================================
-- BUTTON BUILDING
-- ==================================================

local function add(label,callback,color,order)
    local b = makeButton(
        grid,
        label,
        UDim2.new(),
        UDim2.new(),
        color or Color3.fromRGB(48,91,145)
    )

    b.LayoutOrder = order
    b.Activated:Connect(callback)
    return b
end

add("QUICK SPLIT",quickSplit,Color3.fromRGB(190,100,40),1)
add("QUICK FEED",quickFeed,Color3.fromRGB(165,125,35),2)

add("2X SPLIT",function() multiSplit(2) end,nil,3)
add("3X SPLIT",function() multiSplit(3) end,nil,4)
add("4X SPLIT",function() multiSplit(4) end,nil,5)
add("5X SPLIT",function() multiSplit(5) end,nil,6)

add("FEED LOCK",toggleFeedLock,Color3.fromRGB(40,125,90),7)
add("FAST FEED",toggleFastFeed,Color3.fromRGB(105,75,145),8)
add("SPLIT LOOP",toggleSplitLoop,Color3.fromRGB(105,75,145),9)

add("BUY SPEED",function() buy("Speed") end,Color3.fromRGB(45,105,155),10)
add("USE SPEED",useSpeed,Color3.fromRGB(35,135,170),11)
add("BUY MERGE",function() buy("Merge") end,Color3.fromRGB(45,105,155),12)
add("USE MERGE",useMerge,Color3.fromRGB(35,135,170),13)

-- ==================================================
-- MASTER POWER
-- ==================================================

power.Activated:Connect(function()
    if enabled then
        stopFeed()

        splitLoop = false
        splitToken += 1
        enabled = false

        power.Text = "POWER: OFF"
        power.BackgroundColor3 = Color3.fromRGB(165,65,70)

        say("Automation stopped.")
    else
        enabled = true

        power.Text = "POWER: ON"
        power.BackgroundColor3 = Color3.fromRGB(35,140,90)

        say("Controls enabled.")
    end
end)

-- Cleanup
gui.Destroying:Connect(function()
    destroyed = true
    stopFeed()
    splitLoop = false
    splitToken += 1
end)

print("[Agaric Touch Pro V7] Loaded.")
say("Ready. Drag the title or floating AG icon.")
