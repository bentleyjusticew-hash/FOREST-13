local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("GameConfig"))
local ObjectiveUpdate = ReplicatedStorage:WaitForChild("ForestRemotes"):WaitForChild("ObjectiveUpdate")

local pointsFolder = Workspace:FindFirstChild("ObjectivePoints")
if not pointsFolder then
    warn("[FOREST-13] Create Workspace/ObjectivePoints and add anchored parts named ObjectivePoint.")
    return
end

local points = {}
for _, item in ipairs(pointsFolder:GetChildren()) do
    if item:IsA("BasePart") then
        table.insert(points, item)
    end
end

if #points == 0 then
    warn("[FOREST-13] No objective points found.")
    return
end

local completed = 0
local active = {}
local function activateNext()
    if completed >= Config.ObjectivesToWin then
        ObjectiveUpdate:FireAllClients("complete", completed, Config.ObjectivesToWin)
        return
    end
    local activeCount = 0
    for _ in pairs(active) do activeCount += 1 end
    if completed + activeCount >= Config.ObjectivesToWin then return end

    local available = {}
    for _, point in ipairs(points) do
        if not active[point] then table.insert(available, point) end
    end
    if #available == 0 then return end

    local point = available[math.random(1, #available)]
    active[point] = true
    local prompt = point:FindFirstChildOfClass("ProximityPrompt") or Instance.new("ProximityPrompt")
    prompt.ActionText = "Search"
    prompt.ObjectText = "Forest clue"
    prompt.HoldDuration = 2
    prompt.MaxActivationDistance = 10
    prompt.Parent = point

    prompt.Triggered:Connect(function()
        if not active[point] then return end
        active[point] = nil
        point:SetAttribute("Completed", true)
        completed += 1
        prompt.Enabled = false
        ObjectiveUpdate:FireAllClients("progress", completed, Config.ObjectivesToWin)
        activateNext()
    end)
end

for _ = 1, math.min(Config.ObjectivesToWin, #points) do
    activateNext()
end
