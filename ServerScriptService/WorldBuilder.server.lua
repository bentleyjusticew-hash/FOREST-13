-- FOREST-13 procedural map builder
-- Builds the complete playable blockout map when the server starts.
-- Replace generated placeholder geometry with custom meshes later if desired.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Terrain = Workspace.Terrain

local existing = Workspace:FindFirstChild("ForestMap")
if existing then existing:Destroy() end
local map = Instance.new("Folder")
map.Name = "ForestMap"
map.Parent = Workspace

local function part(name, size, cf, color, material, parent, anchored, transparency)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.Anchored = anchored ~= false
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Transparency = transparency or 0
    p.Parent = parent or map
    return p
end

local function model(name, parent)
    local m = Instance.new("Model")
    m.Name = name
    m.Parent = parent or map
    return m
end

-- Atmosphere and lighting
Lighting.ClockTime = 0.4
Lighting.Brightness = 1
Lighting.Ambient = Color3.fromRGB(24, 31, 38)
Lighting.OutdoorAmbient = Color3.fromRGB(12, 19, 25)
Lighting.FogColor = Color3.fromRGB(18, 28, 34)
Lighting.FogStart = 45
Lighting.FogEnd = 260
Lighting.EnvironmentDiffuseScale = 0.25
Lighting.EnvironmentSpecularScale = 0.15

local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmosphere.Density = 0.42
atmosphere.Offset = 0.12
atmosphere.Color = Color3.fromRGB(135, 157, 169)
atmosphere.Decay = Color3.fromRGB(35, 48, 58)
atmosphere.Glare = 0.08
atmosphere.Haze = 2.2
atmosphere.Parent = Lighting

local bloom = Lighting:FindFirstChild("ForestBloom") or Instance.new("BloomEffect")
bloom.Name = "ForestBloom"
bloom.Intensity = 0.22
bloom.Size = 24
bloom.Threshold = 1.7
bloom.Parent = Lighting

local color = Lighting:FindFirstChild("ForestColor") or Instance.new("ColorCorrectionEffect")
color.Name = "ForestColor"
color.Brightness = -0.08
color.Contrast = 0.18
color.Saturation = -0.28
color.TintColor = Color3.fromRGB(184, 207, 218)
color.Parent = Lighting

-- Ground and perimeter
Terrain:FillBlock(CFrame.new(0, -8, 0), Vector3.new(620, 16, 620), Enum.Material.Ground)
Terrain:FillBlock(CFrame.new(0, -1, 0), Vector3.new(600, 2, 600), Enum.Material.Grass)
part("Central trail", Vector3.new(18, 0.5, 390), CFrame.new(0, 1, 0), Color3.fromRGB(65, 59, 48), Enum.Material.Ground)
part("North trail", Vector3.new(220, 0.5, 14), CFrame.new(0, 1, -105), Color3.fromRGB(65, 59, 48), Enum.Material.Ground)
part("South trail", Vector3.new(170, 0.5, 14), CFrame.new(20, 1, 125), Color3.fromRGB(65, 59, 48), Enum.Material.Ground)

-- Tree generator: trunk plus layered low-poly evergreen canopy.
local rng = Random.new(13013)
local treeFolder = model("PineForest")
local function makeTree(x, z, scale)
    local height = rng:NextNumber(18, 30) * scale
    local trunk = part("Pine trunk", Vector3.new(2.2, height, 2.2) * scale,
        CFrame.new(x, 1 + height/2, z), Color3.fromRGB(66, 48, 34), Enum.Material.Wood, treeFolder)
    trunk.Shape = Enum.PartType.Cylinder
    for layer = 1, 4 do
        local h = height * (0.23 + layer * 0.14)
        local radius = (8 - layer * 1.15) * scale
        local crown = part("Evergreen crown", Vector3.new(radius*2, height*0.42, radius*2),
            CFrame.new(x, 1 + h, z), layer % 2 == 0 and Color3.fromRGB(18, 48, 43) or Color3.fromRGB(22, 58, 49),
            Enum.Material.Grass, treeFolder)
        crown.Shape = Enum.PartType.Ball
        crown.CanCollide = false
    end
end

-- Keep a playable corridor around the main trails and buildings.
for x = -275, 275, 22 do
    for z = -275, 275, 22 do
        local nearTrail = math.abs(x) < 18 or (math.abs(z + 105) < 18) or (math.abs(z - 125) < 18 and math.abs(x-20) < 95)
        local nearCamp = (math.abs(x) < 55 and math.abs(z) < 45)
        local nearCabin = (math.abs(x-92) < 38 and math.abs(z+70) < 35)
        if not nearTrail and not nearCamp and not nearCabin and rng:NextNumber() > 0.12 then
            makeTree(x + rng:NextNumber(-7,7), z + rng:NextNumber(-7,7), rng:NextNumber(0.75,1.25))
        end
    end
end

-- Rock clusters and fallen logs as navigation cover.
local rockFolder = model("RocksAndLogs")
for i = 1, 55 do
    local x, z = rng:NextNumber(-260,260), rng:NextNumber(-260,260)
    if math.abs(x) > 24 and math.abs(z) > 24 then
        local rock = part("Mossy boulder", Vector3.new(rng:NextNumber(4,10), rng:NextNumber(3,7), rng:NextNumber(4,9)),
            CFrame.new(x, 1.5, z) * CFrame.Angles(0, rng:NextNumber(0,6), rng:NextNumber(-0.2,0.2)),
            Color3.fromRGB(54,65,62), Enum.Material.Rock, rockFolder)
        rock.Shape = Enum.PartType.Ball
    end
end

-- Spawn clearing and abandoned ranger camp.
local camp = model("RangerCamp")
part("Camp floor", Vector3.new(72,1,58), CFrame.new(0,1,0), Color3.fromRGB(74,69,58), Enum.Material.Ground, camp)
part("Fire ring", Vector3.new(8,0.7,8), CFrame.new(-20,1.6,8), Color3.fromRGB(65,63,60), Enum.Material.Rock, camp).Shape = Enum.PartType.Cylinder
local fireCore = part("Cold firepit", Vector3.new(3,0.4,3), CFrame.new(-20,2,8), Color3.fromRGB(24,27,28), Enum.Material.Basalt, camp)
fireCore.Shape = Enum.PartType.Cylinder

local function buildShed(name, origin, width, depth, wallHeight)
    local shed = model(name)
    local wall = Color3.fromRGB(66,72,68)
    local wood = Color3.fromRGB(54,43,34)
    part("Floor", Vector3.new(width,1,depth), CFrame.new(origin.X,origin.Y,origin.Z), wood, Enum.Material.WoodPlanks, shed)
    part("Back wall", Vector3.new(width,wallHeight,1), CFrame.new(origin.X,origin.Y+wallHeight/2,origin.Z-depth/2), wall, Enum.Material.Wood, shed)
    part("Left wall", Vector3.new(1,wallHeight,depth), CFrame.new(origin.X-width/2,origin.Y+wallHeight/2,origin.Z), wall, Enum.Material.Wood, shed)
    part("Right wall", Vector3.new(1,wallHeight,depth), CFrame.new(origin.X+width/2,origin.Y+wallHeight/2,origin.Z), wall, Enum.Material.Wood, shed)
    part("Front left", Vector3.new(width*0.32,wallHeight,1), CFrame.new(origin.X-width*0.34,origin.Y+wallHeight/2,origin.Z+depth/2), wall, Enum.Material.Wood, shed)
    part("Front right", Vector3.new(width*0.32,wallHeight,1), CFrame.new(origin.X+width*0.34,origin.Y+wallHeight/2,origin.Z+depth/2), wall, Enum.Material.Wood, shed)
    part("Roof", Vector3.new(width+4,1.2,depth+4), CFrame.new(origin.X,origin.Y+wallHeight,origin.Z), Color3.fromRGB(32,39,39), Enum.Material.Slate, shed)
    part("Door frame", Vector3.new(1,wallHeight*0.78,0.4), CFrame.new(origin.X,origin.Y+wallHeight*0.39,origin.Z+depth/2+0.7), wood, Enum.Material.Wood, shed)
    return shed
end

buildShed("RangerStation", Vector3.new(92,1,-70), 34, 28, 13)
buildShed("SupplyHut", Vector3.new(-42,1,38), 18, 16, 9)

-- Interior props and eerie practical lights.
local station = map:FindFirstChild("RangerStation")
part("Desk", Vector3.new(10,2,3), CFrame.new(92,3,-76), Color3.fromRGB(65,48,34), Enum.Material.Wood, station)
part("Old monitor", Vector3.new(3,2,0.6), CFrame.new(92,5,-77), Color3.fromRGB(20,25,27), Enum.Material.Metal, station)
local lamp = part("Sickly lamp", Vector3.new(1,0.4,1), CFrame.new(92,14,-70), Color3.fromRGB(176,193,151), Enum.Material.Neon, station)
local pointLight = Instance.new("PointLight")
pointLight.Color = Color3.fromRGB(166,190,139)
pointLight.Range = 24
pointLight.Brightness = 1.1
pointLight.Parent = lamp

-- Cave entrance in the east side, with rock framing and a dark tunnel.
local cave = model("CaveEntrance")
for i = 1, 9 do
    local angle = math.pi * (i/10)
    local x = 205 + math.cos(angle)*18
    local y = 7 + math.sin(angle)*13
    local boulder = part("Cave arch rock", Vector3.new(9,12,12), CFrame.new(x,y,42),
        Color3.fromRGB(39,47,47), Enum.Material.Rock, cave)
    boulder.Shape = Enum.PartType.Ball
end
part("Cave darkness", Vector3.new(30,20,4), CFrame.new(205,7,40), Color3.fromRGB(4,7,8), Enum.Material.Slate, cave)
part("Cave floor", Vector3.new(28,1,85), CFrame.new(205,1,83), Color3.fromRGB(38,42,41), Enum.Material.Rock, cave)

-- Objective locations and creature spawn are generated for the gameplay scripts.
local objectives = Workspace:FindFirstChild("ObjectivePoints") or Instance.new("Folder")
objectives.Name = "ObjectivePoints"
objectives:ClearAllChildren()
objectives.Parent = Workspace

local function objective(name, pos)
    local p = part(name, Vector3.new(2,2,2), CFrame.new(pos), Color3.fromRGB(100,135,123), Enum.Material.Neon, objectives, true, 1)
    p.CanCollide = false
    return p
end
objective("Clue_RangerDesk", Vector3.new(92,3,-78))
objective("Clue_SupplyHut", Vector3.new(-42,3,38))
objective("Clue_Cave", Vector3.new(205,3,72))
objective("Clue_Camp", Vector3.new(-20,3,8))
objective("Clue_NorthTrail", Vector3.new(12,3,-150))
objective("Clue_WatchPoint", Vector3.new(-130,3,180))

local spawn = Workspace:FindFirstChild("CreatureSpawn") or Instance.new("Part")
spawn.Name = "CreatureSpawn"
spawn.Size = Vector3.new(3,1,3)
spawn.Position = Vector3.new(-165,2,-175)
spawn.Anchored = true
spawn.Transparency = 1
spawn.CanCollide = false
spawn.Parent = Workspace

-- Player start point in the camp clearing.
local start = Workspace:FindFirstChildOfClass("SpawnLocation") or Instance.new("SpawnLocation")
start.Name = "ForestStart"
start.Size = Vector3.new(8,1,8)
start.Position = Vector3.new(0,2,18)
start.Anchored = true
start.Neutral = true
start.Duration = 0
start.Parent = Workspace

print("[FOREST-13] Forest map generated: camp, ranger station, supply hut, cave, trails, forest and objectives.")


-- Final extraction gate: opens only after the research clues are collected.
local extraction = Workspace:FindFirstChild("ExtractionPoint") or Instance.new("Part")
extraction.Name = "ExtractionPoint"
extraction.Size = Vector3.new(12, 5, 2)
extraction.Position = Vector3.new(0, 3, -180)
extraction.Anchored = true
extraction.Transparency = 1
extraction.CanCollide = false
extraction.Parent = Workspace
