local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local remotes = ReplicatedStorage:FindFirstChild("ForestRemotes") or Instance.new("Folder")
remotes.Name = "ForestRemotes"
remotes.Parent = ReplicatedStorage

local function ensureRemote(name, className)
    local remote = remotes:FindFirstChild(name)
    if not remote then
        remote = Instance.new(className)
        remote.Name = name
        remote.Parent = remotes
    end
    return remote
end

ensureRemote("SprintRequest", "RemoteEvent")
ensureRemote("FlashlightRequest", "RemoteEvent")
ensureRemote("ObjectiveUpdate", "RemoteEvent")
ensureRemote("RoundUpdate", "RemoteEvent")
ensureRemote("HudUpdate", "RemoteEvent")
ensureRemote("MenuAction", "RemoteEvent")

local signals = ServerStorage:FindFirstChild("ForestSignals") or Instance.new("Folder")
signals.Name = "ForestSignals"
signals.Parent = ServerStorage
for _, name in ipairs({"RoundStarted", "RoundEnded", "ObjectivesComplete", "ExtractionComplete"}) do
    if not signals:FindFirstChild(name) then
        local event = Instance.new("BindableEvent")
        event.Name = name
        event.Parent = signals
    end
end

print("[FOREST-13] Remotes and round signals ready.")
