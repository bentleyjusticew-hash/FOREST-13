local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("GameConfig"))
local Remotes = ReplicatedStorage:WaitForChild("ForestRemotes")
local SprintRequest = Remotes:WaitForChild("SprintRequest")
local FlashlightRequest = Remotes:WaitForChild("FlashlightRequest")
local HudUpdate = Remotes:WaitForChild("HudUpdate")

local state = {}

local function sendHud(player)
    local data = state[player]
    if data then
        HudUpdate:FireClient(player, {
            stamina = math.floor(data.stamina),
            battery = math.floor(data.battery),
            flashlightOn = data.flashlightOn,
        })
    end
end

local function setupPlayer(player)
    state[player] = {
        stamina = Config.MaxStamina,
        battery = Config.FlashlightMaxBattery,
        sprinting = false,
        flashlightOn = false,
    }
    player.CharacterAdded:Connect(function(character)
        local humanoid = character:WaitForChild("Humanoid", 10)
        if humanoid then
            humanoid.WalkSpeed = Config.WalkSpeed
        end
    end)
    sendHud(player)
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player)
    state[player] = nil
end)
for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end

SprintRequest.OnServerEvent:Connect(function(player, wantsSprint)
    local data = state[player]
    if not data or typeof(wantsSprint) ~= "boolean" then return end
    data.sprinting = wantsSprint and data.stamina > 1 and player:GetAttribute("IsHidden") ~= true
end)

FlashlightRequest.OnServerEvent:Connect(function(player, wantsOn)
    local data = state[player]
    if not data or typeof(wantsOn) ~= "boolean" then return end
    data.flashlightOn = wantsOn and data.battery > 0 and player:GetAttribute("IsHidden") ~= true
    sendHud(player)
end)

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
    elapsed += dt
    for player, data in pairs(state) do
        if data.sprinting and data.stamina > 0 then
            data.stamina = math.max(0, data.stamina - Config.StaminaDrainPerSecond * dt)
        else
            data.stamina = math.min(Config.MaxStamina, data.stamina + Config.StaminaRegenPerSecond * dt)
        end

        if player:GetAttribute("IsHidden") == true then data.flashlightOn = false end
        if data.flashlightOn then
            data.battery = math.max(0, data.battery - Config.FlashlightDrainPerSecond * dt)
            if data.battery <= 0 then data.flashlightOn = false end
        end

        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = player:GetAttribute("IsHidden") and 0 or ((data.sprinting and data.stamina > 0) and Config.SprintSpeed or Config.WalkSpeed)
        end
    end

    if elapsed >= 0.2 then
        elapsed = 0
        for player in pairs(state) do sendHud(player) end
    end
end)
