-- In-game pause, settings, and elimination overlay.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local roundUpdate = ReplicatedStorage:WaitForChild("ForestRemotes"):WaitForChild("RoundUpdate")
local gui = Instance.new("ScreenGui")
gui.Name = "Forest13PauseAndStatus"
gui.ResetOnSpawn = false
gui.DisplayOrder = 80
gui.Parent = player:WaitForChild("PlayerGui")

local function create(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local overlay = create("Frame", {Size=UDim2.fromScale(1,1), BackgroundColor3=Color3.fromRGB(3,7,7), BackgroundTransparency=0.18, Visible=false, BorderSizePixel=0}, gui)
local panel = create("Frame", {AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5), Size=UDim2.new(0,340,0,260), BackgroundColor3=Color3.fromRGB(9,16,14), BorderSizePixel=0}, overlay)
create("UICorner", {CornerRadius=UDim.new(0,8)}, panel)
create("UIStroke", {Color=Color3.fromRGB(85,119,93), Transparency=0.45}, panel)
local heading = create("TextLabel", {BackgroundTransparency=1, Position=UDim2.fromOffset(20,15), Size=UDim2.new(1,-40,0,45), Font=Enum.Font.GothamBlack, Text="PAUSED", TextColor3=Color3.fromRGB(225,235,226), TextSize=28, TextXAlignment=Enum.TextXAlignment.Left}, panel)
local resume = create("TextButton", {Position=UDim2.fromOffset(20,78), Size=UDim2.new(1,-40,0,44), BackgroundColor3=Color3.fromRGB(30,52,39), BorderSizePixel=0, Font=Enum.Font.GothamBold, Text="RESUME", TextColor3=Color3.new(1,1,1), TextSize=15}, panel)
local volume = create("TextButton", {Position=UDim2.fromOffset(20,134), Size=UDim2.new(1,-40,0,44), BackgroundColor3=Color3.fromRGB(22,34,29), BorderSizePixel=0, Font=Enum.Font.GothamBold, Text="MASTER VOLUME: 100%", TextColor3=Color3.new(1,1,1), TextSize=14}, panel)
local hint = create("TextLabel", {BackgroundTransparency=1, Position=UDim2.new(0,20,1,-58), Size=UDim2.new(1,-40,0,35), Font=Enum.Font.Gotham, Text="ESC  •  Return to the forest", TextColor3=Color3.fromRGB(139,164,145), TextSize=12}, panel)
for _, b in ipairs({resume,volume}) do create("UICorner", {CornerRadius=UDim.new(0,5)}, b) end

local notice = create("TextLabel", {AnchorPoint=Vector2.new(0.5,0), Position=UDim2.new(0.5,0,0,68), Size=UDim2.new(0.8,0,0,42), BackgroundColor3=Color3.fromRGB(5,10,9), BackgroundTransparency=0.25, BorderSizePixel=0, Font=Enum.Font.GothamBold, Text="", TextColor3=Color3.fromRGB(225,235,226), TextSize=16, Visible=false}, gui)
create("UICorner", {CornerRadius=UDim.new(0,6)}, notice)

local volumeLevel = 1
local paused = false
local eliminated = false
local function setPaused(value)
    if eliminated then return end
    paused = value
    overlay.Visible = value
    if value then
        panel.Size = UDim2.new(0,320,0,245)
        TweenService:Create(panel, TweenInfo.new(0.16, Enum.EasingStyle.Quad), {Size=UDim2.new(0,340,0,260)}):Play()
    end
end

resume.MouseButton1Click:Connect(function() setPaused(false) end)
volume.MouseButton1Click:Connect(function()
    volumeLevel = volumeLevel == 1 and 0.5 or (volumeLevel == 0.5 and 0 or 1)
    SoundService.Volume = volumeLevel
    volume.Text = "MASTER VOLUME: " .. math.floor(volumeLevel*100) .. "%"
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed or player:GetAttribute("InMenu") or eliminated then return end
    if input.KeyCode == Enum.KeyCode.Escape then setPaused(not paused) end
end)

roundUpdate.OnClientEvent:Connect(function(message)
    if typeof(message) ~= "string" then return end
    notice.Text = message
    notice.Visible = true
    if string.find(message, "EXPEDITION COMPLETE", 1, true) then
        eliminated = true
        paused = false
        overlay.Visible = true
        heading.Text = "YOU ESCAPED"
        hint.Text = "The expedition was successful."
        resume.Text = "WAIT FOR THE NEXT ROUND"
        resume.Active = false
        volume.Visible = false
    elseif string.find(message, "EXPEDITION FAILED", 1, true) or string.find(message, "FOREST WINS", 1, true) or string.find(message, "EVERYONE IS DOWN", 1, true) then
        eliminated = true
        paused = false
        overlay.Visible = true
        heading.Text = "EXPEDITION FAILED"
        hint.Text = "The forest remains unexplored."
        resume.Text = "WAIT FOR THE NEXT ROUND"
        resume.Active = false
        volume.Visible = false
    end
    task.delay(4, function()
        if notice.Parent and notice.Text == message then notice.Visible = false end
    end)
end)

local function bindCharacter(character)
    local humanoid = character:WaitForChild("Humanoid",10)
    if not humanoid then return end
    eliminated = false
    humanoid.Died:Connect(function()
        eliminated = true
        paused = false
        overlay.Visible = true
        heading.Text = "YOU WERE LOST"
        hint.Text = "Wait for the next expedition."
        resume.Text = "WAITING FOR THE NEXT ROUND"
        resume.Active = false
        resume.AutoButtonColor = false
        volume.Visible = false
    end)
end

player.CharacterAdded:Connect(function(character)
    setPaused(false)
    eliminated = false
    heading.Text = "PAUSED"
    hint.Text = "ESC  •  Return to the forest"
    resume.Text = "RESUME"
    resume.Active = true
    resume.AutoButtonColor = true
    volume.Visible = true
    bindCharacter(character)
end)
if player.Character then bindCharacter(player.Character) end
