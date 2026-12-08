local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

Players.CharacterAutoLoads = false

local Config = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("GameConfig"))
local RoundUpdate = ReplicatedStorage:WaitForChild("ForestRemotes"):WaitForChild("RoundUpdate")
local Signals = ServerStorage:WaitForChild("ForestSignals")
local ObjectivesComplete = Signals:WaitForChild("ObjectivesComplete")
local RoundStarted = Signals:WaitForChild("RoundStarted")
local RoundEnded = Signals:WaitForChild("RoundEnded")

local active = false
local result = nil
local alive = {}

local function announce(message)
    RoundUpdate:FireAllClients(message)
end

local function aliveCount()
    local count = 0
    for player in pairs(alive) do
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Health > 0 then count += 1 end
    end
    return count
end

local function finishRound(outcome, message)
    if not active then return end
    active = false
    result = outcome
    Workspace:SetAttribute("RoundActive", false)
    RoundEnded:Fire(outcome)
    announce(message)
end

ObjectivesComplete.Event:Connect(function()
    if active then announce("ALL CLUES FOUND — REACH THE EXTRACTION GATE.") end
end)

ExtractionComplete.Event:Connect(function(player)
    if active and player and alive[player] then
        finishRound("Victory", "EXPEDITION COMPLETE — YOU ESCAPED THE FOREST.")
    end
end)

local function preparePlayer(player)
    alive[player] = true
    player:SetAttribute("Eliminated", false)
    player.CharacterAdded:Connect(function(character)
        local humanoid = character:WaitForChild("Humanoid", 10)
        if humanoid then
            humanoid.Died:Connect(function()
                if active and alive[player] then
                    alive[player] = false
                    player:SetAttribute("Eliminated", true)
                    if aliveCount() <= 0 then
                        finishRound("Defeat", "EVERYONE IS DOWN — THE FOREST WINS.")
                    end
                end
            end)
        end
    end)
    player:LoadCharacter()
end

Players.PlayerRemoving:Connect(function(player)
    alive[player] = nil
    if active and aliveCount() <= 0 then
        finishRound("Defeat", "NO ONE IS LEFT IN THE FOREST.")
    end
end)

while true do
    while #Players:GetPlayers() < Config.MinPlayers do
        Workspace:SetAttribute("RoundActive", false)
        announce("WAITING FOR PLAYERS...")
        task.wait(3)
    end

    local cancelled = false
    for remaining = Config.IntermissionSeconds, 1, -1 do
        announce("NEXT EXPEDITION BEGINS IN " .. remaining .. "s")
        task.wait(1)
        if #Players:GetPlayers() < Config.MinPlayers then cancelled = true break end
    end

    if not cancelled then
        alive = {}
        for _, player in ipairs(Players:GetPlayers()) do preparePlayer(player) end
        task.wait(1.5)
        active = true
        result = nil
        Workspace:SetAttribute("RoundActive", true)
        RoundStarted:Fire()
        announce("EXPEDITION STARTED — FIND " .. Config.ObjectivesToWin .. " RESEARCH CLUES.")
        for remaining = Config.RoundSeconds, 1, -1 do
            if not active then break end
            if aliveCount() <= 0 then
                finishRound("Defeat", "THE FOREST HAS TAKEN EVERYONE.")
                break
            end
            if remaining % 30 == 0 then
                announce("TIME REMAINING: " .. math.floor(remaining / 60) .. "m " .. (remaining % 60) .. "s")
            end
            task.wait(1)
        end
        if active then finishRound("Defeat", "TIME'S UP — THE EXPEDITION FAILED.") end
        task.wait(8)
        for _, player in ipairs(Players:GetPlayers()) do
            player:SetAttribute("Eliminated", false)
            player:LoadCharacter()
        end
        task.wait(2)
    end
end
