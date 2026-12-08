-- FOREST-13 Loading Screen + Main Menu
-- Client-only presentation. The server remains authoritative for rounds and objectives.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
player:SetAttribute("InMenu", true)
player.CameraMode = Enum.CameraMode.Classic

local gui = Instance.new("ScreenGui")
gui.Name = "Forest13FrontEnd"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = playerGui

local function make(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props) do object[key] = value end
    object.Parent = parent
    return object
end

local background = make("Frame", {
    Name = "Background", Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(5, 9, 9), BorderSizePixel = 0
}, gui)

local gradient = make("UIGradient", {
    Rotation = 25,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(7, 15, 15)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(13, 25, 22)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(3, 6, 8))
    })
}, background)

-- Atmospheric silhouettes and drifting mist give the menu depth without heavy assets.
for i = 1, 14 do
    local tree = make("Frame", {
        Name = "TreeSilhouette", AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new((i - 1) / 13, 0, 1, 0),
        Size = UDim2.new(0, math.random(22, 46), math.random(42, 78) / 100, 0),
        BackgroundColor3 = Color3.fromRGB(2, 7, 7), BackgroundTransparency = 0.12,
        BorderSizePixel = 0
    }, background)
    make("UICorner", {CornerRadius = UDim.new(0, 3)}, tree)
    make("Frame", {
        AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, 2),
        Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = Color3.fromRGB(2, 6, 6),
        BorderSizePixel = 0
    }, tree)
end

local shade = make("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.42, BorderSizePixel = 0
}, background)

local title = make("TextLabel", {
    Name = "Title", BackgroundTransparency = 1, Position = UDim2.new(0.08, 0, 0.16, 0),
    Size = UDim2.new(0.84, 0, 0, 86), Font = Enum.Font.GothamBlack,
    Text = "FOREST-13", TextColor3 = Color3.fromRGB(225, 235, 226),
    TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left
}, background)
make("UITextSizeConstraint", {MinTextSize = 34, MaxTextSize = 72}, title)

local subtitle = make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.new(0.085, 0, 0.285, 0),
    Size = UDim2.new(0.8, 0, 0, 28), Font = Enum.Font.GothamMedium,
    Text = "THE WOODS REMEMBER.", TextColor3 = Color3.fromRGB(137, 166, 147),
    TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
    TextTransparency = 0.05
}, background)

local panel = make("Frame", {
    Name = "MenuPanel", Position = UDim2.new(0.08, 0, 0.43, 0),
    Size = UDim2.new(0, 310, 0, 230), BackgroundColor3 = Color3.fromRGB(7, 13, 13),
    BackgroundTransparency = 0.12, BorderSizePixel = 0
}, background)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, panel)
make("UIStroke", {Color = Color3.fromRGB(74, 105, 85), Transparency = 0.55, Thickness = 1}, panel)
make("UIPadding", {PaddingTop = UDim.new(0, 16), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16)}, panel)
make("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, panel)

local function menuButton(label, order)
    local button = make("TextButton", {
        Name = label:gsub("%W", "") .. "Button", LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, 43), BackgroundColor3 = Color3.fromRGB(20, 34, 28),
        BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.GothamBold,
        Text = label, TextColor3 = Color3.fromRGB(225, 235, 226), TextSize = 15
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, button)
    local stroke = make("UIStroke", {Color = Color3.fromRGB(77, 111, 88), Transparency = 0.7}, button)
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.14), {BackgroundColor3 = Color3.fromRGB(35, 57, 43)}):Play()
        stroke.Transparency = 0.15
    end)
    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.14), {BackgroundColor3 = Color3.fromRGB(20, 34, 28)}):Play()
        stroke.Transparency = 0.7
    end)
    return button
end

local loading = make("Frame", {
    Name = "LoadingOverlay", Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(3, 7, 7), BorderSizePixel = 0, ZIndex = 20
}, gui)
local loadingTitle = make("TextLabel", {
    BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.43), Size = UDim2.new(0.8, 0, 0, 70),
    Font = Enum.Font.GothamBlack, Text = "FOREST-13", TextColor3 = Color3.fromRGB(220, 233, 222),
    TextScaled = true, ZIndex = 21
}, loading)
local loadingText = make("TextLabel", {
    BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.54), Size = UDim2.new(0.8, 0, 0, 25),
    Font = Enum.Font.Gotham, Text = "ENTERING THE WOODS...", TextColor3 = Color3.fromRGB(139, 166, 146),
    TextSize = 14, ZIndex = 21
}, loading)
local barBack = make("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.61),
    Size = UDim2.new(0.42, 0, 0, 6), BackgroundColor3 = Color3.fromRGB(29, 42, 35),
    BorderSizePixel = 0, ZIndex = 21
}, loading)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, barBack)
local bar = make("Frame", {
    Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(124, 164, 130),
    BorderSizePixel = 0, ZIndex = 22
}, barBack)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)
local percent = make("TextLabel", {
    BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0.61, 13), Size = UDim2.new(0, 100, 0, 20),
    Font = Enum.Font.Gotham, Text = "0%", TextColor3 = Color3.fromRGB(120, 145, 128),
    TextSize = 12, ZIndex = 21
}, loading)

local function setProgress(value, message)
    value = math.clamp(value, 0, 1)
    TweenService:Create(bar, TweenInfo.new(0.18), {Size = UDim2.new(value, 0, 1, 0)}):Play()
    percent.Text = tostring(math.floor(value * 100)) .. "%"
    if message then loadingText.Text = message end
end

local function startGame()
    player:SetAttribute("InMenu", false)
    player.CameraMode = Enum.CameraMode.LockFirstPerson
    pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true) end)
    local fade = TweenService:Create(loading, TweenInfo.new(0.45), {BackgroundTransparency = 1})
    loading.Visible = true
    loading.BackgroundTransparency = 0
    fade:Play()
    task.wait(0.48)
    gui:Destroy()
end

local play = menuButton("ENTER THE FOREST", 1)
local settings = menuButton("SETTINGS", 2)
local controls = menuButton("HOW TO SURVIVE", 3)
local settingsPage = make("Frame", {
    Name = "SettingsPage", Visible = false, Position = UDim2.new(0.08, 0, 0.43, 0),
    Size = UDim2.new(0, 310, 0, 190), BackgroundColor3 = Color3.fromRGB(7, 13, 13),
    BackgroundTransparency = 0.08, BorderSizePixel = 0
}, background)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, settingsPage)
make("UIStroke", {Color = Color3.fromRGB(74, 105, 85), Transparency = 0.55}, settingsPage)
local settingsLabel = make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -32, 0, 28),
    Font = Enum.Font.GothamBold, Text = "SETTINGS  •  MASTER VOLUME",
    TextColor3 = Color3.fromRGB(225, 235, 226), TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left
}, settingsPage)
local volume = make("TextButton", {
    Position = UDim2.fromOffset(16, 55), Size = UDim2.new(1, -32, 0, 42),
    BackgroundColor3 = Color3.fromRGB(20, 34, 28), BorderSizePixel = 0,
    Font = Enum.Font.GothamBold, TextColor3 = Color3.fromRGB(225, 235, 226),
    TextSize = 14, Text = "VOLUME: 100%"
}, settingsPage)
make("UICorner", {CornerRadius = UDim.new(0, 5)}, volume)
local backSettings = make("TextButton", {
    Position = UDim2.fromOffset(16, 112), Size = UDim2.new(1, -32, 0, 40),
    BackgroundColor3 = Color3.fromRGB(31, 44, 36), BorderSizePixel = 0,
    Font = Enum.Font.GothamBold, TextColor3 = Color3.fromRGB(225, 235, 226),
    TextSize = 14, Text = "BACK"
}, settingsPage)
make("UICorner", {CornerRadius = UDim.new(0, 5)}, backSettings)

local infoPage = make("Frame", {
    Name = "InfoPage", Visible = false, Position = UDim2.new(0.08, 0, 0.43, 0),
    Size = UDim2.new(0, 310, 0, 230), BackgroundColor3 = Color3.fromRGB(7, 13, 13),
    BackgroundTransparency = 0.08, BorderSizePixel = 0
}, background)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, infoPage)
make("UIStroke", {Color = Color3.fromRGB(74, 105, 85), Transparency = 0.55}, infoPage)
make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 14), Size = UDim2.new(1, -32, 0, 165),
    Font = Enum.Font.Gotham, Text = "HOW TO SURVIVE\n\nSHIFT  •  Sprint\nF  •  Toggle flashlight\nFind 3 research clues to escape.\nStay quiet. Don't get separated.",
    TextColor3 = Color3.fromRGB(205, 220, 208), TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top
}, infoPage)
local backInfo = make("TextButton", {
    Position = UDim2.new(0, 16, 1, -52), Size = UDim2.new(1, -32, 0, 38),
    BackgroundColor3 = Color3.fromRGB(31, 44, 36), BorderSizePixel = 0,
    Font = Enum.Font.GothamBold, TextColor3 = Color3.fromRGB(225, 235, 226),
    TextSize = 14, Text = "BACK"
}, infoPage)
make("UICorner", {CornerRadius = UDim.new(0, 5)}, backInfo)

local function showMain()
    panel.Visible = true
    settingsPage.Visible = false
    infoPage.Visible = false
end
settings.MouseButton1Click:Connect(function()
    panel.Visible = false
    settingsPage.Visible = true
end)
controls.MouseButton1Click:Connect(function()
    panel.Visible = false
    infoPage.Visible = true
end)
backSettings.MouseButton1Click:Connect(showMain)
backInfo.MouseButton1Click:Connect(showMain)
local volumeLevel = 1
volume.MouseButton1Click:Connect(function()
    volumeLevel = volumeLevel == 1 and 0.5 or (volumeLevel == 0.5 and 0 or 1)
    SoundService.Volume = volumeLevel
    volume.Text = "VOLUME: " .. tostring(math.floor(volumeLevel * 100)) .. "%"
end)
play.MouseButton1Click:Connect(function()
    play.Active = false
    settings.Active = false
    controls.Active = false
    startGame()
end)

-- Wait for the client and its character, then preload any currently available descendants.
task.spawn(function()
    setProgress(0.12, "CONNECTING TO THE SERVER...")
    if not game:IsLoaded() then game.Loaded:Wait() end
    setProgress(0.34, "LOADING THE FOREST...")
    local character = player.Character or player.CharacterAdded:Wait()
    character:WaitForChild("Humanoid", 15)
    setProgress(0.58, "PREPARING YOUR EQUIPMENT...")
    local assets = {}
    for _, item in ipairs(ReplicatedStorage:GetDescendants()) do
        if item:IsA("Decal") or item:IsA("Texture") or item:IsA("Sound") or item:IsA("Animation") then
            table.insert(assets, item)
        end
    end
    if #assets > 0 then
        pcall(function() ContentProvider:PreloadAsync(assets) end)
    end
    setProgress(0.9, "ALMOST THERE...")
    task.wait(0.35)
    setProgress(1, "THE WOODS ARE WAITING.")
    task.wait(0.35)
    loading.Visible = false
end)

-- Keep the title subtly breathing while the menu is open.
task.spawn(function()
    while gui.Parent do
        TweenService:Create(title, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            TextTransparency = 0.18
        }):Play()
        task.wait(2.4)
        if not gui.Parent then break end
        TweenService:Create(title, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            TextTransparency = 0
        }):Play()
        task.wait(2.4)
    end
end)
