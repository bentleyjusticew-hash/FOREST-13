local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("GameConfig"))
local RoundUpdate = ReplicatedStorage:WaitForChild("ForestRemotes"):WaitForChild("RoundUpdate")

local function announce(message)
    RoundUpdate:FireAllClients(message)
end

while true do
    while #Players:GetPlayers() < Config.MinPlayers do
        announce("Waiting for players...")
        task.wait(5)
    end

    for remaining = Config.IntermissionSeconds, 1, -1 do
        announce("The forest opens in " .. remaining .. "s")
        task.wait(1)
        if #Players:GetPlayers() < Config.MinPlayers then break end
    end

    if #Players:GetPlayers() >= Config.MinPlayers then
        announce("Round started. Find the research clues.")
        for remaining = Config.RoundSeconds, 1, -1 do
            if #Players:GetPlayers() == 0 then break end
            if remaining % 60 == 0 then
                announce("Survive. Time remaining: " .. math.floor(remaining / 60) .. "m")
            end
            task.wait(1)
        end
        announce("Round ended. Return to the lobby.")
        task.wait(8)
    end
end
