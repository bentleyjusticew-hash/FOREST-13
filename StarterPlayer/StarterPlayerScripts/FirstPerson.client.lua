local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
player.CameraMode = Enum.CameraMode.Classic

local remotes = ReplicatedStorage:WaitForChild("ForestRemotes")
local SprintRequest = remotes:WaitForChild("SprintRequest")
local FlashlightRequest = remotes:WaitForChild("FlashlightRequest")
local HudUpdate = remotes:WaitForChild("HudUpdate")

local sprinting = false
local flashlightOn = false
local battery = 100
local light

local function applyCameraMode()
    player.CameraMode = player:GetAttribute("InMenu") and Enum.CameraMode.Classic or Enum.CameraMode.LockFirstPerson
end
player:GetAttributeChangedSignal("InMenu"):Connect(applyCameraMode)
applyCameraMode()

local function attachFlashlight(character)
    local head = character:WaitForChild("Head", 10)
    if not head then return end
    if light then light:Destroy() end
    light = Instance.new("SpotLight")
    light.Name = "PlayerFlashlight"
    light.Angle = 65
    light.Brightness = 2
    light.Range = 42
    light.Enabled = flashlightOn
    light.Parent = head
end

player.CharacterAdded:Connect(attachFlashlight)
if player.Character then attachFlashlight(player.Character) end

local function setFlashlight(value)
    flashlightOn = value and battery > 0
    if light then light.Enabled = flashlightOn end
    FlashlightRequest:FireServer(flashlightOn)
end

UserInputService.InputBegan:Connect(function(input, processed)
    if processed or player:GetAttribute("InMenu") then return end
    if input.KeyCode == Enum.KeyCode.LeftShift then
        sprinting = true
        SprintRequest:FireServer(true)
    elseif input.KeyCode == Enum.KeyCode.F then
        setFlashlight(not flashlightOn)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.LeftShift then
        sprinting = false
        SprintRequest:FireServer(false)
    end
end)

HudUpdate.OnClientEvent:Connect(function(data)
    if typeof(data) ~= "table" then return end
    battery = tonumber(data.battery) or battery
    if battery <= 0 then
        flashlightOn = false
        if light then light.Enabled = false end
    end
end)
