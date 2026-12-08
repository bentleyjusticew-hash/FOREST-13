local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("GameConfig"))
local spawnPart = Workspace:WaitForChild("CreatureSpawn", 30)
if not spawnPart then warn("[FOREST-13] Missing CreatureSpawn") return end

local creature = Instance.new("Model")
creature.Name = "ForestStalker"

local root = Instance.new("Part")
root.Name = "HumanoidRootPart"
root.Size = Vector3.new(2.4, 5.5, 1.8)
root.Transparency = 0.08
root.Color = Color3.fromRGB(12, 17, 16)
root.Material = Enum.Material.Slate
root.Anchored = false
root.CanCollide = true
root.Position = spawnPart.Position + Vector3.new(0, 4, 0)
root.Parent = creature

local function limb(name, size, offset, color, material)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Color = color
    p.Material = material or Enum.Material.Slate
    p.CanCollide = false
    p.Massless = true
    p.Parent = creature
    p.CFrame = root.CFrame * CFrame.new(offset)
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = root
    weld.Part1 = p
    weld.Parent = p
    return p
end

local head = limb("Head", Vector3.new(2.1, 2.2, 2), Vector3.new(0, 3.1, -0.1), Color3.fromRGB(5, 8, 8))
head.Shape = Enum.PartType.Ball
local eyeL = limb("EyeLeft", Vector3.new(0.22, 0.22, 0.12), Vector3.new(-0.48, 3.2, -1.03), Color3.fromRGB(180, 225, 190), Enum.Material.Neon)
local eyeR = limb("EyeRight", Vector3.new(0.22, 0.22, 0.12), Vector3.new(0.48, 3.2, -1.03), Color3.fromRGB(180, 225, 190), Enum.Material.Neon)
for _, side in ipairs({-1, 1}) do
    limb("LongArm", Vector3.new(0.75, 4.2, 0.8), Vector3.new(side * 1.45, 0.35, 0), Color3.fromRGB(10, 14, 13))
    limb("Leg", Vector3.new(0.9, 3.3, 1), Vector3.new(side * 0.62, -3.5, 0.1), Color3.fromRGB(9, 12, 12))
end

local glow = Instance.new("PointLight")
glow.Color = Color3.fromRGB(145, 205, 164)
glow.Range = 9
glow.Brightness = 0.7
glow.Parent = head

local humanoid = Instance.new("Humanoid")
humanoid.MaxHealth = 1000
humanoid.Health = 1000
humanoid.WalkSpeed = Config.CreatureWalkSpeed
humanoid.HipHeight = 2
humanoid.Parent = creature
creature.PrimaryPart = root
creature.Parent = Workspace
pcall(function() root:SetNetworkOwner(nil) end)

local lastAttack, lastPath = 0, 0
local function nearestTarget()
    local best, bestDistance
    for _, player in ipairs(Players:GetPlayers()) do
        if player:GetAttribute("Eliminated") ~= true and player:GetAttribute("IsHidden") ~= true then
            local character = player.Character
            local targetRoot = character and character:FindFirstChild("HumanoidRootPart")
            local targetHumanoid = character and character:FindFirstChildOfClass("Humanoid")
            if targetRoot and targetHumanoid and targetHumanoid.Health > 0 then
                local distance = (targetRoot.Position - root.Position).Magnitude
                if distance <= Config.CreatureDetectDistance and (not bestDistance or distance < bestDistance) then
                    best, bestDistance = player, distance
                end
            end
        end
    end
    return best, bestDistance
end

while creature.Parent do
    if Workspace:GetAttribute("RoundActive") then
        local player, distance = nearestTarget()
        if player and player.Character then
            local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")
            local targetHumanoid = player.Character:FindFirstChildOfClass("Humanoid")
            if targetRoot and targetHumanoid then
                humanoid.WalkSpeed = Config.CreatureChaseSpeed
                if distance and distance <= Config.CreatureAttackDistance and os.clock() - lastAttack >= Config.CreatureAttackCooldown then
                    lastAttack = os.clock()
                    targetHumanoid:TakeDamage(35)
                end
                if os.clock() - lastPath >= 1 then
                    lastPath = os.clock()
                    local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 6, AgentCanJump = true})
                    local ok = pcall(function() path:ComputeAsync(root.Position, targetRoot.Position) end)
                    if ok and path.Status == Enum.PathStatus.Success then
                        local waypoints = path:GetWaypoints()
                        if #waypoints >= 2 then humanoid:MoveTo(waypoints[2].Position) end
                    else
                        humanoid:MoveTo(targetRoot.Position)
                    end
                end
            end
        else
            humanoid.WalkSpeed = Config.CreatureWalkSpeed
            if os.clock() - lastPath >= 3 then
                lastPath = os.clock()
                humanoid:MoveTo(root.Position + Vector3.new(math.random(-40,40), 0, math.random(-40,40)))
            end
        end
    else
        humanoid:MoveTo(root.Position)
    end
    task.wait(0.25)
end
