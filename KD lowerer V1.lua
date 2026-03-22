
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer

local loweringEnabled = false
local antiAFKEnabled = false

if CoreGui:FindFirstChild("CustomNotify") then
    CoreGui.CustomNotify:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CustomNotify"
ScreenGui.Parent = CoreGui

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 260, 0, 140) 
Frame.Position = UDim2.new(1, -270, 0, 50)
Frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Frame.Parent = ScreenGui

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(170, 0, 255)
Stroke.Thickness = 2
Stroke.Parent = Frame

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 6)
Corner.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -10, 0, 20)
Title.Position = UDim2.new(0, 5, 0, 5)
Title.BackgroundTransparency = 1
Title.Text = "KD lowerer V2"
Title.TextColor3 = Color3.fromRGB(255,255,255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 16
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Frame

local Desc = Instance.new("TextLabel")
Desc.Size = UDim2.new(1, -10, 0, 20)
Desc.Position = UDim2.new(0, 5, 0, 25)
Desc.BackgroundTransparency = 1
Desc.Text = "idle"
Desc.TextColor3 = Color3.fromRGB(200,200,200)
Desc.Font = Enum.Font.SourceSans
Desc.TextSize = 14
Desc.TextXAlignment = Enum.TextXAlignment.Left
Desc.Parent = Frame

local KDLabel = Instance.new("TextLabel")
KDLabel.Size = UDim2.new(1, -10, 0, 20)
KDLabel.Position = UDim2.new(0, 5, 0, 50)
KDLabel.BackgroundTransparency = 1
KDLabel.Text = "kills: 0 | deaths: 0 | kd: 0"
KDLabel.TextColor3 = Color3.fromRGB(255,255,255)
KDLabel.Font = Enum.Font.SourceSansBold
KDLabel.TextSize = 14
KDLabel.TextXAlignment = Enum.TextXAlignment.Left
KDLabel.Parent = Frame

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(1, -10, 0, 25)
ToggleBtn.Position = UDim2.new(0, 5, 0, 75)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
ToggleBtn.Text = "Lowerer: OFF"
ToggleBtn.TextColor3 = Color3.fromRGB(255,255,255)
ToggleBtn.Font = Enum.Font.SourceSansBold
ToggleBtn.TextSize = 14
ToggleBtn.Parent = Frame

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0, 4)
BtnCorner.Parent = ToggleBtn

local AntiAFKBtn = Instance.new("TextButton")
AntiAFKBtn.Size = UDim2.new(1, -10, 0, 25)
AntiAFKBtn.Position = UDim2.new(0, 5, 0, 105)
AntiAFKBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
AntiAFKBtn.Text = "Anti-AFK: OFF"
AntiAFKBtn.TextColor3 = Color3.fromRGB(255,255,255)
AntiAFKBtn.Font = Enum.Font.SourceSansBold
AntiAFKBtn.TextSize = 14
AntiAFKBtn.Parent = Frame

local AntiCorner = Instance.new("UICorner")
AntiCorner.CornerRadius = UDim.new(0, 4)
AntiCorner.Parent = AntiAFKBtn

local dragging, dragInput, dragStart, startPos

local function update(input)
    local delta = input.Position - dragStart
    Frame.Position = UDim2.new(
        startPos.X.Scale,
        startPos.X.Offset + delta.X,
        startPos.Y.Scale,
        startPos.Y.Offset + delta.Y
    )
end

Frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Frame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

Frame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

ToggleBtn.MouseButton1Click:Connect(function()
    loweringEnabled = not loweringEnabled
    ToggleBtn.Text = "Lowerer: " .. (loweringEnabled and "ON" or "OFF")
end)

AntiAFKBtn.MouseButton1Click:Connect(function()
    antiAFKEnabled = not antiAFKEnabled
    AntiAFKBtn.Text = "Anti-AFK: " .. (antiAFKEnabled and "ON" or "OFF")
end)

player.Idled:Connect(function()
    if antiAFKEnabled then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)

        if not loweringEnabled then
            Desc.Text = "idle"
            continue
        end

        local Character = workspace:FindFirstChild(player.Name)

        if not Character then
            ReplicatedStorage.Remotes.SpawnCharacter:InvokeServer("West")
            Desc.Text = "spawning..."
            task.wait(3)
            continue
        end

        for _ = 1, 20 do
            Character.Health.Drowning:FireServer(5)
            task.wait(0.01)
        end

        ReplicatedStorage.Remotes.ResetCharacter:FireServer()
        Desc.Text = "lowering KD..."

        task.wait(6.7)

        local success, timerText = pcall(function()
            return player.PlayerGui.RespawnMenu.MainFrame.Transitions
                .RespawnScreen.RespawnOptions.WestSpawnButton.Timer.Text
        end)

        local timeLeft = 0
        if success and timerText then
            timeLeft = tonumber(timerText:match("%d+")) or 0
        end

        task.wait(timeLeft + 2)

        ReplicatedStorage.Remotes.SpawnCharacter:InvokeServer("West")
    end
end)

task.spawn(function()
    while true do
        task.wait(5)

        local statsFolder = ReplicatedStorage:FindFirstChild("Players")
        if not statsFolder then continue end

        local plrFolder = statsFolder:FindFirstChild(player.Name)
        if not plrFolder then continue end

        local stats = plrFolder:FindFirstChild("Status")
            and plrFolder.Status:FindFirstChild("Journey")
            and plrFolder.Status.Journey:FindFirstChild("Statistics")

        if not stats then continue end

        local kills = stats:GetAttribute("Kills") or 0
        local deaths = stats:GetAttribute("Deaths") or 0

        local kd = deaths == 0 and kills or (kills / deaths)

        KDLabel.Text =
            "kills: " .. kills ..
            " | deaths: " .. deaths ..
            " | kd: " .. string.format("%.2f", kd)
    end
end)