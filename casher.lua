
-- Supermarket Together - Cashier & Economy Helper
-- Based on the RemoteEvents you discovered.

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Events = RS:WaitForChild("Events")
local Payment = Events:WaitForChild("Payment")
local System = Events:WaitForChild("System")
local Gold = Events:WaitForChild("Gold")

local Cashier = workspace
    :WaitForChild("Resources")
    :WaitForChild("Building")
    :WaitForChild("CashierDesk")

-- Remote events
local ChangeStatus = Payment:WaitForChild("ChangeCashierStatusRE")
local OperatePayment = Payment:WaitForChild("OperatePaymentRE")
local FinishPayment = Payment:WaitForChild("PaymentFinishRE")

local PaymentMethod = Payment:WaitForChild("PaymentMethodRE")
local RateTab = System:WaitForChild("RateTabRE")
local GoldIncome = Gold:WaitForChild("GoldIncomeRE")

-- State
local Enabled = true

-- Remove old interface
local Old = PlayerGui:FindFirstChild("SupermarketHelper")
if Old then
    Old:Destroy()
end

-- Interface
local GUI = Instance.new("ScreenGui")
GUI.Name = "SupermarketHelper"
GUI.ResetOnSpawn = false
GUI.Parent = PlayerGui

local Frame = Instance.new("Frame")
Frame.Size = UDim2.fromOffset(310, 390)
Frame.Position = UDim2.new(0.5, -155, 0.5, -195)
Frame.BackgroundColor3 = Color3.fromRGB(28, 30, 38)
Frame.BorderSizePixel = 0
Frame.Parent = GUI

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Frame

local function MakeLabel(text, y, height)
    local obj = Instance.new("TextLabel")
    obj.Size = UDim2.new(1, -20, 0, height)
    obj.Position = UDim2.fromOffset(10, y)
    obj.BackgroundTransparency = 1
    obj.TextColor3 = Color3.new(1, 1, 1)
    obj.Text = text
    obj.TextSize = 14
    obj.Font = Enum.Font.Gotham
    obj.Parent = Frame
    return obj
end

local function MakeButton(text, y, callback)
    local obj = Instance.new("TextButton")
    obj.Size = UDim2.new(1, -20, 0, 36)
    obj.Position = UDim2.fromOffset(10, y)
    obj.BackgroundColor3 = Color3.fromRGB(55, 90, 150)
    obj.TextColor3 = Color3.new(1, 1, 1)
    obj.Text = text
    obj.TextSize = 14
    obj.Font = Enum.Font.GothamBold
    obj.Parent = Frame

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = obj

    obj.MouseButton1Click:Connect(callback)
    return obj
end

local function MakeInput(placeholder, y)
    local obj = Instance.new("TextBox")
    obj.Size = UDim2.new(1, -20, 0, 32)
    obj.Position = UDim2.fromOffset(10, y)
    obj.BackgroundColor3 = Color3.fromRGB(45, 47, 56)
    obj.TextColor3 = Color3.new(1, 1, 1)
    obj.PlaceholderColor3 = Color3.fromRGB(170, 170, 170)
    obj.PlaceholderText = placeholder
    obj.Text = ""
    obj.TextSize = 14
    obj.Font = Enum.Font.Gotham
    obj.ClearTextOnFocus = false
    obj.Parent = Frame
    return obj
end

MakeLabel("SUPERMARKET HELPER", 7, 25)

local Status = MakeLabel("Status: Starting...", 32, 22)

local AmountInput = MakeInput("Actual cash received", 60)

local function SetStatus(message)
    Status.Text = "Status: " .. message
    print("[Supermarket Helper] " .. message)
end

-- Cashier activation
local function SetCashier(enabled)
    Enabled = enabled

    ChangeStatus:FireServer(
        "ChangeCashierStatus",
        Cashier,
        enabled
    )

    SetStatus(enabled and "Cashier activated" or "Cashier deactivated")
end

-- Cash operation
local function PutCash()
    if not Enabled then
        SetStatus("Activate cashier first")
        return
    end

    local amount = tonumber(AmountInput.Text)

    if not amount or amount <= 0
        or amount ~= amount
        or amount == math.huge then
        SetStatus("Enter a valid cash amount")
        return
    end

    OperatePayment:FireServer(
        Cashier,
        amount,
        "PutCash"
    )

    SetStatus("Cash operation requested: " .. amount)
end

-- Finish an actual completed transaction
local function CompletePayment()
    if not Enabled then return end

    FinishPayment:FireServer(
        "PaidFinish",
        9,
        nil
    )

    SetStatus("Payment completion requested")
end

MakeButton("ACTIVATE CASHIER", 100, function()
    SetCashier(true)
end)

MakeButton("DEACTIVATE CASHIER", 142, function()
    SetCashier(false)
end)

MakeButton("PUT CASH", 184, PutCash)

MakeButton("FINISH TRANSACTION", 226, CompletePayment)

-- Selling price calculator
local MarketInput = MakeInput("Enter product market price", 270)

local PriceResult = MakeLabel("Suggested selling price: --", 304, 25)

MakeButton("CALCULATE SELLING PRICE", 337, function()
    local marketPrice = tonumber(MarketInput.Text)

    if not marketPrice or marketPrice <= 0 then
        PriceResult.Text = "Enter a valid market price"
        return
    end

    -- Published pricing guidance:
    -- Stay slightly below 2x market price.
    local recommended = math.floor(
        (marketPrice * 2 - 0.01) * 100 + 0.5
    ) / 100

    PriceResult.Text = "Suggested price: " .. recommended
end)

-- Close interface
local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(25, 25)
Close.Position = UDim2.new(1, -30, 0, 5)
Close.Text = "X"
Close.TextColor3 = Color3.new(1, 1, 1)
Close.BackgroundColor3 = Color3.fromRGB(160, 55, 55)
Close.Parent = Frame

Close.MouseButton1Click:Connect(function()
    GUI:Destroy()
end)

-- Monitor incoming server notifications
PaymentMethod.OnClientEvent:Connect(function(...)
    print("[PAYMENT METHOD]", ...)
end)

GoldIncome.OnClientEvent:Connect(function(...)
    print("[GOLD INCOME]", ...)
end)

RateTab.OnClientEvent:Connect(function(data)
    print("[PRODUCT RATES] Received")

    if type(data) == "table" then
        local count = 0

        for item, value in pairs(data) do
            count = count + 1
            print(item, value)
        end

        print("Total products:", count)
    else
        print("Unexpected rate data:", data)
    end
end)

-- Activate cashier on startup
SetCashier(true)

print("Supermarket Helper loaded!")
print("Payment, rate and gold monitoring enabled.")

