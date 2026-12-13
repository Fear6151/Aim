--[[
    Omar Hub
    Credit: Made by Omar
    
--]]

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace        = game:GetService("Workspace")
local Camera           = Workspace.CurrentCamera
local LocalPlayer      = Players.LocalPlayer

-- ============ CONFIG ============
local Config = {
    ESP = {
        Enabled      = true,
        ShowName     = true,
        ShowDistance = true,
        ShowHealth   = true,
        ShowBox      = true,
        TeamCheck    = false,
        WallCheck    = true, 
        MaxBoxPixels = 1200,
    },
    Aimbot = {
        Enabled    = true,
        FOV        = 150,
        TargetPart = "Head",
        TeamCheck  = true,
        MaxDist    = 1000,
        Smoothness = 100,
        LockMode   = "Hold Mouse",
    },
    SilentAim = {
        Enabled    = false,
        Strength   = 100,
        FOV        = 150,
        TeamCheck  = true,
        MaxDist    = 1000,
    },
    ToggleKey = Enum.KeyCode.RightShift,
}

local connections = {}
local function track(c) table.insert(connections, c); return c end

track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Camera = Workspace.CurrentCamera
end))

local function getViewportSize()
    local camera = Workspace.CurrentCamera or Camera
    return camera and camera.ViewportSize or Vector2.new(1920, 1080)
end

-- Convert both UDim2 scale and offset components before clamping. This prevents
-- bottom/right anchored controls from snapping toward (0, 0) on their first drag.
local function clampGuiPosition(guiObject, position)
    local viewport = getViewportSize()
    local size = guiObject.AbsoluteSize
    local width = size.X > 0 and size.X or guiObject.Size.X.Offset
    local height = size.Y > 0 and size.Y or guiObject.Size.Y.Offset
    local x = position.X.Scale * viewport.X + position.X.Offset
    local y = position.Y.Scale * viewport.Y + position.Y.Offset
    x = math.clamp(x, 0, math.max(0, viewport.X - width))
    y = math.clamp(y, 0, math.max(0, viewport.Y - height))
    return UDim2.fromOffset(x, y)
end

-- ============ UI ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "OmarHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 420, 0, 330)
Main.Position = UDim2.new(0.5, -210, 0.5, -165)
Main.BackgroundColor3 = Color3.fromRGB(15, 10, 20)
Main.BackgroundTransparency = 0
Main.BorderSizePixel = 0
Main.Active = false
Main.ClipsDescendants = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

local Stroke = Instance.new("UIStroke", Main)
Stroke.Color = Color3.fromRGB(140, 60, 220)
Stroke.Thickness = 1.5
Stroke.Transparency = 0.15

local BgImage = Instance.new("ImageLabel")
BgImage.Size = UDim2.new(1, 0, 1, 0)
BgImage.BackgroundTransparency = 1
BgImage.Image = "rbxassetid://78398641131333"
BgImage.ImageTransparency = 0.35
BgImage.ScaleType = Enum.ScaleType.Crop
BgImage.ZIndex = 0
BgImage.Parent = Main
Instance.new("UICorner", BgImage).CornerRadius = UDim.new(0, 10)

local BgOverlay = Instance.new("Frame")
BgOverlay.Size = UDim2.new(1, 0, 1, 0)
BgOverlay.BackgroundColor3 = Color3.fromRGB(10, 5, 18)
BgOverlay.BackgroundTransparency = 0.55
BgOverlay.BorderSizePixel = 0
BgOverlay.ZIndex = 0
BgOverlay.Parent = Main
Instance.new("UICorner", BgOverlay).CornerRadius = UDim.new(0, 10)

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 34)
TitleBar.BackgroundColor3 = Color3.fromRGB(30, 15, 45)
TitleBar.BackgroundTransparency = 0.15
TitleBar.BorderSizePixel = 0
TitleBar.Active = true
TitleBar.ZIndex = 2
TitleBar.Parent = Main
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 10)

local DragHandle = Instance.new("Frame")
DragHandle.Size = UDim2.new(0, 60, 0, 4)
DragHandle.Position = UDim2.new(0.5, -30, 0, 4)
DragHandle.BackgroundColor3 = Color3.fromRGB(150, 90, 230)
DragHandle.BorderSizePixel = 0
DragHandle.ZIndex = 3
DragHandle.Parent = TitleBar
Instance.new("UICorner", DragHandle).CornerRadius = UDim.new(1, 0)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -110, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 6)
Title.BackgroundTransparency = 1
Title.Text = "Omar Hub"
Title.TextColor3 = Color3.fromRGB(200, 130, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 3
Title.Parent = TitleBar

local BtnRow = Instance.new("Frame")
BtnRow.Size = UDim2.new(0, 54, 0, 24)
BtnRow.Position = UDim2.new(1, -60, 0.5, -12)
BtnRow.BackgroundTransparency = 1
BtnRow.ZIndex = 3
BtnRow.Parent = TitleBar

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 24, 0, 24)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(50, 25, 70)
ToggleBtn.Text = "–"
ToggleBtn.TextColor3 = Color3.fromRGB(220, 180, 255)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 15
ToggleBtn.BorderSizePixel = 0
ToggleBtn.ZIndex = 4
ToggleBtn.Parent = BtnRow
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Position = UDim2.new(0, 30, 0, 0)
CloseBtn.BackgroundColor3 = Color3.fromRGB(70, 20, 40)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 150, 180)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.BorderSizePixel = 0
CloseBtn.ZIndex = 4
CloseBtn.Parent = BtnRow
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

local function makeDraggable(button, onTap)
    local dragging, moved, dragStart, startPos = false, false, nil, nil
    local function clampToViewport(pos)
        return clampGuiPosition(button, pos)
    end
    track(button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging, moved, dragStart, startPos = true, false, input.Position, button.Position
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            local d = input.Position - dragStart
            if math.abs(d.X) > 3 or math.abs(d.Y) > 3 then moved = true end
            button.Position = clampToViewport(UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y))
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            if not moved and onTap then onTap() end
            dragging, moved = false, false
        end
    end))
end

local FloatPill = Instance.new("TextButton")
FloatPill.Size = UDim2.new(0, 72, 0, 28)
FloatPill.Position = UDim2.new(0, 14, 1, -80)
FloatPill.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
FloatPill.Text = "OMAR"
FloatPill.TextColor3 = Color3.fromRGB(180, 100, 240)
FloatPill.Font = Enum.Font.GothamBold
FloatPill.TextSize = 12
FloatPill.BorderSizePixel = 0
FloatPill.AutoButtonColor = false
FloatPill.Active = true
FloatPill.ZIndex = 500
FloatPill.Visible = false
FloatPill.Parent = ScreenGui
Instance.new("UICorner", FloatPill).CornerRadius = UDim.new(0, 6)
local PillStroke = Instance.new("UIStroke", FloatPill)
PillStroke.Color = Color3.fromRGB(150, 70, 220)
PillStroke.Thickness = 1.5

local AimPill = Instance.new("TextButton")
AimPill.Size = UDim2.new(0, 72, 0, 28)
AimPill.Position = UDim2.new(0, 14, 1, -46)
AimPill.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
AimPill.Text = "AIM: OFF"
AimPill.TextColor3 = Color3.fromRGB(200, 90, 120)
AimPill.Font = Enum.Font.GothamBold
AimPill.TextSize = 12
AimPill.BorderSizePixel = 0
AimPill.AutoButtonColor = false
AimPill.Active = true
AimPill.ZIndex = 500
AimPill.Visible = false
AimPill.Parent = ScreenGui
Instance.new("UICorner", AimPill).CornerRadius = UDim.new(0, 6)
local AimStroke = Instance.new("UIStroke", AimPill)
AimStroke.Color = Color3.fromRGB(200, 60, 100)
AimStroke.Thickness = 1.5

local function refreshAimPill()
    if Config.Aimbot.Enabled then
        AimPill.Text = "AIM: ON"
        AimPill.TextColor3 = Color3.fromRGB(120, 255, 160)
        AimStroke.Color = Color3.fromRGB(80, 220, 130)
    else
        AimPill.Text = "AIM: OFF"
        AimPill.TextColor3 = Color3.fromRGB(200, 90, 120)
        AimStroke.Color = Color3.fromRGB(200, 60, 100)
    end
end
refreshAimPill()

makeDraggable(FloatPill, function()
    Main.Visible = true
    FloatPill.Visible = false
    AimPill.Visible = false
end)

makeDraggable(AimPill, function()
    Config.Aimbot.Enabled = not Config.Aimbot.Enabled
    refreshAimPill()
end)

do
    local dragging, dragStart, startPos = false, nil, nil
    track(TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, input.Position, Main.Position
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local delta = input.Position - dragStart
        local candidate = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
        Main.Position = clampGuiPosition(Main, candidate)
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

local TabsRail = Instance.new("Frame")
TabsRail.Size = UDim2.new(0, 80, 1, -46)
TabsRail.Position = UDim2.new(0, 6, 0, 40)
TabsRail.BackgroundColor3 = Color3.fromRGB(20, 12, 30)
TabsRail.BackgroundTransparency = 0.2
TabsRail.BorderSizePixel = 0
TabsRail.ZIndex = 2
TabsRail.Parent = Main
Instance.new("UICorner", TabsRail).CornerRadius = UDim.new(0, 8)

local function makeSideTab(name, order, total)
    local tab = Instance.new("TextButton")
    tab.Size = UDim2.new(1, -8, 0, 32)
    tab.Position = UDim2.new(0, 4, 0, 6 + (order - 1) * 36)
    tab.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
    tab.BackgroundTransparency = 0.15
    tab.Text = name
    tab.Active = true
    tab.TextColor3 = Color3.fromRGB(220, 190, 255)
    tab.Font = Enum.Font.GothamBold
    tab.TextSize = 12
    tab.BorderSizePixel = 0
    tab.ZIndex = 3
    tab.Parent = TabsRail
    Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 6)
    return tab
end
local AimTabBtn = makeSideTab("Combat", 1, 2)
local EspTabBtn = makeSideTab("ESP", 2, 2)

local Body = Instance.new("Frame")
Body.Size = UDim2.new(1, -102, 1, -52)
Body.Position = UDim2.new(0, 92, 0, 40)
Body.BackgroundTransparency = 1
Body.ZIndex = 2
Body.Parent = Main

local AimPage = Instance.new("ScrollingFrame")
AimPage.Size = UDim2.new(1, 0, 1, 0)
AimPage.BackgroundTransparency = 1
AimPage.BorderSizePixel = 0
AimPage.ScrollBarThickness = 3
AimPage.ScrollBarImageColor3 = Color3.fromRGB(140, 60, 220)
AimPage.CanvasSize = UDim2.new(0, 0, 0, 300)
AimPage.ZIndex = 3
AimPage.Active = true
AimPage.Parent = Body

local EspPage = Instance.new("ScrollingFrame")
EspPage.Size = UDim2.new(1, 0, 1, 0)
EspPage.BackgroundTransparency = 1
EspPage.BorderSizePixel = 0
EspPage.ScrollBarThickness = 3
EspPage.ScrollBarImageColor3 = Color3.fromRGB(140, 60, 220)
EspPage.CanvasSize = UDim2.new(0, 0, 0, 240)
EspPage.Visible = false
EspPage.ZIndex = 3
EspPage.Active = true
EspPage.Parent = Body

local function setActiveTab(which)
    if which == "esp" then
        EspPage.Visible = true; AimPage.Visible = false
        EspTabBtn.BackgroundColor3 = Color3.fromRGB(90, 40, 140)
        AimTabBtn.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
    else
        EspPage.Visible = false; AimPage.Visible = true
        EspTabBtn.BackgroundColor3 = Color3.fromRGB(40, 20, 60)
        AimTabBtn.BackgroundColor3 = Color3.fromRGB(90, 40, 140)
    end
end
setActiveTab("aim")
track(AimTabBtn.Activated:Connect(function() setActiveTab("aim") end))
track(EspTabBtn.Activated:Connect(function() setActiveTab("esp") end))

-- ============ WIDGETS ============
local function makeToggle(parent, text, yPos, default, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -6, 0, 28)
    Btn.Position = UDim2.new(0, 3, 0, yPos)
    Btn.BackgroundColor3 = Color3.fromRGB(35, 20, 50)
    Btn.BackgroundTransparency = 0.15
    Btn.Text = ""
    Btn.Active = true
    Btn.BorderSizePixel = 0
    Btn.AutoButtonColor = false
    Btn.ZIndex = 3
    Btn.Parent = parent
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)

    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(1, -60, 1, 0)
    Lbl.Position = UDim2.new(0, 12, 0, 0)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = text
    Lbl.TextColor3 = Color3.fromRGB(230, 200, 255)
    Lbl.Font = Enum.Font.Gotham
    Lbl.TextSize = 13
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.ZIndex = 4
    Lbl.Parent = Btn

    local Pill = Instance.new("Frame")
    Pill.Size = UDim2.new(0, 38, 0, 18)
    Pill.Position = UDim2.new(1, -46, 0.5, -9)
    Pill.BackgroundColor3 = default and Color3.fromRGB(150, 70, 220) or Color3.fromRGB(60, 40, 80)
    Pill.BorderSizePixel = 0
    Pill.ZIndex = 4
    Pill.Parent = Btn
    Instance.new("UICorner", Pill).CornerRadius = UDim.new(1, 0)

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 14, 0, 14)
    Knob.Position = default and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Knob.BorderSizePixel = 0
    Knob.ZIndex = 5
    Knob.Parent = Pill
    Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)

    local state = default
    track(Btn.Activated:Connect(function()
        state = not state
        Pill.BackgroundColor3 = state and Color3.fromRGB(150, 70, 220) or Color3.fromRGB(60, 40, 80)
        Knob.Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
        callback(state)
    end))
    return Btn
end

local function makeSwitch(parent, text, yPos, options, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -6, 0, 28)
    Frame.Position = UDim2.new(0, 3, 0, yPos)
    Frame.BackgroundColor3 = Color3.fromRGB(35, 20, 50)
    Frame.BackgroundTransparency = 0.15
    Frame.BorderSizePixel = 0
    Frame.ZIndex = 3
    Frame.Parent = parent
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 6)

    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(0, 70, 1, 0)
    Lbl.Position = UDim2.new(0, 12, 0, 0)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = text
    Lbl.TextColor3 = Color3.fromRGB(230, 200, 255)
    Lbl.Font = Enum.Font.Gotham
    Lbl.TextSize = 12
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.ZIndex = 4
    Lbl.Parent = Frame

    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(0, 180, 0, 20)
    Container.Position = UDim2.new(1, -186, 0.5, -10)
    Container.BackgroundColor3 = Color3.fromRGB(20, 12, 30)
    Container.BorderSizePixel = 0
    Container.ZIndex = 4
    Container.Parent = Frame
    Instance.new("UICorner", Container).CornerRadius = UDim.new(0, 5)

    for i, opt in ipairs(options) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1/#options, -2, 1, -4)
        b.Position = UDim2.new((i-1)/#options, 1, 0, 2)
        b.BackgroundColor3 = (opt == default) and Color3.fromRGB(150, 70, 220) or Color3.fromRGB(50, 30, 70)
        b.Text = opt
        b.Active = true
        b.TextColor3 = Color3.fromRGB(240, 220, 255)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.BorderSizePixel = 0
        b.ZIndex = 5
        b.Parent = Container
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
        track(b.Activated:Connect(function()
            for _, other in ipairs(Container:GetChildren()) do
                if other:IsA("TextButton") then
                    other.BackgroundColor3 = Color3.fromRGB(50, 30, 70)
                end
            end
            b.BackgroundColor3 = Color3.fromRGB(150, 70, 220)
            callback(opt)
        end))
    end
    return Frame
end

local function makeSlider(parent, text, yPos, min, max, default, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -6, 0, 36)
    Frame.Position = UDim2.new(0, 3, 0, yPos)
    Frame.BackgroundTransparency = 1
    Frame.ZIndex = 3
    Frame.Parent = parent

    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(1, 0, 0, 16)
    Lbl.BackgroundTransparency = 1
    Lbl.Text = text .. ": " .. default
    Lbl.TextColor3 = Color3.fromRGB(230, 200, 255)
    Lbl.Font = Enum.Font.Gotham
    Lbl.TextSize = 12
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.ZIndex = 4
    Lbl.Parent = Frame

    local Bar = Instance.new("Frame")
    Bar.Size = UDim2.new(1, 0, 0, 12)
    Bar.Position = UDim2.new(0, 0, 0, 18)
    Bar.BackgroundColor3 = Color3.fromRGB(35, 20, 50)
    Bar.BorderSizePixel = 0
    Bar.ZIndex = 4
    Bar.Parent = Frame
    Instance.new("UICorner", Bar).CornerRadius = UDim.new(0, 6)

    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    Fill.BackgroundColor3 = Color3.fromRGB(150, 70, 220)
    Fill.BorderSizePixel = 0
    Fill.ZIndex = 5
    Fill.Parent = Bar
    Instance.new("UICorner", Fill).CornerRadius = UDim.new(0, 6)

    local dragging = false
    track(Bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end))
    track(UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
    track(UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local rel = math.clamp((i.Position.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)
            Fill.Size = UDim2.new(rel, 0, 1, 0)
            local val = math.floor(min + (max - min) * rel)
            Lbl.Text = text .. ": " .. val
            callback(val)
        end
    end))
    return Frame
end

local ay = 4
makeToggle(AimPage, "Aimbot Enabled", ay, Config.Aimbot.Enabled, function(v)
    Config.Aimbot.Enabled = v; refreshAimPill()
end); ay = ay + 32
makeSwitch(AimPage, "Target:", ay, {"Head", "Torso"}, Config.Aimbot.TargetPart, function(v) Config.Aimbot.TargetPart = v end); ay = ay + 32
makeSwitch(AimPage, "Lock Mode:", ay, {"Hold Mouse", "Always"}, Config.Aimbot.LockMode, function(v) Config.Aimbot.LockMode = v end); ay = ay + 32
makeToggle(AimPage, "Team Check", ay, Config.Aimbot.TeamCheck, function(v) Config.Aimbot.TeamCheck = v end); ay = ay + 32
makeSlider(AimPage, "FOV", ay, 30, 500, Config.Aimbot.FOV, function(v) Config.Aimbot.FOV = v end); ay = ay + 40
makeSlider(AimPage, "Smoothness (1 soft - 100 hard)", ay, 1, 100, Config.Aimbot.Smoothness, function(v) Config.Aimbot.Smoothness = v end); ay = ay + 40

-- Silent Aim is independent from the camera-moving aimbot.
makeToggle(AimPage, "Silent Aim Enabled", ay, Config.SilentAim.Enabled, function(v)
    Config.SilentAim.Enabled = v
end); ay = ay + 32
makeSlider(AimPage, "Silent Strength", ay, 0, 100, Config.SilentAim.Strength, function(v)
    Config.SilentAim.Strength = v
end); ay = ay + 40
makeSlider(AimPage, "Silent FOV", ay, 30, 500, Config.SilentAim.FOV, function(v)
    Config.SilentAim.FOV = v
end); ay = ay + 40
makeToggle(AimPage, "Silent Team Check", ay, Config.SilentAim.TeamCheck, function(v)
    Config.SilentAim.TeamCheck = v
end); ay = ay + 32

local SilentNote = Instance.new("TextLabel")
SilentNote.Size = UDim2.new(1, -8, 0, 34)
SilentNote.Position = UDim2.new(0, 4, 0, ay)
SilentNote.BackgroundTransparency = 1
SilentNote.Text = "Experimental: supports common Workspace:Raycast weapons only."
SilentNote.TextWrapped = true
SilentNote.TextColor3 = Color3.fromRGB(190, 160, 215)
SilentNote.Font = Enum.Font.Gotham
SilentNote.TextSize = 10
SilentNote.TextXAlignment = Enum.TextXAlignment.Left
SilentNote.ZIndex = 4
SilentNote.Parent = AimPage
ay = ay + 38
AimPage.CanvasSize = UDim2.new(0, 0, 0, ay + 6)

local ey = 4
makeToggle(EspPage, "ESP Enabled", ey, Config.ESP.Enabled, function(v) Config.ESP.Enabled = v end); ey = ey + 32
makeToggle(EspPage, "Show Name", ey, Config.ESP.ShowName, function(v) Config.ESP.ShowName = v end); ey = ey + 32
makeToggle(EspPage, "Show Distance", ey, Config.ESP.ShowDistance, function(v) Config.ESP.ShowDistance = v end); ey = ey + 32
makeToggle(EspPage, "Show Health", ey, Config.ESP.ShowHealth, function(v) Config.ESP.ShowHealth = v end); ey = ey + 32
makeToggle(EspPage, "Show Box", ey, Config.ESP.ShowBox, function(v) Config.ESP.ShowBox = v end); ey = ey + 32
makeToggle(EspPage, "Team Check", ey, Config.ESP.TeamCheck, function(v) Config.ESP.TeamCheck = v end); ey = ey + 32
makeToggle(EspPage, "Wall Check Colors", ey, Config.ESP.WallCheck, function(v) Config.ESP.WallCheck = v end); ey = ey + 32
EspPage.CanvasSize = UDim2.new(0, 0, 0, ey + 6)

local Credit = Instance.new("TextLabel")
Credit.Size = UDim2.new(1, 0, 0, 16)
Credit.Position = UDim2.new(0, 0, 1, -18)
Credit.BackgroundTransparency = 1
Credit.Text = "Made by Omar  •  RightShift to toggle"
Credit.TextColor3 = Color3.fromRGB(180, 100, 240)
Credit.Font = Enum.Font.GothamBold
Credit.TextSize = 12
Credit.ZIndex = 3
Credit.Parent = Main

-- ============ FOV RING ============
local FovRing = Instance.new("Frame")
FovRing.AnchorPoint = Vector2.new(0.5, 0.5)
FovRing.BackgroundTransparency = 1
FovRing.BorderSizePixel = 0
FovRing.ZIndex = 1
FovRing.Visible = false
FovRing.Parent = ScreenGui
Instance.new("UICorner", FovRing).CornerRadius = UDim.new(1, 0)

local FovStrokeOuter = Instance.new("UIStroke", FovRing)
FovStrokeOuter.Color = Color3.fromRGB(190, 110, 255)
FovStrokeOuter.Thickness = 2.5
FovStrokeOuter.Transparency = 0.1

local FovGlow = Instance.new("Frame")
FovGlow.AnchorPoint = Vector2.new(0.5, 0.5)
FovGlow.Position = UDim2.new(0.5, 0, 0.5, 0)
FovGlow.BackgroundTransparency = 1
FovGlow.BorderSizePixel = 0
FovGlow.ZIndex = 0
FovGlow.Visible = false
FovGlow.Parent = ScreenGui
Instance.new("UICorner", FovGlow).CornerRadius = UDim.new(1, 0)
local FovStrokeInner = Instance.new("UIStroke", FovGlow)
FovStrokeInner.Color = Color3.fromRGB(255, 180, 255)
FovStrokeInner.Thickness = 1
FovStrokeInner.Transparency = 0.6

local CenterDot = Instance.new("Frame")
CenterDot.Size = UDim2.new(0, 6, 0, 6)
CenterDot.AnchorPoint = Vector2.new(0.5, 0.5)
CenterDot.Position = UDim2.new(0.5, 0, 0.5, 0)
CenterDot.BackgroundColor3 = Color3.fromRGB(220, 140, 255)
CenterDot.BorderSizePixel = 0
CenterDot.ZIndex = 2
CenterDot.Visible = false
CenterDot.Parent = ScreenGui
Instance.new("UICorner", CenterDot).CornerRadius = UDim.new(1, 0)
local CenterStroke = Instance.new("UIStroke", CenterDot)
CenterStroke.Color = Color3.fromRGB(90, 40, 140)
CenterStroke.Thickness = 1

-- ============ EXECUTOR-INDEPENDENT OVERLAY ==========
-- Some mobile executors do not expose Drawing.new. The original script called
-- Drawing.new during startup, which stopped execution before the feature loops
-- and keybinds were connected. These lightweight ScreenGui overlays provide
-- the same properties used by the rest of this script without that dependency.
local function newOverlay(kind)
    local state = {
        Visible = false,
        Color = Color3.fromRGB(255, 255, 255),
        Transparency = 1,
        Filled = false,
        Thickness = 1,
        Radius = 8,
        Position = Vector2.new(0, 0),
        Size = Vector2.new(0, 0),
        From = Vector2.new(0, 0),
        To = Vector2.new(0, 0),
        Text = "",
        Center = false,
        Outline = false,
        OutlineColor = Color3.fromRGB(0, 0, 0),
        Font = 2,
    }

    local instance
    local stroke
    if kind == "Text" then
        instance = Instance.new("TextLabel")
        instance.BackgroundTransparency = 1
        instance.Size = UDim2.fromOffset(240, 22)
        instance.TextWrapped = false
        instance.TextScaled = false
        instance.TextXAlignment = Enum.TextXAlignment.Center
        instance.TextYAlignment = Enum.TextYAlignment.Center
        instance.Font = Enum.Font.Gotham
    else
        instance = Instance.new("Frame")
        instance.BorderSizePixel = 0
        instance.BackgroundTransparency = 1
        if kind == "Circle" then
            Instance.new("UICorner", instance).CornerRadius = UDim.new(1, 0)
        end
        if kind == "Square" or kind == "Circle" then
            stroke = Instance.new("UIStroke")
            stroke.Parent = instance
        end
    end
    instance.Name = "OmarOverlay_" .. kind
    instance.Visible = false
    instance.ZIndex = 1
    instance.Parent = ScreenGui

    local function apply()
        if not instance or not instance.Parent then return end
        instance.Visible = state.Visible == true

        if kind == "Text" then
            local pos = state.Position or Vector2.new(0, 0)
            instance.Position = UDim2.fromOffset(pos.X, pos.Y)
            instance.AnchorPoint = state.Center and Vector2.new(0.5, 0) or Vector2.new(0, 0)
            instance.Size = UDim2.fromOffset(260, math.max(18, (tonumber(state.Size) or 14) + 6))
            instance.Text = tostring(state.Text or "")
            instance.TextSize = tonumber(state.Size) or 14
            instance.TextColor3 = state.Color or Color3.new(1, 1, 1)
            instance.TextTransparency = 1 - math.clamp(tonumber(state.Transparency) or 1, 0, 1)
            instance.TextStrokeColor3 = state.OutlineColor or Color3.new(0, 0, 0)
            instance.TextStrokeTransparency = state.Outline and 0 or 1
            instance.TextXAlignment = state.Center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
        elseif kind == "Line" then
            local fromPos = state.From or Vector2.new(0, 0)
            local toPos = state.To or Vector2.new(0, 0)
            local delta = toPos - fromPos
            local length = delta.Magnitude
            instance.AnchorPoint = Vector2.new(0.5, 0.5)
            instance.Position = UDim2.fromOffset((fromPos.X + toPos.X) / 2, (fromPos.Y + toPos.Y) / 2)
            instance.Size = UDim2.fromOffset(math.max(1, length), math.max(1, tonumber(state.Thickness) or 1))
            instance.Rotation = math.deg(math.atan2(delta.Y, delta.X))
            instance.BackgroundColor3 = state.Color or Color3.new(1, 1, 1)
            instance.BackgroundTransparency = 1 - math.clamp(tonumber(state.Transparency) or 1, 0, 1)
        elseif kind == "Circle" then
            local pos = state.Position or Vector2.new(0, 0)
            local radius = math.max(1, tonumber(state.Radius) or 8)
            instance.AnchorPoint = Vector2.new(0.5, 0.5)
            instance.Position = UDim2.fromOffset(pos.X, pos.Y)
            instance.Size = UDim2.fromOffset(radius * 2, radius * 2)
            instance.BackgroundColor3 = state.Color or Color3.new(1, 1, 1)
            instance.BackgroundTransparency = state.Filled and (1 - math.clamp(tonumber(state.Transparency) or 1, 0, 1)) or 1
            if stroke then
                stroke.Color = state.Color or Color3.new(1, 1, 1)
                stroke.Thickness = math.max(1, tonumber(state.Thickness) or 1)
                stroke.Transparency = 1 - math.clamp(tonumber(state.Transparency) or 1, 0, 1)
                stroke.Enabled = not state.Filled
            end
        else -- Square
            local pos = state.Position or Vector2.new(0, 0)
            local size = state.Size or Vector2.new(0, 0)
            instance.AnchorPoint = Vector2.new(0, 0)
            instance.Position = UDim2.fromOffset(pos.X, pos.Y)
            instance.Size = UDim2.fromOffset(math.max(0, size.X), math.max(0, size.Y))
            instance.BackgroundColor3 = state.Color or Color3.new(1, 1, 1)
            instance.BackgroundTransparency = state.Filled and (1 - math.clamp(tonumber(state.Transparency) or 1, 0, 1)) or 1
            if stroke then
                stroke.Color = state.Color or Color3.new(1, 1, 1)
                stroke.Thickness = math.max(1, tonumber(state.Thickness) or 1)
                stroke.Transparency = 1 - math.clamp(tonumber(state.Transparency) or 1, 0, 1)
                stroke.Enabled = not state.Filled
            end
        end
    end

    local proxy = {}
    return setmetatable(proxy, {
        __index = function(_, key)
            if key == "Remove" then
                return function()
                    if instance then instance:Destroy() end
                end
            end
            return state[key]
        end,
        __newindex = function(_, key, value)
            state[key] = value
            apply()
        end,
    })
end

local TargetDot = newOverlay("Circle")
TargetDot.Thickness = 2
TargetDot.Color = Color3.fromRGB(255, 80, 255)
TargetDot.Filled = false
TargetDot.Radius = 10
TargetDot.Transparency = 1
TargetDot.Visible = false

local TargetDotInner = newOverlay("Circle")
TargetDotInner.Thickness = 1
TargetDotInner.Color = Color3.fromRGB(255, 200, 255)
TargetDotInner.Filled = false
TargetDotInner.Radius = 4
TargetDotInner.Transparency = 1
TargetDotInner.Visible = false

-- ============ HARD TEAM CHECK ============
local function readTeamValue(player)
    if not player then return nil end
    local attribute = player:GetAttribute("Team")
    if attribute ~= nil then return tostring(attribute) end
    for _, childName in ipairs({"Team", "TeamName"}) do
        local valueObject = player:FindFirstChild(childName)
        if valueObject and valueObject:IsA("ValueBase") and valueObject.Value ~= nil then
            return tostring(valueObject.Value)
        end
    end
    return nil
end

local function isTeammate(player)
    if not player or player == LocalPlayer then return false end

    if LocalPlayer.Team ~= nil and player.Team ~= nil then
        return LocalPlayer.Team == player.Team
    end

    local neutralColor = BrickColor.new("Medium stone grey")
    if LocalPlayer.TeamColor ~= nil and player.TeamColor ~= nil
    and LocalPlayer.TeamColor ~= neutralColor and player.TeamColor ~= neutralColor then
        return LocalPlayer.TeamColor == player.TeamColor
    end

    local myTeamValue = readTeamValue(LocalPlayer)
    local theirTeamValue = readTeamValue(player)
    return myTeamValue ~= nil and theirTeamValue ~= nil
        and myTeamValue == theirTeamValue
end

-- ============ BULLETPROOF ALIVE CHECK ============
local function isAliveAndActive(char, requireMovement)
    if not char then return false end
    if not char.Parent then return false end
    if not char:IsDescendantOf(Workspace) then return false end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    if hum.Health <= 0 then return false end

    -- GetState: catches ragdoll corpses that still have Health > 0
    local ok, state = pcall(function() return hum:GetState() end)
    if ok then
        if state == Enum.HumanoidStateType.Dead then return false end
        if state == Enum.HumanoidStateType.FallingDown then return false end
    end

    -- RootPart must still be present (dead bodies often lose it or move it out)
    if not hum.RootPart then return false end
    if not hum.RootPart.Parent then return false end

    -- If this is a player's character, ensure it's still their CURRENT character
    local plr = Players:GetPlayerFromCharacter(char)
    if plr then
        if plr.Character ~= char then return false end
        -- Also confirm the humanoid is the current one
        local curHum = char:FindFirstChildOfClass("Humanoid")
        if curHum ~= hum then return false end
    end

    -- Movement check (skip if caller doesn't need it)
    if requireMovement and not isMoving(char) then return false end

    return true
end

-- ============ MOVEMENT TRACKER ============
local moveTracker = {}

track(RunService.Heartbeat:Connect(function()
    for char, data in pairs(moveTracker) do
        if not char.Parent then
            moveTracker[char] = nil
        else
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local moved = (hrp.Position - data.lastPos).Magnitude
                if moved > 0.05 then
                    data.lastPos = hrp.Position
                    data.lastChangeTime = tick()
                end
            end
        end
    end
end))

function isMoving(char)
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    local data = moveTracker[char]
    if not data then
        moveTracker[char] = { lastPos = hrp.Position, lastChangeTime = tick() }
        return true
    end
    return (tick() - data.lastChangeTime) < 0.5
end

local function hasValidRig(model)
    if not model or not model.Parent then return false end
    local head = model:FindFirstChild("Head")
    local hrp  = model:FindFirstChild("HumanoidRootPart")
    return head and head:IsA("BasePart") and hrp and hrp:IsA("BasePart")
end

-- ============ STRICT TARGET PART LOOKUP ============
local function getTargetPart(char)
    if not hasValidRig(char) then return nil end
    if not isAliveAndActive(char, true) then return nil end

    if Config.Aimbot.TargetPart == "Head" then
        local h = char:FindFirstChild("Head")
        if h and h:IsA("BasePart") then return h end
        return nil
    end

    local upper = char:FindFirstChild("UpperTorso")
    if upper and upper:IsA("BasePart") then return upper end
    local torso = char:FindFirstChild("Torso")
    if torso and torso:IsA("BasePart") then return torso end
    local lower = char:FindFirstChild("LowerTorso")
    if lower and lower:IsA("BasePart") then return lower end
    return nil
end

local function hasLineOfSight(targetPart)
    if not targetPart then return false end
    local myChar = LocalPlayer.Character
    local myHead = myChar and myChar:FindFirstChild("Head")
    if not myHead then return true end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { myChar, targetPart.Parent }
    params.IgnoreWater = true
    local hit = Workspace:Raycast(myHead.Position, targetPart.Position - myHead.Position, params)
    return hit == nil
end

local function getPlayerTargets(useTeamCheck, requireMovement)
    local out = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local char = player.Character
        if not isAliveAndActive(char, requireMovement ~= false) then continue end
        if useTeamCheck and isTeammate(player) then continue end
        if not hasValidRig(char) then continue end
        out[#out + 1] = {
            character = char, humanoid = char:FindFirstChildOfClass("Humanoid"),
            player = player,
            name = (player.DisplayName ~= "" and player.DisplayName) or player.Name,
            isNpc = false,
        }
    end
    return out
end

local npcCache, npcCacheTime = {}, 0
local function refreshNpcCache()
    local now = tick()
    if now - npcCacheTime < 0.5 then return end
    npcCacheTime = now
    local out = {}
    local localChar = LocalPlayer.Character
    for _, hum in ipairs(Workspace:GetDescendants()) do
        if not hum:IsA("Humanoid") then continue end
        if hum.Health <= 0 then continue end
        local ok, state = pcall(function() return hum:GetState() end)
        if ok and state == Enum.HumanoidStateType.Dead then continue end
        local model = hum.Parent
        if not model or not model:IsA("Model") then continue end
        if model == localChar then continue end
        if Players:GetPlayerFromCharacter(model) then continue end
        if not hasValidRig(model) then continue end
        local head = model:FindFirstChild("Head")
        local hrp  = model:FindFirstChild("HumanoidRootPart")
        if (head.Position - hrp.Position).Magnitude > 8 then continue end
        if not isAliveAndActive(model, false) then continue end
        out[#out + 1] = model
    end
    npcCache = out
end
local function getNpcTargets(requireMovement)
    refreshNpcCache()
    local out = {}
    for _, model in ipairs(npcCache) do
        if not model.Parent then continue end
        local hum = model:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then continue end
        if not hasValidRig(model) then continue end
        if requireMovement ~= false and not isAliveAndActive(model, true) then continue end
        out[#out + 1] = {
            character = model, humanoid = hum, player = nil,
            name = model.Name, isNpc = true,
        }
    end
    return out
end

-- ============ ESP ============
local espObjects = {}
local visibilityCache = {}

local function createESP(character)
    if espObjects[character] then return end
    local d = {
        Box = newOverlay("Square"),
        TL = newOverlay("Line"), TR = newOverlay("Line"),
        BL = newOverlay("Line"), BR = newOverlay("Line"),
        Name = newOverlay("Text"),
        Distance = newOverlay("Text"),
        HP = newOverlay("Square"),
        HPBg = newOverlay("Square"),
        HPOutline = newOverlay("Square"),
    }
    d.Box.Thickness = 1
    d.Box.Color = Color3.fromRGB(160, 80, 255)
    d.Box.Filled = false
    d.Box.Transparency = 1
    d.Box.Visible = false
    for _, line in ipairs({d.TL, d.TR, d.BL, d.BR}) do
        line.Thickness = 2
        line.Color = Color3.fromRGB(200, 130, 255)
        line.Transparency = 1
        line.Visible = false
    end
    d.HPBg.Filled = true
    d.HPBg.Color = Color3.fromRGB(0, 0, 0)
    d.HPBg.Transparency = 0.5
    d.HPBg.Visible = false
    d.HPOutline.Filled = false
    d.HPOutline.Color = Color3.fromRGB(20, 10, 30)
    d.HPOutline.Thickness = 1
    d.HPOutline.Transparency = 1
    d.HPOutline.Visible = false
    d.HP.Filled = true
    d.HP.Color = Color3.fromRGB(0, 255, 0)
    d.HP.Transparency = 1
    d.HP.Visible = false
    for _, t in ipairs({d.Name, d.Distance}) do
        t.Size = 14; t.Center = true; t.Outline = true
        t.OutlineColor = Color3.fromRGB(0, 0, 0)
        t.Color = Color3.fromRGB(255, 255, 255)
        t.Font = 2; t.Visible = false
    end
    d.Name.Color = Color3.fromRGB(220, 180, 255)
    d.Distance.Color = Color3.fromRGB(200, 140, 255)
    espObjects[character] = d
end

local function removeESP(character)
    local d = espObjects[character]
    if not d then return end
    for _, obj in pairs(d) do pcall(function() obj:Remove() end) end
    espObjects[character] = nil
    visibilityCache[character] = nil
end

local function setAllVisible(d, vis)
    for _, obj in pairs(d) do obj.Visible = vis end
end

track(Workspace.DescendantRemoving:Connect(function(obj)
    if espObjects[obj] then removeESP(obj) end
end))
track(Players.PlayerRemoving:Connect(function(player)
    if player.Character then removeESP(player.Character) end
end))

local ESP_DEFAULT_COLOR = Color3.fromRGB(160, 80, 255)
local ESP_VISIBLE_COLOR = Color3.fromRGB(65, 245, 115)
local ESP_BLOCKED_COLOR = Color3.fromRGB(255, 75, 75)

local function isESPVisible(character, targetPart)
    local camera = Workspace.CurrentCamera or Camera
    if not camera or not character or not targetPart then return false end

    local now = os.clock()
    local cached = visibilityCache[character]
    if cached and cached.part == targetPart and now - cached.time < 0.08 then
        return cached.visible
    end

    local origin = camera.CFrame.Position
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = LocalPlayer.Character and {LocalPlayer.Character} or {}
    params.IgnoreWater = true

    -- Test several body points so a covered head does not mark an otherwise
    -- exposed torso as blocked.
    local checkParts = {targetPart}
    for _, partName in ipairs({"UpperTorso", "Torso", "HumanoidRootPart"}) do
        local part = character:FindFirstChild(partName)
        if part and part:IsA("BasePart") and part ~= targetPart then
            checkParts[#checkParts + 1] = part
        end
    end

    local visible = false
    for _, part in ipairs(checkParts) do
        if part and part.Parent then
            local direction = part.Position - origin
            if direction.Magnitude <= 0.01 then
                visible = true
                break
            end
            local result = Workspace:Raycast(origin, direction, params)
            if not result or (result.Instance ~= nil and result.Instance:IsDescendantOf(character)) then
                visible = true
                break
            end
        end
    end

    visibilityCache[character] = {part = targetPart, time = now, visible = visible}
    return visible
end

local function drawESP(t)
    local char = t.character
    if not espObjects[char] then createESP(char) end
    local d = espObjects[char]
    if not isAliveAndActive(char, false) then setAllVisible(d, false); return end
    local hum  = char:FindFirstChildOfClass("Humanoid")
    local hrp  = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    if not (hum and hrp and head) then setAllVisible(d, false); return end

    local camera = Workspace.CurrentCamera or Camera
    if not camera then setAllVisible(d, false); return end
    local headPos, onScreen = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
    local rootPos = camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
    if not onScreen or headPos.Z < 0 then setAllVisible(d, false); return end

    local height = math.abs(rootPos.Y - headPos.Y)
    local width = height * 0.6
    if height > Config.ESP.MaxBoxPixels or width > Config.ESP.MaxBoxPixels then
        setAllVisible(d, false); return
    end
    if not (height > 0 and width > 0) then
        setAllVisible(d, false); return
    end

    local topLeft     = Vector2.new(headPos.X - width / 2, headPos.Y)
    local bottomRight = Vector2.new(headPos.X + width / 2, rootPos.Y)
    local boxSize     = bottomRight - topLeft

    local espColor = ESP_DEFAULT_COLOR
    if Config.ESP.WallCheck then
        espColor = isESPVisible(char, head) and ESP_VISIBLE_COLOR or ESP_BLOCKED_COLOR
    end

    if Config.ESP.ShowBox then
        d.Box.Color = espColor
        d.Box.Transparency = 1
        for _, line in ipairs({d.TL, d.TR, d.BL, d.BR}) do
            line.Color = espColor
        end
        d.Box.Visible = true
        d.Box.Size = boxSize
        d.Box.Position = topLeft
        local armLen = math.min(boxSize.X, boxSize.Y) * 0.25
        local br = topLeft + boxSize
        d.TL.Visible = true; d.TL.From = Vector2.new(topLeft.X, topLeft.Y + armLen); d.TL.To = Vector2.new(topLeft.X, topLeft.Y)
        d.TR.Visible = true; d.TR.From = Vector2.new(br.X - armLen, topLeft.Y);      d.TR.To = Vector2.new(br.X, topLeft.Y)
        d.BL.Visible = true; d.BL.From = Vector2.new(topLeft.X, br.Y - armLen);      d.BL.To = Vector2.new(topLeft.X, br.Y)
        d.BR.Visible = true; d.BR.From = Vector2.new(br.X - armLen, br.Y);           d.BR.To = Vector2.new(br.X, br.Y)
    else
        d.Box.Visible = false
        d.TL.Visible = false; d.TR.Visible = false; d.BL.Visible = false; d.BR.Visible = false
    end

    if Config.ESP.ShowName then
        d.Name.Visible = true
        d.Name.Text = t.name
        d.Name.Color = espColor
        d.Name.Position = Vector2.new(headPos.X, topLeft.Y - 16)
    else d.Name.Visible = false end

    if Config.ESP.ShowDistance then
        d.Distance.Visible = true
        local dist = (camera.CFrame.Position - hrp.Position).Magnitude
        d.Distance.Text = string.format("[%d studs]", math.floor(dist))
        d.Distance.Position = Vector2.new(headPos.X, bottomRight.Y + 2)
    else d.Distance.Visible = false end

    if Config.ESP.ShowHealth then
        local hpPct = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
        local barH = boxSize.Y
        local barX = bottomRight.X + 4
        d.HPBg.Visible = true; d.HPBg.Size = Vector2.new(4, barH); d.HPBg.Position = Vector2.new(barX, topLeft.Y)
        d.HPOutline.Visible = true; d.HPOutline.Size = Vector2.new(4, barH); d.HPOutline.Position = Vector2.new(barX, topLeft.Y)
        d.HP.Visible = true; d.HP.Size = Vector2.new(4, barH * hpPct); d.HP.Position = Vector2.new(barX, topLeft.Y + barH * (1 - hpPct))
        d.HP.Color = Color3.fromRGB(math.floor(255 * (1 - hpPct)), math.floor(255 * hpPct), 0)
    else
        d.HP.Visible = false; d.HPBg.Visible = false; d.HPOutline.Visible = false
    end
end

-- ============ MOUSE STATE ============
local mouseHeld = false
track(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.MouseButton2
    or input.UserInputType == Enum.UserInputType.Touch then
        mouseHeld = true
    end
end))
track(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.MouseButton2
    or input.UserInputType == Enum.UserInputType.Touch then
        mouseHeld = false
    end
end))

-- ============ AIMBOT ============
local function findBestTarget()
    local vp = Camera.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local origin = Camera.CFrame.Position
    local bestPlayer, bestPlayerDist = nil, math.huge
    local bestNpc,    bestNpcDist    = nil, math.huge

    for _, t in ipairs(getPlayerTargets(Config.Aimbot.TeamCheck)) do
        local part = getTargetPart(t.character)
        if part then
            local dist = (origin - part.Position).Magnitude
            if dist <= Config.Aimbot.MaxDist and hasLineOfSight(part) then
                local sp, on = Camera:WorldToViewportPoint(part.Position)
                if on and sp.Z > 0 then
                    local sd = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if sd <= Config.Aimbot.FOV and sd < bestPlayerDist then
                        bestPlayerDist = sd
                        bestPlayer = part
                    end
                end
            end
        end
    end
    if bestPlayer then return bestPlayer end

    for _, t in ipairs(getNpcTargets()) do
        local part = getTargetPart(t.character)
        if part then
            local dist = (origin - part.Position).Magnitude
            if dist <= Config.Aimbot.MaxDist and hasLineOfSight(part) then
                local sp, on = Camera:WorldToViewportPoint(part.Position)
                if on and sp.Z > 0 then
                    local sd = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if sd <= Config.Aimbot.FOV and sd < bestNpcDist then
                        bestNpcDist = sd
                        bestNpc = part
                    end
                end
            end
        end
    end
    return bestNpc
end

-- ============ EXPERIMENTAL SILENT AIM ============
-- Best-effort compatibility layer for games whose weapon scripts use
-- Workspace:Raycast. Roblox games use many different weapon systems, so this
-- cannot be universal and is intentionally independent of the camera aimbot.
local function getSilentTargetPart(char)
    if not hasValidRig(char) or not isAliveAndActive(char, false) then return nil end
    if Config.Aimbot.TargetPart == "Head" then
        local head = char:FindFirstChild("Head")
        return head and head:IsA("BasePart") and head or nil
    end
    for _, name in ipairs({"UpperTorso", "Torso", "LowerTorso", "HumanoidRootPart"}) do
        local part = char:FindFirstChild(name)
        if part and part:IsA("BasePart") then return part end
    end
    return nil
end

local function findBestSilentTarget(origin)
    local camera = Workspace.CurrentCamera or Camera
    if not camera then return nil end
    local viewport = camera.ViewportSize
    local center = Vector2.new(viewport.X / 2, viewport.Y / 2)
    local bestPart, bestScreenDist = nil, math.huge

    local function consider(character, player)
        if player and Config.SilentAim.TeamCheck and isTeammate(player) then return end
        local part = getSilentTargetPart(character)
        if not part then return end
        if (origin - part.Position).Magnitude > Config.SilentAim.MaxDist then return end
        local screen, onScreen = camera:WorldToViewportPoint(part.Position)
        if not onScreen or screen.Z <= 0 then return end
        local screenDist = (Vector2.new(screen.X, screen.Y) - center).Magnitude
        if screenDist <= Config.SilentAim.FOV and screenDist < bestScreenDist then
            bestScreenDist = screenDist
            bestPart = part
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            consider(player.Character, player)
        end
    end
    for _, model in ipairs(getNpcTargets(false)) do
        consider(model.character, nil)
    end
    return bestPart
end

local silentAimHookInstalled = false
local silentAimHookError = nil
if type(hookmetamethod) == "function"
and type(getnamecallmethod) == "function"
and type(newcclosure) == "function" then
    local oldNamecall
    local hookOk, hookResult = pcall(function()
        oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            local args = table.pack(...)
            local method = getnamecallmethod()

            if Config.SilentAim.Enabled
            and mouseHeld
            and self == Workspace
            and method == "Raycast"
            and typeof(args[1]) == "Vector3"
            and typeof(args[2]) == "Vector3"
            and args[2].Magnitude > 0.001
            and (type(checkcaller) ~= "function" or not checkcaller()) then
                local target = findBestSilentTarget(args[1])
                local strength = math.clamp(Config.SilentAim.Strength / 100, 0, 1)
                if target and strength > 0 then
                    local originalDirection = args[2]
                    local targetDirection = target.Position - args[1]
                    if targetDirection.Magnitude > 0.001 then
                        local blended = originalDirection.Unit:Lerp(targetDirection.Unit, strength)
                        if blended.Magnitude > 0.001 then
                            args[2] = blended.Unit * originalDirection.Magnitude
                        end
                    end
                end
            end

            return oldNamecall(self, table.unpack(args, 1, args.n))
        end))
    end)
    silentAimHookInstalled = hookOk and type(oldNamecall) == "function"
    if not silentAimHookInstalled then
        silentAimHookError = tostring(hookResult)
    end
else
    silentAimHookError = "Executor is missing hookmetamethod/getnamecallmethod/newcclosure."
end

if SilentNote then
    SilentNote.Text = silentAimHookInstalled
        and "Experimental hook ready: common Workspace:Raycast weapons only; other games may not support it."
        or ("Silent Aim unavailable: " .. tostring(silentAimHookError))
end

local AIMBOT_BIND_NAME = "OmarHubAimbot"
local bound = false
local currentTarget = nil
local reacquireAt = 0

local function targetIsValid(part)
    if not part then return false end
    if not part.Parent then return false end
    if not part:IsDescendantOf(Workspace) then return false end
    local char = part.Parent
    if not isAliveAndActive(char, true) then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    local plr = Players:GetPlayerFromCharacter(char)
    if plr and plr.Character ~= char then return false end
    if Config.Aimbot.TeamCheck and plr and isTeammate(plr) then return false end
    -- Must still be the exact expected part
    local expectedPart = getTargetPart(char)
    if expectedPart ~= part then return false end
    if not hasLineOfSight(part) then return false end
    return true
end

local function restoreAutoRotate()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and not hum.AutoRotate then hum.AutoRotate = true end
end

local function lockAutoRotate()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.AutoRotate = false end
end

local function aimStep()
    if Config.Aimbot.Enabled then
        local radius = Config.Aimbot.FOV
        FovRing.Size = UDim2.new(0, radius * 2, 0, radius * 2)
        FovRing.Position = UDim2.new(0.5, 0, 0.5, 0)
        FovRing.Visible = true
        FovGlow.Size = UDim2.new(0, radius * 2 + 6, 0, radius * 2 + 6)
        FovGlow.Position = UDim2.new(0.5, 0, 0.5, 0)
        FovGlow.Visible = true
        CenterDot.Visible = true
    else
        FovRing.Visible = false
        FovGlow.Visible = false
        CenterDot.Visible = false
        TargetDot.Visible = false
        TargetDotInner.Visible = false
        restoreAutoRotate()
        return
    end

    local gated = (Config.Aimbot.LockMode == "Hold Mouse") and not mouseHeld

    if currentTarget and not targetIsValid(currentTarget) then
        currentTarget = nil
        reacquireAt = tick() + 0.15
        restoreAutoRotate()
    end

    if currentTarget then
        local sp, on = Camera:WorldToViewportPoint(currentTarget.Position)
        local vp = Camera.ViewportSize
        local center = Vector2.new(vp.X / 2, vp.Y / 2)
        local screenDist = on and (Vector2.new(sp.X, sp.Y) - center).Magnitude or math.huge
        if not on or sp.Z <= 0 or screenDist > Config.Aimbot.FOV then
            currentTarget = nil
            reacquireAt = tick() + 0.15
            restoreAutoRotate()
        end
    end

    if not currentTarget and tick() >= reacquireAt then
        currentTarget = findBestTarget()
    end

    if currentTarget and targetIsValid(currentTarget) then
        local sp, on = Camera:WorldToViewportPoint(currentTarget.Position)
        if on and sp.Z > 0 then
            TargetDot.Visible = true
            TargetDot.Position = Vector2.new(sp.X, sp.Y)
            TargetDotInner.Visible = true
            TargetDotInner.Position = Vector2.new(sp.X, sp.Y)
        else
            TargetDot.Visible = false
            TargetDotInner.Visible = false
        end
    else
        TargetDot.Visible = false
        TargetDotInner.Visible = false
    end

    if gated or not currentTarget then
        restoreAutoRotate()
        return
    end

    local aimPos = currentTarget.Position
    local alpha = math.clamp(Config.Aimbot.Smoothness / 100, 0.01, 1)

    local curCF = Camera.CFrame
    local desiredCF = CFrame.new(curCF.Position, aimPos)
    Camera.CFrame = curCF:Lerp(desiredCF, alpha)

    if alpha >= 0.4 then
        lockAutoRotate()
        local char = LocalPlayer.Character
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local flat = Vector3.new(aimPos.X, hrp.Position.Y, aimPos.Z)
            local curHRP = hrp.CFrame
            local desiredHRP = CFrame.new(curHRP.Position, flat)
            hrp.CFrame = curHRP:Lerp(desiredHRP, alpha)
        end
    else
        restoreAutoRotate()
    end
end

local function refreshBinding()
    if Config.Aimbot.Enabled then
        if not bound then
            RunService:BindToRenderStep(AIMBOT_BIND_NAME, Enum.RenderPriority.Camera.Value + 1, aimStep)
            bound = true
        end
    else
        currentTarget = nil
        reacquireAt = 0
        TargetDot.Visible = false
        TargetDotInner.Visible = false
        FovRing.Visible = false
        FovGlow.Visible = false
        CenterDot.Visible = false
        if bound then
            pcall(function() RunService:UnbindFromRenderStep(AIMBOT_BIND_NAME) end)
            bound = false
        end
        restoreAutoRotate()
    end
end

local oldEnabled = Config.Aimbot.Enabled
track(RunService.Heartbeat:Connect(function()
    if Config.Aimbot.Enabled ~= oldEnabled then
        oldEnabled = Config.Aimbot.Enabled
        refreshBinding()
        refreshAimPill()
    end
end))

track(RunService.Stepped:Connect(function()
    if Config.Aimbot.Enabled and currentTarget then return end
    restoreAutoRotate()
end))

track(LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.2)
    if not Config.Aimbot.Enabled or not currentTarget then
        restoreAutoRotate()
    end
end))

refreshBinding()

task.defer(function()
    if Main.Parent then Main.Position = clampGuiPosition(Main, Main.Position) end
    if FloatPill.Parent then FloatPill.Position = clampGuiPosition(FloatPill, FloatPill.Position) end
    if AimPill.Parent then AimPill.Position = clampGuiPosition(AimPill, AimPill.Position) end
end)

-- ============ ESP RENDER ============
track(RunService.RenderStepped:Connect(function()
    if not Config.ESP.Enabled then
        for _, d in pairs(espObjects) do setAllVisible(d, false) end
        return
    end
    local liveChars = {}
    for _, t in ipairs(getPlayerTargets(Config.ESP.TeamCheck, false)) do
        liveChars[t.character] = true
        drawESP(t)
    end
    for _, t in ipairs(getNpcTargets(false)) do
        liveChars[t.character] = true
        drawESP(t)
    end
    for char, d in pairs(espObjects) do
        if not liveChars[char] then
            setAllVisible(d, false)
            local staleHumanoid = char:FindFirstChildOfClass("Humanoid")
            local stalePlayer = Players:GetPlayerFromCharacter(char)
            if not char.Parent or not staleHumanoid or staleHumanoid.Health <= 0
            or (stalePlayer and stalePlayer.Character ~= char) then
                removeESP(char)
            end
        end
    end
end))

-- ============ TOGGLE / CLOSE ============
local function setUIVisible(vis)
    Main.Visible = vis
    FloatPill.Visible = not vis
    AimPill.Visible = not vis
end

track(ToggleBtn.Activated:Connect(function() setUIVisible(false) end))
track(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Config.ToggleKey then
        setUIVisible(not Main.Visible)
    end
end))

local function shutdown()
    Config.SilentAim.Enabled = false
    Config.Aimbot.Enabled = false
    pcall(function() RunService:UnbindFromRenderStep(AIMBOT_BIND_NAME) end)
    bound = false
    restoreAutoRotate()
    for _, d in pairs(espObjects) do
        for _, obj in pairs(d) do pcall(function() obj:Remove() end) end
    end
    espObjects = {}
    moveTracker = {}
    npcCache = {}
    visibilityCache = {}
    pcall(function() TargetDot:Remove() end)
    pcall(function() TargetDotInner:Remove() end)
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    connections = {}
    pcall(function() ScreenGui:Destroy() end)
end

track(CloseBtn.Activated:Connect(shutdown))
