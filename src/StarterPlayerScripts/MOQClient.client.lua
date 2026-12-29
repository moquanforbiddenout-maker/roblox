-- MOQ 安全客户端面板
-- 放入 StarterPlayer > StarterPlayerScripts
-- 仅用于你自己的 Roblox Studio 体验。

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local config = require(ReplicatedStorage:WaitForChild("MOQConfig"))

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MOQControlPanel"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local openButton = Instance.new("TextButton")
openButton.Name = "OpenMOQ"
openButton.Size = UDim2.fromOffset(58, 42)
openButton.Position = UDim2.new(0, 14, 0.5, -21)
openButton.Text = "MOQ"
openButton.TextSize = 16
openButton.Font = Enum.Font.GothamBold
openButton.TextColor3 = Color3.new(1, 1, 1)
openButton.BackgroundColor3 = config.AccentColor
openButton.Parent = screenGui
Instance.new("UICorner", openButton).CornerRadius = UDim.new(0, 12)

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(280, 190)
panel.Position = UDim2.new(0.5, -140, 0.5, -95)
panel.BackgroundColor3 = config.BackgroundColor
panel.Visible = false
panel.Parent = screenGui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -24, 0, 42)
title.Position = UDim2.fromOffset(12, 8)
title.BackgroundTransparency = 1
title.Text = config.PanelTitle
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 54)
status.Position = UDim2.fromOffset(12, 55)
status.BackgroundTransparency = 1
status.Text = "项目已启动。这里可以添加自己游戏内的合法功能。"
status.TextWrapped = true
status.TextColor3 = Color3.fromRGB(215, 222, 235)
status.TextSize = 13
status.Font = Enum.Font.Gotham
status.Parent = panel

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(1, -24, 0, 38)
closeButton.Position = UDim2.new(0, 12, 1, -50)
closeButton.Text = "关闭面板"
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.BackgroundColor3 = config.AccentColor
closeButton.TextSize = 14
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = panel
Instance.new("UICorner", closeButton).CornerRadius = UDim.new(0, 9)

local function setPanelVisible(visible)
    panel.Visible = visible
end

openButton.Activated:Connect(function()
    setPanelVisible(not panel.Visible)
end)

closeButton.Activated:Connect(function()
    setPanelVisible(false)
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then
        return
    end

    if input.KeyCode == config.ToggleKey then
        setPanelVisible(not panel.Visible)
    end
end)
