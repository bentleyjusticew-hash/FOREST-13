local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ServerStorage = game:GetService("ServerStorage")

local signals = ServerStorage:WaitForChild("ForestSignals")
local roundEnded = signals:WaitForChild("RoundEnded")

local lockerFolder = Workspace:FindFirstChild("ForestHideSpots") or Instance.new("Folder")
lockerFolder.Name = "ForestHideSpots"
lockerFolder.Parent = Workspace
lockerFolder:ClearAllChildren()

local locations = {
    CFrame.new(81, 5, -60),
    CFrame.new(-48, 5, 34),
    CFrame.new(194, 5, 69),
}
local occupiedBy = {}
local lockerOf = {}
local saved = {}

local function setCharacterHidden(player, character, hidden)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then return false end

    if hidden then
        local record = {parts = {}, anchored = root.Anchored, speed = humanoid.WalkSpeed}
        for _, item in ipairs(character:GetDescendants()) do
            if item:IsA("BasePart") then
                record.parts[item] = {Transparency = item.Transparency, CanCollide = item.CanCollide}
                item.Transparency = 1
                item.CanCollide = false
            elseif item:IsA("Decal") or item:IsA("Texture") then
                record.parts[item] = {Transparency = item.Transparency}
                item.Transparency = 1
            elseif item:IsA("Light") then
                record.parts[item] = {Enabled = item.Enabled}
                item.Enabled = false
            end
        end
        saved[player] = record
        root.CFrame = lockerOf[player].CFrame
        root.Anchored = true
        humanoid.WalkSpeed = 0
        player:SetAttribute("IsHidden", true)
        return true
    end

    local record = saved[player]
    if record then
        for item, properties in pairs(record.parts) do
            if item and item.Parent then
                for property, value in pairs(properties) do item[property] = value end
            end
        end
        root.Anchored = record.anchored
        humanoid.WalkSpeed = record.speed
        local locker = lockerOf[player]
        if locker then root.CFrame = locker.CFrame * CFrame.new(0, 0, -5) end
    end
    saved[player] = nil
    player:SetAttribute("IsHidden", false)
    return true
end

local function leaveLocker(player)
    local locker = lockerOf[player]
    if not locker then return end
    local character = player.Character
    if character then setCharacterHidden(player, character, false) end
    occupiedBy[locker] = nil
    lockerOf[player] = nil
    local prompt = locker:FindFirstChildOfClass("ProximityPrompt")
    if prompt then prompt.ActionText = "Hide" end
end

for index, cf in ipairs(locations) do
    local locker = Instance.new("Part")
    locker.Name = "HideLocker" .. index
    locker.Size = Vector3.new(4, 8, 3)
    locker.CFrame = cf
    locker.Anchored = true
    locker.Color = Color3.fromRGB(35, 43, 39)
    locker.Material = Enum.Material.Metal
    locker.Parent = lockerFolder

    local door = Instance.new("Part")
    door.Name = "LockerDoor"
    door.Size = Vector3.new(3.7, 7.6, 0.25)
    door.CFrame = cf * CFrame.new(0, 0, -1.55)
    door.Anchored = true
    door.Color = Color3.fromRGB(49, 60, 53)
    door.Material = Enum.Material.Metal
    door.Parent = lockerFolder

    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Hide"
    prompt.ObjectText = "Old storage locker"
    prompt.HoldDuration = 0.7
    prompt.MaxActivationDistance = 9
    prompt.RequiresLineOfSight = false
    prompt.Parent = locker

    prompt.Triggered:Connect(function(player)
        if lockerOf[player] == locker then
            leaveLocker(player)
            return
        end
        if lockerOf[player] or occupiedBy[locker] then return end
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or humanoid.Health <= 0 or not root then return end
        if player:GetAttribute("Eliminated") or not Workspace:GetAttribute("RoundActive") then return end
        occupiedBy[locker] = player
        lockerOf[player] = locker
        prompt.ActionText = "Exit"
        setCharacterHidden(player, character, true)
    end)
end

Players.PlayerRemoving:Connect(leaveLocker)
roundEnded.Event:Connect(function()
    for player in pairs(lockerOf) do leaveLocker(player) end
end)
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        if lockerOf[player] then leaveLocker(player) end
    end)
end)
for _, player in ipairs(Players:GetPlayers()) do
    player.CharacterAdded:Connect(function()
        if lockerOf[player] then leaveLocker(player) end
    end)
end
