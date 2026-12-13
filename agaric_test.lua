
-- AGARIC TOUCH PRO V3
-- Delta / iPad
-- Touch-based calibration and action shortcuts.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("AgaricTouchPro")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AgaricTouchPro"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = playerGui

local enabled = true
local armed = nil
local bound = {}
local running = {}
local tokens = {feed=0, split=0}
local dragging = false
local dragStart
local dragOrigin
local dragInput

-- Previously working screenshot positions.
local legacy = {
    fixmouse = {0.685, 0.876},
    x4 = {0.713, 0.670}
}

local actions = {
    {id="split", label="SPLIT", color=Color3.fromRGB(195,105,40)},
    {id="feed", label="FEED", color=Color3.fromRGB(175,135,35)},
    {id="freeze", label="FREEZE", color=Color3.fromRGB(35,115,185)},
    {id="feedlock", label="FEED LOCK"},
    {id="fixmouse", label="FIX MOUSE"},
    {id="x2", label="2X"},
    {id="x3", label="3X"},
    {id="x4", label="4X"},
    {id="x5", label="5X"},
    {id="skins", label="SKINS"}
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    make("UICorner", {
        CornerRadius=UDim.new(0,radius)
    },obj)
end

local function button(parent,text,pos,size,color)
    local b=make("TextButton",{
        Text=text,
        Position=pos,
        Size=size,
        BackgroundColor3=color or Color3.fromRGB(48,91,145),
        TextColor3=Color3.new(1,1,1),
        Font=Enum.Font.GothamBold,
        TextSize=11,
        BorderSizePixel=0,
        AutoButtonColor=true
    },parent)

    round(b,7)
    return b
end

-- Main UI
local panel=make("Frame",{
    Name="Main",
    Size=UDim2.fromOffset(292,455),
    Position=UDim2.new(0,15,0,75),
    BackgroundColor3=Color3.fromRGB(23,26,37),
    BorderSizePixel=0,
    Active=true
},gui)
round(panel,12)

local header=make("Frame",{
    Size=UDim2.new(1,0,0,39),
    BackgroundColor3=Color3.fromRGB(39,46,62),
    BorderSizePixel=0,
    Active=true
},panel)
round(header,12)

make("TextLabel",{
    Size=UDim2.new(1,-50,1,0),
    Position=UDim2.fromOffset(11,0),
    BackgroundTransparency=1,
    Text="AGARIC TOUCH PRO V3",
    Font=Enum.Font.GothamBold,
    TextSize=13,
    TextColor3=Color3.new(1,1,1),
    TextXAlignment=Enum.TextXAlignment.Left
},header)

local hide=button(
    header,"−",UDim2.new(1,-36,0,5),
    UDim2.fromOffset(29,28),
    Color3.fromRGB(160,65,65)
)

local power=button(
    panel,"POWER: ON",
    UDim2.fromOffset(9,46),
    UDim2.new(1,-18,0,29),
    Color3.fromRGB(35,140,90)
)

local grid=make("Frame",{
    Position=UDim2.fromOffset(9,82),
    Size=UDim2.new(1,-18,0,218),
    BackgroundTransparency=1
},panel)

make("UIGridLayout",{
    CellSize=UDim2.fromOffset(133,39),
    CellPadding=UDim2.fromOffset(5,5),
    SortOrder=Enum.SortOrder.LayoutOrder
},grid)

local status=make("TextLabel",{
    Position=UDim2.fromOffset(9,421),
    Size=UDim2.new(1,-18,0,25),
    BackgroundColor3=Color3.fromRGB(42,47,62),
    TextColor3=Color3.fromRGB(225,230,240),
    Text="Ready.",
    TextSize=10,
    Font=Enum.Font.Gotham,
    TextWrapped=true
},panel)
round(status,6)

local function setStatus(s)
    status.Text=s
end

-- Floating button
local opener=button(
    gui,"AG",UDim2.new(0,15,0,75),
    UDim2.fromOffset(49,49),
    Color3.fromRGB(35,125,210)
)
opener.Visible=false
round(opener,25)

-- Calibration instruction
local toast=make("TextLabel",{
    Position=UDim2.new(0.5,-145,0,12),
    Size=UDim2.fromOffset(290,38),
    BackgroundColor3=Color3.fromRGB(35,90,155),
    TextColor3=Color3.new(1,1,1),
    Font=Enum.Font.GothamBold,
    TextSize=11,
    TextWrapped=true,
    Visible=false,
    Active=false
},gui)
round(toast,8)

-- Find a real button at a touch position.
local function visible(obj)
    local p=obj
    while p and p~=playerGui do
        if p:IsA("GuiObject") and not p.Visible then
            return false
        end
        if p:IsA("ScreenGui") and not p.Enabled then
            return false
        end
        p=p.Parent
    end
    return true
end

local function getButtonAt(x,y)
    local shifts={
        Vector2.new(0,0),
        Vector2.new(0,-30),
        Vector2.new(0,30),
        Vector2.new(-20,0),
        Vector2.new(20,0)
    }

    for _,shift in ipairs(shifts) do
        local ok,objects=pcall(function()
            return playerGui:GetGuiObjectsAtPosition(
                math.floor(x+shift.X),
                math.floor(y+shift.Y)
            )
        end)

        if ok then
            for _,obj in ipairs(objects) do
                local current=obj

                while current and current~=playerGui do
                    if current:IsA("GuiButton")
                        and current.Active
                        and visible(current)
                        and not gui:IsAncestorOf(current) then
                        return current
                    end

                    current=current.Parent
                end
            end
        end
    end

    -- Fallback: check actual GUI bounds.
    local candidates={}

    for _,obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("GuiButton")
            and obj.Active
            and visible(obj)
            and not gui:IsAncestorOf(obj) then

            local p=obj.AbsolutePosition
            local s=obj.AbsoluteSize

            if x>=p.X-20 and x<=p.X+s.X+20
                and y>=p.Y-20 and y<=p.Y+s.Y+20 then

                table.insert(candidates,obj)
            end
        end
    end

    table.sort(candidates,function(a,b)
        return a.AbsoluteSize.X*a.AbsoluteSize.Y
            < b.AbsoluteSize.X*b.AbsoluteSize.Y
    end)

    return candidates[1]
end

-- Optional screenshot-coordinate fallback for old working actions.
local function legacyTarget(id)
    local ratio=legacy[id]
    if not ratio then return nil end

    local camera=workspace.CurrentCamera
    if not camera then return nil end

    local top,bottom=GuiService:GetGuiInset()
    local viewport=camera.ViewportSize

    local w=viewport.X+top.X+bottom.X
    local h=viewport.Y+top.Y+bottom.Y

    return getButtonAt(
        ratio[1]*w-top.X,
        ratio[2]*h-top.Y
    )
end

local function resolve(id)
    local target=bound[id]

    if target and target.Parent
        and visible(target) then
        return target
    end

    bound[id]=nil
    return legacyTarget(id)
end

-- Trigger a discovered game GUI button.
local function trigger(target)
    if not target or not target.Parent then
        return false
    end

    if type(firesignal)=="function" then
        local ok=pcall(function()
            firesignal(target.Activated)
        end)
        if ok then return true end
    end

    local ok=pcall(function()
        target:Activate()
    end)

    return ok
end

local function perform(id,quiet)
    if not enabled then return false end

    local target=resolve(id)

    if not target then
        if not quiet then
            setStatus(
                "Not bound: "..id.." - use SET."
            )
        end
        return false
    end

    local ok=trigger(target)

    if ok and not quiet then
        setStatus(id.." triggered.")
    elseif not ok and not quiet then
        setStatus(id.." activation failed.")
    end

    return ok
end

-- Calibration:
-- Tap SET, then tap the REAL game button once.
local function calibrate(action)
    armed=action
    panel.Visible=false
    opener.Visible=true
    opener.Text="X"
    toast.Text="Tap the game's "..action.label.." button now."
    toast.Visible=true
end

local function cancelCalibration()
    if not armed then return end

    armed=nil
    panel.Visible=true
    opener.Visible=false
    toast.Visible=false
    opener.Text="AG"
    setStatus("Calibration cancelled.")
end

opener.Activated:Connect(function()
    if armed then
        cancelCalibration()
    else
        panel.Visible=true
        opener.Visible=false
    end
end)

UIS.InputBegan:Connect(function(input,processed)
    if not armed then return end

    if input.UserInputType~=Enum.UserInputType.Touch
        and input.UserInputType~=Enum.UserInputType.MouseButton1 then
        return
    end

    local action=armed
    local p=input.Position
    local target=getButtonAt(p.X,p.Y)

    if target then
        bound[action.id]=target
        armed=nil

        panel.Visible=true
        opener.Visible=false
        opener.Text="AG"
        toast.Visible=false

        setStatus(
            "Bound "..action.label.." -> "..target.Name
        )
    else
        toast.Text="No game button detected. Tap directly on "..action.label.."."
    end
end)

-- Create action and SET buttons.
for index,action in ipairs(actions) do
    local tile=make("Frame",{
        BackgroundTransparency=1,
        Size=UDim2.fromOffset(133,39),
        LayoutOrder=index
    },grid)

    local actionButton=button(
        tile,
        action.label,
        UDim2.fromOffset(94,39),
        UDim2.new(0,0,0,0),
        action.color
    )

    local setButton=button(
        tile,
        "SET",
        UDim2.fromOffset(34,39),
        UDim2.new(1,-34,0,0),
        Color3.fromRGB(105,75,145)
    )

    actionButton.Activated:Connect(function()
        perform(action.id,false)
    end)

    setButton.Activated:Connect(function()
        calibrate(action)
    end)
end

-- Repeating actions.
local function stopRepeat(id)
    running[id]=false
    tokens[id]+=1
end

local function startRepeat(id,interval)
    if not enabled then
        setStatus("Power is OFF.")
        return
    end

    if not resolve(id) then
        setStatus("SET the "..id.." button first.")
        return
    end

    stopRepeat(id)
    tokens[id]+=1

    local thisToken=tokens[id]
    running[id]=true

    task.spawn(function()
        while running[id]
            and enabled
            and thisToken==tokens[id]
            and gui.Parent do

            if not perform(id,true) then
                stopRepeat(id)
                setStatus("Stopped: "..id.." target unavailable.")
                return
            end

            task.wait(interval)
        end
    end)
end

-- Repeat controls
local feedSpam=button(
    panel,
    "FAST FEED: OFF",
    UDim2.fromOffset(135,32),
    UDim2.fromOffset(9,311),
    Color3.fromRGB(105,75,150)
)

local splitSpam=button(
    panel,
    "SPLIT SPAM: OFF",
    UDim2.fromOffset(135,32),
    UDim2.fromOffset(149,311),
    Color3.fromRGB(105,75,150)
)

feedSpam.Activated:Connect(function()
    if running.feed then
        stopRepeat("feed")
        feedSpam.Text="FAST FEED: OFF"
        feedSpam.BackgroundColor3=Color3.fromRGB(105,75,150)
    else
        startRepeat("feed",0.15)
        if running.feed then
            feedSpam.Text="FAST FEED: ON"
            feedSpam.BackgroundColor3=Color3.fromRGB(35,145,90)
        end
    end
end)

splitSpam.Activated:Connect(function()
    if running.split then
        stopRepeat("split")
        splitSpam.Text="SPLIT SPAM: OFF"
        splitSpam.BackgroundColor3=Color3.fromRGB(105,75,150)
    else
        startRepeat("split",0.15)
        if running.split then
            splitSpam.Text="SPLIT SPAM: ON"
            splitSpam.BackgroundColor3=Color3.fromRGB(35,145,90)
        end
    end
end)

-- Master power
power.Activated:Connect(function()
    enabled=not enabled

    if not enabled then
        stopRepeat("feed")
        stopRepeat("split")
        feedSpam.Text="FAST FEED: OFF"
        splitSpam.Text="SPLIT SPAM: OFF"
        feedSpam.BackgroundColor3=Color3.fromRGB(105,75,150)
        splitSpam.BackgroundColor3=Color3.fromRGB(105,75,150)

        power.Text="POWER: OFF"
        power.BackgroundColor3=Color3.fromRGB(165,65,65)
        setStatus("All shortcuts disabled.")
    else
        power.Text="POWER: ON"
        power.BackgroundColor3=Color3.fromRGB(35,140,90)
        setStatus("Shortcuts enabled.")
    end
end)

-- Hide / show
hide.Activated:Connect(function()
    if armed then
        cancelCalibration()
        return
    end

    opener.Position=UDim2.new(
        0,
        panel.Position.X.Offset,
        0,
        panel.Position.Y.Offset
    )

    panel.Visible=false
    opener.Visible=true
    opener.Text="AG"
end)

-- Drag panel from header.
header.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.Touch
        or input.UserInputType==Enum.UserInputType.MouseButton1 then

        dragging=true
        dragInput=input
        dragStart=input.Position
        dragOrigin=panel.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if not dragging then return end

    if input==dragInput
        or input.UserInputType==Enum.UserInputType.Touch
        or input.UserInputType==Enum.UserInputType.MouseMovement then

        local delta=input.Position-dragStart
        local camera=workspace.CurrentCamera
        if not camera then return end

        local x=math.clamp(
            dragOrigin.X.Offset+delta.X,
            0,
            math.max(0,camera.ViewportSize.X-panel.AbsoluteSize.X)
        )

        local y=math.clamp(
            dragOrigin.Y.Offset+delta.Y,
            0,
            math.max(0,camera.ViewportSize.Y-panel.AbsoluteSize.Y)
        )

        panel.Position=UDim2.new(0,x,0,y)
    end
end)

UIS.InputEnded:Connect(function(input)
    if input==dragInput then
        dragging=false
        dragInput=nil
    end
end)

print("[Agaric Touch Pro V3] Loaded.")
