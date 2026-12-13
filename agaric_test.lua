
--[[
 AGARIC.IO TOUCH PRO
 iPad / Delta executor
 Screenshot-calibrated GUI button locator.

 Uses visible game GUI buttons at the positions in your screenshot.
 No purchase bypasses, remote guessing, or memory offsets.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Clean up previous version
local old = playerGui:FindFirstChild("AgaricTouchPro")
if old then old:Destroy() end

local active = true
local fastFeed = false
local dragging = false
local dragInput
local dragStart
local dragOrigin
local feedTask = 0

-- Screenshot coordinates (1147 x 808).
-- These are screen ratios, not memory offsets.
local targets = {
    SPLIT       = {0.854, 0.899},
    FEED        = {0.942, 0.794},
    FREEZE      = {0.943, 0.900},
    FEED_LOCK   = {0.870, 0.779},
    FIX_MOUSE   = {0.685, 0.876},
    MULTI_2X    = {0.854, 0.669},
    MULTI_3X    = {0.785, 0.712},
    MULTI_4X    = {0.713, 0.670},
    MULTI_5X    = {0.710, 0.586},
    MENU        = {0.980, 0.035},
}

-- GUI helpers
local function make(class, properties, parent)
    local obj = Instance.new(class)

    for key, value in pairs(properties) do
        obj[key] = value
    end

    obj.Parent = parent
    return obj
end

local gui = make("ScreenGui", {
    Name = "AgaricTouchPro",
    ResetOnSpawn = false,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local panel = make("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(266, 388),
    Position = UDim2.new(0, 15, 0, 90),
    BackgroundColor3 = Color3.fromRGB(23, 26, 37),
    BorderSizePixel = 0,
    Active = true,
}, gui)

make("UICorner", {
    CornerRadius = UDim.new(0, 12)
}, panel)

make("UIStroke", {
    Color = Color3.fromRGB(65, 105, 160),
    Thickness = 1.5
}, panel)

local header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 40),
    BackgroundColor3 = Color3.fromRGB(39, 47, 65),
    BorderSizePixel = 0,
    Active = true,
}, panel)

make("UICorner", {
    CornerRadius = UDim.new(0, 12)
}, header)

make("TextLabel", {
    Size = UDim2.new(1, -90, 1, 0),
    Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1,
    Text = "AGARIC TOUCH PRO",
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextColor3 = Color3.new(1, 1, 1),
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local function makeButton(parent, text, position, size, color)
    local b = make("TextButton", {
        Text = text,
        Position = position,
        Size = size,
        BackgroundColor3 = color,
        TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        BorderSizePixel = 0,
        AutoButtonColor = true,
    }, parent)

    make("UICorner", {
        CornerRadius = UDim.new(0, 8)
    }, b)

    return b
end

local hideButton = makeButton(
    header, "−",
    UDim2.new(1, -38, 0, 6),
    UDim2.fromOffset(30, 28),
    Color3.fromRGB(165, 65, 70)
)

local powerButton = makeButton(
    panel, "POWER: ON",
    UDim2.new(0, 9, 0, 47),
    UDim2.new(1, -18, 0, 29),
    Color3.fromRGB(35, 140, 90)
)

local grid = make("Frame", {
    Position = UDim2.fromOffset(9, 84),
    Size = UDim2.new(1, -18, 0, 217),
    BackgroundTransparency = 1,
}, panel)

make("UIGridLayout", {
    CellSize = UDim2.fromOffset(119, 37),
    CellPadding = UDim2.fromOffset(5, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, grid)

local status = make("TextLabel", {
    Position = UDim2.fromOffset(9, 349),
    Size = UDim2.new(1, -18, 0, 29),
    BackgroundColor3 = Color3.fromRGB(40, 46, 62),
    TextColor3 = Color3.fromRGB(220, 230, 240),
    Text = "Ready - waiting for game controls.",
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextWrapped = true,
}, panel)

make("UICorner", {
    CornerRadius = UDim.new(0, 7)
}, status)

local spamButton = makeButton(
    panel, "FAST FEED: OFF",
    UDim2.fromOffset(9, 307),
    UDim2.new(1, -18, 0, 30),
    Color3.fromRGB(100, 75, 150)
)

local openButton = makeButton(
    gui, "AG",
    UDim2.new(0, 15, 0, 90),
    UDim2.fromOffset(50, 50),
    Color3.fromRGB(35, 125, 210)
)
openButton.Visible = false
make("UICorner", {
    CornerRadius = UDim.new(1, 0)
}, openButton)

local function setStatus(message)
    status.Text = message
end

-- Find the actual game GuiButton at a screen position.
local function getButtonAt(x, y)
    local ok, objects = pcall(function()
        return playerGui:GetGuiObjectsAtPosition(
            math.floor(x),
            math.floor(y)
        )
    end)

    if not ok then
        return nil
    end

    for _, obj in ipairs(objects) do
        local current = obj

        while current and current ~= playerGui do
            if current:IsA("GuiButton")
                and not gui:IsAncestorOf(current) then
                return current
            end

            current = current.Parent
        end
    end

    return nil
end

-- Try coordinate variations to account for iPad safe-area insets.
local function findTarget(name)
    local ratio = targets[name]
    if not ratio then
        return nil
    end

    local camera = workspace.CurrentCamera
    if not camera then return nil end

    local view = camera.ViewportSize
    local topLeft, bottomRight = GuiService:GetGuiInset()

    local screenWidth = view.X + topLeft.X + bottomRight.X
    local screenHeight = view.Y + topLeft.Y + bottomRight.Y

    local sx = ratio[1] * screenWidth
    local sy = ratio[2] * screenHeight

    local points = {
        Vector2.new(sx - topLeft.X, sy - topLeft.Y),
        Vector2.new(sx, sy),
        Vector2.new(ratio[1] * view.X, ratio[2] * view.Y),
    }

    local shifts = {
        Vector2.new(0, 0),
        Vector2.new(-12, 0),
        Vector2.new(12, 0),
        Vector2.new(0, -12),
        Vector2.new(0, 12),
        Vector2.new(-18, -18),
        Vector2.new(18, 18),
    }

    for _, point in ipairs(points) do
        for _, shift in ipairs(shifts) do
            local button = getButtonAt(
                point.X + shift.X,
                point.Y + shift.Y
            )

            if button then
                return button
            end
        end
    end

    return nil
end

-- Delta event support.
local function triggerButton(button)
    local signal = button.Activated

    -- Prefer an actual connected Activated event.
    if type(getconnections) == "function" then
        local ok, connections = pcall(getconnections, signal)

        if ok and #connections == 0 then
            signal = button.MouseButton1Click
            local ok2, connections2 = pcall(
                getconnections,
                signal
            )

            if ok2 and #connections2 == 0 then
                return false, "No event connection found."
            end
        end
    end

    if type(firesignal) == "function" then
        local ok = pcall(firesignal, signal)

        if ok then
            return true, "firesignal"
        end
    end

    -- Fallback to executor connection firing.
    if type(getconnections) == "function" then
        local ok, connections = pcall(
            getconnections,
            signal
        )

        if ok then
            for _, connection in ipairs(connections) do
                if connection.Enabled ~= false then
                    if type(connection.Fire) == "function" then
                        local fired = pcall(function()
                            connection:Fire()
                        end)

                        if fired then
                            return true, "connection"
                        end
                    end
                end
            end
        end
    end

    return false, "Delta event function unavailable."
end

local function perform(name, quiet)
    if not active then
        if not quiet then
            setStatus("POWER is OFF.")
        end
        return false
    end

    local button = findTarget(name)

    if not button then
        if not quiet then
            setStatus(name .. ": no game button found at screenshot position.")
        end
        return false
    end

    local success, method = triggerButton(button)

    if success and not quiet then
        setStatus(name .. " sent: " .. button:GetFullName())
    elseif not success and not quiet then
        setStatus(name .. ": " .. method)
    end

    return success
end

-- Game control buttons
local controls = {
    {"SPLIT", "SPLIT"},
    {"FEED", "FEED"},
    {"FREEZE", "FREEZE"},
    {"FEED LOCK", "FEED_LOCK"},
    {"FIX MOUSE", "FIX_MOUSE"},
    {"MENU", "MENU"},
    {"2X SPLIT", "MULTI_2X"},
    {"3X SPLIT", "MULTI_3X"},
    {"4X SPLIT", "MULTI_4X"},
    {"5X SPLIT", "MULTI_5X"},
}

for index, definition in ipairs(controls) do
    local label = definition[1]
    local key = definition[2]

    local color = Color3.fromRGB(48, 92, 145)

    if key == "SPLIT" then
        color = Color3.fromRGB(190, 105, 40)
    elseif key == "FEED" then
        color = Color3.fromRGB(170, 135, 35)
    elseif key == "FREEZE" then
        color = Color3.fromRGB(35, 115, 180)
    elseif string.find(key, "MULTI", 1, true) then
        color = Color3.fromRGB(145, 75, 65)
    end

    local b = makeButton(
        grid,
        label,
        UDim2.new(),
        UDim2.fromOffset(119, 37),
        color
    )

    b.LayoutOrder = index

    b.Activated:Connect(function()
        perform(key, false)
    end)
end

-- Fast feed loop
local function stopFastFeed()
    fastFeed = false
    feedTask += 1

    spamButton.Text = "FAST FEED: OFF"
    spamButton.BackgroundColor3 =
        Color3.fromRGB(100, 75, 150)
end

spamButton.Activated:Connect(function()
    if not active then
        setStatus("Turn POWER ON first.")
        return
    end

    if fastFeed then
        stopFastFeed()
        setStatus("Fast Feed stopped.")
        return
    end

    fastFeed = true
    feedTask += 1

    local thisTask = feedTask

    spamButton.Text = "FAST FEED: ON"
    spamButton.BackgroundColor3 =
        Color3.fromRGB(35, 145, 90)

    task.spawn(function()
        while fastFeed and active
            and thisTask == feedTask
            and gui.Parent do

            perform("FEED", true)
            task.wait(0.15)
        end
    end)

    setStatus("Fast Feed enabled.")
end)

-- Master switch
powerButton.Activated:Connect(function()
    active = not active

    if active then
        powerButton.Text = "POWER: ON"
        powerButton.BackgroundColor3 =
            Color3.fromRGB(35, 140, 90)

        setStatus("Shortcuts enabled.")
    else
        stopFastFeed()

        powerButton.Text = "POWER: OFF"
        powerButton.BackgroundColor3 =
            Color3.fromRGB(165, 65, 70)

        setStatus("All shortcuts disabled.")
    end
end)

-- Hide / show
hideButton.Activated:Connect(function()
    panel.Visible = false
    openButton.Position = UDim2.new(
        0,
        panel.Position.X.Offset,
        0,
        panel.Position.Y.Offset
    )
    openButton.Visible = true
end)

openButton.Activated:Connect(function()
    panel.Visible = true
    openButton.Visible = false
end)

-- Drag using the header on touch or mouse.
local function startDrag(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then

        dragging = true
        dragInput = input
        dragStart = input.Position
        dragOrigin = panel.Position
    end
end

header.InputBegan:Connect(startDrag)

UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end

    if input == dragInput
        or input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement then

        local delta = input.Position - dragStart

        local camera = workspace.CurrentCamera
        if not camera then return end

        local maxX = math.max(
            0,
            camera.ViewportSize.X - panel.AbsoluteSize.X
        )

        local maxY = math.max(
            0,
            camera.ViewportSize.Y - panel.AbsoluteSize.Y
        )

        local x = math.clamp(
            dragOrigin.X.Offset + delta.X,
            0,
            maxX
        )

        local y = math.clamp(
            dragOrigin.Y.Offset + delta.Y,
            0,
            maxY
        )

        panel.Position = UDim2.new(0, x, 0, y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input == dragInput then
        dragging = false
        dragInput = nil
    end
end)

-- Stop repeat loops on cleanup.
gui.Destroying:Connect(function()
    stopFastFeed()
end)

print("[AgaricTouchPro] Loaded successfully.")
setStatus("Loaded. Tap a control to test.")
