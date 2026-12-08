local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RoundUpdate = ReplicatedStorage:WaitForChild("ForestRemotes"):WaitForChild("RoundUpdate")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local signals = ServerStorage:WaitForChild("ForestSignals")
local objectivesComplete = signals:WaitForChild("ObjectivesComplete")
local extractionComplete = signals:WaitForChild("ExtractionComplete")
local roundStarted = signals:WaitForChild("RoundStarted")
local roundEnded = signals:WaitForChild("RoundEnded")

local point = Workspace:WaitForChild("ExtractionPoint", 60)
if not point then
    warn("[FOREST-13] ExtractionPoint missing; victory extraction disabled.")
    return
end

local unlocked = false
local prompt = Instance.new("ProximityPrompt")
prompt.Name = "ExtractionPrompt"
prompt.ActionText = "Escape"
prompt.ObjectText = "Emergency extraction"
prompt.HoldDuration = 3
prompt.MaxActivationDistance = 12
prompt.RequiresLineOfSight = false
prompt.Enabled = false
prompt.Parent = point

objectivesComplete.Event:Connect(function()
    unlocked = true
    prompt.Enabled = true
    point.Transparency = 0.25
    point.Color = Color3.fromRGB(112, 190, 145)
    point.Material = Enum.Material.Neon
end)

roundStarted.Event:Connect(function()
    unlocked = false
    prompt.Enabled = false
    point.Transparency = 1
end)

roundEnded.Event:Connect(function()
    prompt.Enabled = false
end)

prompt.Triggered:Connect(function(player)
    if not unlocked or not Workspace:GetAttribute("RoundActive") then return end
    if player:GetAttribute("Eliminated") then return end
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return end
    local missingTeammates = {}
    for _, teammate in ipairs(Players:GetPlayers()) do
        if teammate:GetAttribute("Eliminated") ~= true then
            local teammateCharacter = teammate.Character
            local teammateRoot = teammateCharacter and teammateCharacter:FindFirstChild("HumanoidRootPart")
            local teammateHumanoid = teammateCharacter and teammateCharacter:FindFirstChildOfClass("Humanoid")
            if teammateHumanoid and teammateHumanoid.Health > 0 then
                if not teammateRoot or (teammateRoot.Position - point.Position).Magnitude > 18 then
                    table.insert(missingTeammates, teammate.Name)
                end
            end
        end
    end
    if #missingTeammates > 0 then
        RoundUpdate:FireAllClients("REGROUP — EVERY SURVIVING PLAYER MUST REACH THE GATE.")
        return
    end
    unlocked = false
    prompt.Enabled = false
    extractionComplete:Fire(player)
end)
