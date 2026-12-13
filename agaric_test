
-- AGARIC.IO TOUCH PANEL
-- LocalScript for an authorized Roblox client/project.
-- Designed for iPad and touchscreens.
-- No keyboard input required.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("AgaricTouch")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AgaricTouch"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(238, 344)
panel.Position = UDim2.new(0, 15, 0, 85)
panel.BackgroundColor3 = Color3.fromRGB(24, 27, 38)
panel.BorderSizePixel = 0
panel.Parent = gui

Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local function button(parent, text, size, position, color)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = position
    b.Text = text
    b.TextSize = 12
    b.Font = Enum.Font.GothamBold
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = color
    b.BorderSizePixel = 0
    b.AutoButtonColor = true
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    return b
end

local header = Instance.new("Frame")
header.Size = UDim2.new(1,0,0,38)
header.BackgroundColor3 = Color3.fromRGB(40,45,62)
header.Parent = panel
Instance.new("UICorner", header).CornerRadius = UDim.new(0,12)

local heading = Instance.new("TextLabel")
heading.Size = UDim2.new(1,-48,1,0)
heading.Position = UDim2.fromOffset(10,0)
heading.BackgroundTransparency = 1
heading.Text = "AGARIC QUICK"
heading.Font = Enum.Font.GothamBold
heading.TextColor3 = Color3.new(1,1,1)
heading.TextSize = 14
heading.Parent = header

local minimize = button(
    header, "−", UDim2.fromOffset(32,28),
    UDim2.new(1,-38,0,5),
    Color3.fromRGB(180,65,65)
)

local open = button(
    gui, "AG", UDim2.fromOffset(48,48),
    UDim2.new(0,15,0,85),
    Color3.fromRGB(35,125,210)
)
open.Visible = false
Instance.new("UICorner", open).CornerRadius = UDim.new(1,0)

minimize.Activated:Connect(function()
    panel.Visible = false
    open.Visible = true
end)

open.Activated:Connect(function()
    panel.Visible = true
    open.Visible = false
end)

-- Find visible game controls using button names and labels.
local function visible(obj)
    local p = obj
    while p and p ~= playerGui do
        if p:IsA("GuiObject") and not p.Visible then
            return false
        end
        if p:IsA("ScreenGui") and not p.Enabled then
            return false
        end
        p = p.Parent
    end
    return true
end

local function normalize(s)
    return string.lower(string.gsub(s, "%s+", ""))
end

local function getText(obj)
    local parts = {obj.Name}

    if obj:IsA("TextButton") then
        table.insert(parts, obj.Text)
    end

    for _, child in ipairs(obj:GetDescendants()) do
        if not child:IsA("GuiButton") then
            table.insert(parts, child.Name)

            if child:IsA("TextLabel") then
                table.insert(parts, child.Text)
            end
        end
    end

    -- Some game buttons use a sibling text label.
    local parent = obj.Parent
    if parent and parent:IsA("GuiObject") then
        table.insert(parts, parent.Name)

        for _, child in ipairs(parent:GetChildren()) do
            if child:IsA("TextLabel") then
                table.insert(parts, child.Text)
            end
        end
    end

    return normalize(table.concat(parts, " "))
end

local definitions = {
    {id="split", label="SPLIT", token="split"},
    {id="feed", label="FEED", token="feed"},
    {id="freeze", label="FREEZE", token="freeze"},
    {id="feedlock", label="FEED LOCK", token="feedlock"},
    {id="fixmouse", label="FIX MOUSE", token="fixmouse"},
    {id="2x", label="2X", token="2x"},
    {id="3x", label="3X", token="3x"},
    {id="4x", label="4X", token="4x"},
    {id="5x", label="5X", token="5x"},
    {id="skins", label="SKINS", token="skin"}
}

local function findTarget(def)
    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("GuiButton")
            and visible(obj)
            and not gui:IsAncestorOf(obj) then

            local text = getText(obj)
            local found = string.find(text, def.token, 1, true)

            if found then
                if string.find(text, "locked", 1, true)
                    or string.find(text, "purchase", 1, true)
                    or string.find(text, "robux", 1, true)
                    or string.find(text, "gamepass", 1, true) then
                    continue
                end

                -- Prevent FEED from matching FEED LOCK.
                if def.id == "feed"
                    and string.find(text, "feedlock", 1, true) then
                    continue
                end

                return obj
            end
        end
    end

    return nil
end

local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(9,303)
status.Size = UDim2.new(1,-18,0,30)
status.BackgroundColor3 = Color3.fromRGB(42,47,62)
status.TextColor3 = Color3.fromRGB(220,230,240)
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.TextWrapped = true
status.Text = "Touch controls ready."
status.Parent = panel
Instance.new("UICorner", status).CornerRadius = UDim.new(0,7)

local grid = Instance.new("Frame")
grid.Position = UDim2.fromOffset(9,46)
grid.Size = UDim2.new(1,-18,0,216)
grid.BackgroundTransparency = 1
grid.Parent = panel

local layout = Instance.new("UIGridLayout")
layout.CellSize = UDim2.fromOffset(104,38)
layout.CellPadding = UDim2.fromOffset(5,5)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = grid

local function activate(def, quiet)
    local target = findTarget(def)

    if not target then
        if not quiet then
            status.Text = def.label .. " button not found."
        end
        return false
    end

    local ok = pcall(function()
        target:Activate()
    end)

    if ok and not quiet then
        status.Text = def.label .. " activated."
    end

    return ok
end

for index, def in ipairs(definitions) do
    local b = button(
        grid,
        def.label,
        UDim2.fromOffset(104,38),
        UDim2.new(),
        Color3.fromRGB(48,92,145)
    )

    b.LayoutOrder = index

    b.Activated:Connect(function()
        activate(def, false)
    end)
end

-- Feed spam toggle. Stops when switched off or script is destroyed.
local spamEnabled = false

local spam = button(
    panel,
    "FEED SPAM: OFF",
    UDim2.new(1,-18,0,29),
    UDim2.fromOffset(9,266),
    Color3.fromRGB(105,75,150)
)

spam.Activated:Connect(function()
    spamEnabled = not spamEnabled
    spam.Text = spamEnabled and "FEED SPAM: ON" or "FEED SPAM: OFF"

    if spamEnabled then
        task.spawn(function()
            while spamEnabled do
                local feedDef = definitions[2]
                activate(feedDef, true)
                task.wait(0.35)
            end
        end)
    end
end)

script.Destroying:Connect(function()
    spamEnabled = false
end)

print("[AgaricTouch] Touch panel loaded.")
