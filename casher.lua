-- Supermarket Together - Cashier Validation Tester
-- Educational tool to probe server-side validation.
-- Use only on a private server you own.

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Events = RS:WaitForChild("Events")
local Payment = Events:WaitForChild("Payment")

local OperatePayment = Payment:WaitForChild("OperatePaymentRE")
local PaymentFinish = Payment:WaitForChild("PaymentFinishRE")

local Cashier = workspace:WaitForChild("Resources"):WaitForChild("Building"):WaitForChild("CashierDesk")

-- Clean up old UI
local oldGui = PlayerGui:FindFirstChild("CashierTester")
if oldGui then oldGui:Destroy() end

-- Create a simple UI
local gui = Instance.new("ScreenGui")
gui.Name = "CashierTester"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(300, 250)
frame.Position = UDim2.new(0.5, -150, 0.5, -125)
frame.BackgroundColor3 = Color3.fromRGB(30, 32, 40)
frame.BorderSizePixel = 0
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 30)
title.Position = UDim2.fromOffset(10, 5)
title.BackgroundTransparency = 1
title.Text = "CASHIER VALIDATION TESTER"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 16
title.Font = Enum.Font.GothamBold
title.Parent = frame

local amountInput = Instance.new("TextBox")
amountInput.Size = UDim2.new(1, -20, 0, 32)
amountInput.Position = UDim2.fromOffset(10, 40)
amountInput.BackgroundColor3 = Color3.fromRGB(50, 52, 60)
amountInput.TextColor3 = Color3.new(1, 1, 1)
amountInput.PlaceholderText = "Amount (e.g., 100, -100, 9e9)"
amountInput.Text = ""
amountInput.Parent = frame

local logLabel = Instance.new("TextLabel")
logLabel.Size = UDim2.new(1, -20, 0, 100)
logLabel.Position = UDim2.fromOffset(10, 80)
logLabel.BackgroundTransparency = 1
logLabel.Text = "Ready."
logLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
logLabel.TextSize = 12
logLabel.Font = Enum.Font.Gotham
logLabel.TextWrapped = true
logLabel.TextXAlignment = Enum.TextXAlignment.Left
logLabel.TextYAlignment = Enum.TextYAlignment.Top
logLabel.Parent = frame

local function addLog(message)
    logLabel.Text = logLabel.Text .. "\n" .. message
    if #logLabel.Text > 300 then
        logLabel.Text = string.sub(logLabel.Text, -300)
    end
    print("[Tester] " .. message)
end

local function testPutCash()
    local amount = tonumber(amountInput.Text)
    if not amount then
        addLog("Invalid amount.")
        return
    end

    addLog("Firing OperatePaymentRE with amount: " .. amount)
    OperatePayment:FireServer(Cashier, amount, "PutCash")

    task.wait(0.5)
    addLog("Firing PaymentFinishRE (PaidFinish)...")
    PaymentFinish:FireServer("PaidFinish", 9, nil)

    addLog("Test complete. Check if balance changed.")
end

local testButton = Instance.new("TextButton")
testButton.Size = UDim2.new(1, -20, 0, 36)
testButton.Position = UDim2.fromOffset(10, 190)
testButton.BackgroundColor3 = Color3.fromRGB(55, 90, 150)
testButton.TextColor3 = Color3.new(1, 1, 1)
testButton.Text = "RUN TEST"
testButton.TextSize = 14
testButton.Font = Enum.Font.GothamBold
testButton.Parent = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 7)
btnCorner.Parent = testButton

testButton.MouseButton1Click:Connect(testPutCash)

addLog("Tester loaded. Use with caution.")
