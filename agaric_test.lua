
-- AGARIC TOUCH 
-- Delta

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

-- Cleanup
local old = pg:FindFirstChild("AgaricTouchPro")
if old then old:Destroy() end

-- Confirmed game RemoteEvent
local Event = RS:WaitForChild("Gameplay")
    :WaitForChild("Network")
    :WaitForChild("Input_Action")

assert(Event:IsA("RemoteEvent"), "Input_Action is not a RemoteEvent")

-- Settings
local FEED_HOLD = 0.07
local FEED_GAP = 0.06
local MULTI_DELAY = 0.07
local SPLIT_LOOP_DELAY = 0.30

local enabled = true
local feedMode = "off"
local feedActive = false
local feedToken = 0
local splitLoop = false
local splitToken = 0
local splitBusy = false

-- Helpers
local function send(action)
    local ok, err = pcall(function()
        Event:FireServer(action)
    end)

    if not ok then
        warn("[Agaric V5] " .. tostring(err))
    end

    return ok
end

local gui = Instance.new("ScreenGui")
gui.Name = "AgaricTouchPro"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = pg

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(300, 400)
panel.Position = UDim2.fromOffset(12, 55)
panel.BackgroundColor3 = Color3.fromRGB(19, 23, 34)
panel.BorderSizePixel = 0
panel.Parent = gui

local scale = Instance.new("UIScale")
scale.Parent = panel

local function resize()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local v = camera.ViewportSize
    scale.Scale = math.clamp(
        math.min((v.X - 20)/300, (v.Y - 20)/400),
        0.55,
        1
    )
end

resize()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal(
        "ViewportSize"
    ):Connect(resize)
end

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function makeButton(parent, text, size, pos, color)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = color or Color3.fromRGB(48, 91, 145)
    b.BorderSizePixel = 0
    b.AutoButtonColor = true
    b.Parent = parent
    corner(b, 8)
    return b
end

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1,0,0,38)
header.BackgroundColor3 = Color3.fromRGB(39,47,65)
header.Active = true
header.Parent = panel
corner(header, 9)

local title = Instance.new("TextLabel")
title.Position = UDim2.fromOffset(11,0)
title.Size = UDim2.new(1,-55,1,0)
title.BackgroundTransparency = 1
title.Text = "AGARIC TOUCH PRO"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local hide = makeButton(
    header, "−",
    UDim2.fromOffset(29,28),
    UDim2.new(1,-34,0,5),
    Color3.fromRGB(170,65,70)
)

-- Floating show button
local opener = makeButton(
    gui, "AG",
    UDim2.fromOffset(48,48),
    UDim2.fromOffset(12,55),
    Color3.fromRGB(35,125,210)
)
opener.Visible = false
corner(opener,24)

-- Master switch
local power = makeButton(
    panel, "POWER: ON",
    UDim2.new(1,-20,0,30),
    UDim2.fromOffset(10,46),
    Color3.fromRGB(35,140,90)
)

-- Status
local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(10,362)
status.Size = UDim2.new(1,-20,0,28)
status.BackgroundColor3 = Color3.fromRGB(39,46,62)
status.TextColor3 = Color3.fromRGB(220,230,240)
status.Text = "Ready - actions connected."
status.TextSize = 10
status.Font = Enum.Font.Gotham
status.TextWrapped = true
status.Parent = panel
corner(status,7)

local function say(message)
    status.Text = message
end

-- Game action functions
local function stopFeed()
    feedToken += 1

    if feedActive then
        send("Eject_Stop")
        feedActive = false
    end

    feedMode = "off"
end

local function startFeed()
    if not feedActive then
        if send("Eject_Start") then
            feedActive = true
        end
    end
end

local function quickFeed()
    if not enabled or feedMode ~= "off" then
        return
    end

    feedMode = "pulse"
    feedToken += 1
    local token = feedToken

    startFeed()

    task.delay(FEED_HOLD, function()
        if feedToken == token and feedMode == "pulse" then
            stopFeed()
            say("Feed completed.")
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
        startFeed()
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

            startFeed()
            task.wait(FEED_HOLD)

            if feedToken ~= token then break end

            if feedActive then
                send("Eject_Stop")
                feedActive = false
            end

            task.wait(FEED_GAP)
        end
    end)

    say("Fast Feed ON")
end

local function quickSplit()
    if not enabled or splitBusy then return end

    splitBusy = true
    send("Split")
    say("Split sent.")

    task.delay(0.15,function()
        splitBusy = false
    end)
end

local function multiSplit(count)
    if not enabled or splitBusy then return end

    splitBusy = true

    task.spawn(function()
        for i = 1,count do
            if not enabled then break end

            send("Split")
            task.wait(MULTI_DELAY)
        end

        splitBusy = false
        say(count.."X Split sent.")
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

            send("Split")
            task.wait(SPLIT_LOOP_DELAY)
        end
    end)

    say("Split Loop ON")
end

-- Controls grid
local grid = Instance.new("Frame")
grid.Position = UDim2.fromOffset(10,84)
grid.Size = UDim2.new(1,-20,0,218)
grid.BackgroundTransparency = 1
grid.Parent = panel

local layout = Instance.new("UIGridLayout")
layout.CellSize = UDim2.fromOffset(137,38)
layout.CellPadding = UDim2.fromOffset(5,5)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = grid

local function addAction(label, callback, color, order)
    local b = makeButton(
        grid,
        label,
        UDim2.fromOffset(137,38),
        UDim2.new(),
        color
    )

    b.LayoutOrder = order
    b.Activated:Connect(callback)

    return b
end

addAction("QUICK SPLIT", quickSplit,
    Color3.fromRGB(190,100,40),1)

addAction("QUICK FEED", quickFeed,
    Color3.fromRGB(165,125,35),2)

addAction("2X SPLIT",function() multiSplit(2) end,
    Color3.fromRGB(125,75,80),3)

addAction("3X SPLIT",function() multiSplit(3) end,
    Color3.fromRGB(125,75,80),4)

addAction("4X SPLIT",function() multiSplit(4) end,
    Color3.fromRGB(125,75,80),5)

addAction("5X SPLIT",function() multiSplit(5) end,
    Color3.fromRGB(125,75,80),6)

addAction("FEED LOCK",toggleFeedLock,
    Color3.fromRGB(40,125,90),7)

addAction("FREEZE",function()
    say("Freeze action name not yet confirmed.")
end,Color3.fromRGB(35,105,160),8)

addAction("FIX MOUSE",function()
    say("Fix Mouse needs its game button binding.")
end,Color3.fromRGB(40,125,90),9)

addAction("SKINS",function()
    say("Open the game's skin menu normally.")
end,Color3.fromRGB(80,80,130),10)

-- Repeat controls
local fastButton = makeButton(
    panel,"FAST FEED: OFF",
    UDim2.fromOffset(137,30),
    UDim2.fromOffset(10,316),
    Color3.fromRGB(105,75,145)
)

local loopButton = makeButton(
    panel,"SPLIT LOOP: OFF",
    UDim2.fromOffset(137,30),
    UDim2.fromOffset(153,316),
    Color3.fromRGB(105,75,145)
)

fastButton.Activated:Connect(function()
    toggleFastFeed()

    if feedMode == "fast" then
        fastButton.Text = "FAST FEED: ON"
        fastButton.BackgroundColor3 = Color3.fromRGB(35,145,90)
    else
        fastButton.Text = "FAST FEED: OFF"
        fastButton.BackgroundColor3 = Color3.fromRGB(105,75,145)
    end
end)

loopButton.Activated:Connect(function()
    toggleSplitLoop()

    if splitLoop then
        loopButton.Text = "SPLIT LOOP: ON"
        loopButton.BackgroundColor3 = Color3.fromRGB(35,145,90)
    else
        loopButton.Text = "SPLIT LOOP: OFF"
        loopButton.BackgroundColor3 = Color3.fromRGB(105,75,145)
    end
end)

-- Master ON/OFF
power.Activated:Connect(function()
    enabled = not enabled

    if not enabled then
        stopFeed()
        splitLoop = false
        splitToken += 1

        fastButton.Text = "FAST FEED: OFF"
        loopButton.Text = "SPLIT LOOP: OFF"

        fastButton.BackgroundColor3 = Color3.fromRGB(105,75,145)
        loopButton.BackgroundColor3 = Color3.fromRGB(105,75,145)

        power.Text = "POWER: OFF"
        power.BackgroundColor3 = Color3.fromRGB(165,65,65)

        say("All automation stopped.")
    else
        power.Text = "POWER: ON"
        power.BackgroundColor3 = Color3.fromRGB(35,140,90)

        say("Ready.")
    end
end)

-- Hide / show
hide.Activated:Connect(function()
    panel.Visible = false
    opener.Visible = true
end)

opener.Activated:Connect(function()
    panel.Visible = true
    opener.Visible = false
end)

-- Drag from header
local function beginDrag(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then

        dragging = true
        dragInput = input
        dragStart = input.Position
        dragOrigin = panel.Position
    end
end

header.InputBegan:Connect(beginDrag)
title.InputBegan:Connect(beginDrag)

UIS.InputChanged:Connect(function(input)
    if not dragging then return end

    if input == dragInput
        or input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement then

        local delta = input.Position - dragStart
        local camera = workspace.CurrentCamera
        if not camera then return end

        local s = scale.Scale
        local maxX = math.max(0,camera.ViewportSize.X-panel.AbsoluteSize.X)
        local maxY = math.max(0,camera.ViewportSize.Y-panel.AbsoluteSize.Y)

        local x = math.clamp(
            dragOrigin.X.Offset + delta.X,
            0,maxX
        )

        local y = math.clamp(
            dragOrigin.Y.Offset + delta.Y,
            0,maxY
        )

        panel.Position = UDim2.fromOffset(x,y)
    end
end)

UIS.InputEnded:Connect(function(input)
    if input == dragInput then
        dragging = false
        dragInput = nil
    end
end)

gui.Destroying:Connect(function()
    stopFeed()
    splitLoop = false
    splitToken += 1
end)

print("[Agaric Touch Pro V5] Loaded.")
say("Connected to Input_Action.")
