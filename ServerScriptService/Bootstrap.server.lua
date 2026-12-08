local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:FindFirstChild("ForestRemotes")
if not remotes then
    remotes = Instance.new("Folder")
    remotes.Name = "ForestRemotes"
    remotes.Parent = ReplicatedStorage
end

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

print("[FOREST-13] Remotes ready.")
