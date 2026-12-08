local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("GameConfig"))
local ObjectiveUpdate = ReplicatedStorage:WaitForChild("ForestRemotes"):WaitForChild("ObjectiveUpdate")
local Signals = ServerStorage:WaitForChild("ForestSignals")
local RoundStarted = Signals:WaitForChild("RoundStarted")
local RoundEnded = Signals:WaitForChild("RoundEnded")

local pointsFolder = Workspace:WaitForChild("ObjectivePoints", 45)
if not pointsFolder then warn("[FOREST-13] Missing ObjectivePoints") return end

local points = {}
for _, item in ipairs(pointsFolder:GetChildren()) do
    if item:IsA("BasePart") then table.insert(points, item) end
end
if #points < Config.ObjectivesToWin then warn("[FOREST-13] Not enough clue points") return end

local completed = 0
local activePoints = {}
local prompts = {}

local function clearRound()
    completed = 0
    table.clear(activePoints)
    for _, point in ipairs(points) do
        point:SetAttribute("Completed", false)
        local prompt = prompts[point]
        if prompt then
            prompt.Enabled = false
            prompt:Destroy()
            prompts[point] = nil
        end
    end
    ObjectiveUpdate:FireAllClients("progress", 0, Config.ObjectivesToWin)
end

local function activateClue(point)
    activePoints[point] = true
    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Collect"
    prompt.ObjectText = "Research evidence"
    prompt.HoldDuration = 2.5
    prompt.MaxActivationDistance = 10
    prompt.RequiresLineOfSight = false
    prompt.Parent = point
    prompts[point] = prompt

    prompt.Triggered:Connect(function(player)
        if not Workspace:GetAttribute("RoundActive") or not activePoints[point] then return end
        activePoints[point] = nil
        point:SetAttribute("Completed", true)
        prompt.Enabled = false
        completed += 1
        ObjectiveUpdate:FireAllClients("progress", completed, Config.ObjectivesToWin)
        if completed >= Config.ObjectivesToWin then
            ObjectiveUpdate:FireAllClients("complete", completed, Config.ObjectivesToWin)
            Signals.ObjectivesComplete:Fire()
            return
        end
    end)
end

local function beginRound()
    clearRound()
    local shuffled = table.clone(points)
    for i = #shuffled, 2, -1 do
        local j = math.random(1, i)
        shuffled[i], shuffled[j] = shuffled[j], shuffled[i]
    end
    for i = 1, Config.ObjectivesToWin do activateClue(shuffled[i]) end
end

RoundStarted.Event:Connect(beginRound)
RoundEnded.Event:Connect(clearRound)
clearRound()
