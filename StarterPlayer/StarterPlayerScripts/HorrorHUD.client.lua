local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("ForestRemotes")
local HudUpdate = remotes:WaitForChild("HudUpdate")
local ObjectiveUpdate = remotes:WaitForChild("ObjectiveUpdate")
local RoundUpdate = remotes:WaitForChild("RoundUpdate")

local gui = Instance.new("ScreenGui")
gui.Name = "Forest13HUD"
gui.ResetOnSpawn = false
gui.Enabled = not player:GetAttribute("InMenu")
gui.Parent = player:WaitForChild("PlayerGui")

player:GetAttributeChangedSignal("InMenu"):Connect(function()
    gui.Enabled = not player:GetAttribute("InMenu")
end)

local function makeLabel(name, position, size)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Position = position
    label.Size = size
    label.BackgroundColor3 = Color3.fromRGB(8, 10, 12)
    label.BackgroundTransparency = 0.25
    label.TextColor3 = Color3.fromRGB(235, 235, 235)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 16
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = gui
    return label
end

local status = makeLabel("Status", UDim2.fromOffset(18, 18), UDim2.fromOffset(260, 34))
status.Text = "FOREST-13  |  Stay together."
local resources = makeLabel("Resources", UDim2.new(0, 18, 1, -58), UDim2.fromOffset(280, 36))
resources.Text = "STAMINA 100   BATTERY 100"
local objective = makeLabel("Objective", UDim2.new(1, -290, 0, 18), UDim2.fromOffset(270, 34))
objective.TextXAlignment = Enum.TextXAlignment.Right
objective.Text = "Find the missing research clues"

HudUpdate.OnClientEvent:Connect(function(data)
    if typeof(data) ~= "table" then return end
    resources.Text = string.format("STAMINA %d   BATTERY %d", data.stamina or 0, data.battery or 0)
end)

ObjectiveUpdate.OnClientEvent:Connect(function(kind, done, total)
    if kind == "complete" then
        objective.Text = "All clues found. Find a way out!"
    else
        objective.Text = string.format("Research clues: %d / %d", done or 0, total or 0)
    end
end)

RoundUpdate.OnClientEvent:Connect(function(message)
    if typeof(message) == "string" then status.Text = message end
end)
