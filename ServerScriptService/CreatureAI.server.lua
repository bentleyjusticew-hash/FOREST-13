local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("GameConfig"))
local spawnPart = workspace:WaitForChild("CreatureSpawn", 30)
if not spawnPart then
    warn("[FOREST-13] Add Workspace/CreatureSpawn to enable the creature.")
    return
end

local creature = Instance.new("Model")
creature.Name = "ForestStalker"
local root = Instance.new("Part")
root.Name = "HumanoidRootPart"
root.Size = Vector3.new(2, 4, 2)
root.Transparency = 0.25
root.Color = Color3.fromRGB(25, 25, 25)
root.Material = Enum.Material.Slate
root.Anchored = false
root.CanCollide = true
root.Position = spawnPart.Position + Vector3.new(0, 3, 0)
root.Parent = creature

local head = Instance.new("Part")
head.Name = "Head"
head.Size = Vector3.new(2, 2, 2)
head.Shape = Enum.PartType.Ball
head.Color = Color3.fromRGB(10, 10, 10)
head.Material = Enum.Material.Slate
head.CanCollide = false
head.Parent = creature

local weld = Instance.new("WeldConstraint")
weld.Part0 = root
weld.Part1 = head
weld.Parent = root
head.CFrame = root.CFrame * CFrame.new(0, 2.5, 0)

local humanoid = Instance.new("Humanoid")
humanoid.MaxHealth = 1000
humanoid.Health = 1000
humanoid.WalkSpeed = Config.CreatureWalkSpeed
humanoid.Parent = creature
creature.PrimaryPart = root
creature.Parent = workspace

pcall(function() root:SetNetworkOwner(nil) end)

local lastAttack = 0
local lastPath = 0
local currentTarget = nil

local function nearestTarget()
    local bestPlayer, bestDistance
    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character
        local targetRoot = character and character:FindFirstChild("HumanoidRootPart")
        local targetHumanoid = character and character:FindFirstChildOfClass("Humanoid")
        if targetRoot and targetHumanoid and targetHumanoid.Health > 0 then
            local distance = (targetRoot.Position - root.Position).Magnitude
            if distance <= Config.CreatureDetectDistance and (not bestDistance or distance < bestDistance) then
                bestPlayer, bestDistance = player, distance
            end
        end
    end
    return bestPlayer, bestDistance
end

while creature.Parent do
    local player, distance = nearestTarget()
    currentTarget = player
    if player and player.Character then
        local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")
        local targetHumanoid = player.Character:FindFirstChildOfClass("Humanoid")
        if targetRoot and targetHumanoid then
            humanoid.WalkSpeed = Config.CreatureChaseSpeed
            if distance and distance <= Config.CreatureAttackDistance and os.clock() - lastAttack >= Config.CreatureAttackCooldown then
                lastAttack = os.clock()
                targetHumanoid:TakeDamage(25)
            end
            if os.clock() - lastPath >= 1.2 then
                lastPath = os.clock()
                local path = PathfindingService:CreatePath({
                    AgentRadius = 2,
                    AgentHeight = 5,
                    AgentCanJump = true,
                })
                local ok = pcall(function()
                    path:ComputeAsync(root.Position, targetRoot.Position)
                end)
                if ok and path.Status == Enum.PathStatus.Success then
                    local waypoints = path:GetWaypoints()
                    if #waypoints >= 2 then
                        humanoid:MoveTo(waypoints[2].Position)
                    end
                else
                    humanoid:MoveTo(targetRoot.Position)
                end
            end
        end
    else
        humanoid.WalkSpeed = Config.CreatureWalkSpeed
        if os.clock() - lastPath >= 2 then
            lastPath = os.clock()
            local wander = root.Position + Vector3.new(math.random(-35, 35), 0, math.random(-35, 35))
            humanoid:MoveTo(wander)
        end
    end
    task.wait(0.25)
end
