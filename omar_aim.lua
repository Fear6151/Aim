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
        TeamCheck    = true,
        WallCheck    = false, -- Color ESP boxes green when visible and red when blocked.
        MaxBoxPixels = 1200,
    },
    Aimbot = {
        Enabled    = false,
        FOV        = 150,
        TargetPart = "Head",
        TeamCheck  = true,
        MaxDist    = 1000,
        Smoothness = 100,
        LockMode   = "Hold Mouse",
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
