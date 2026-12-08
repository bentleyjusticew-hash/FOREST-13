# FOREST-13

A first-person multiplayer forest horror starter project for Roblox Studio.

- Designed for 1–12 players.
- Server-authoritative round and objective flow.
- First-person camera, sprint stamina, flashlight battery and HUD.
- A simple server-controlled forest creature that patrols and chases the nearest living player.
- No external packages required.

## Import with your ZIP-to-RBX tool

Download this repository as a ZIP. The folders are named after Roblox services so the importer can place scripts correctly:

- `ServerScriptService` → ServerScriptService
- `ReplicatedStorage` → ReplicatedStorage
- `StarterPlayer/StarterPlayerScripts` → StarterPlayer > StarterPlayerScripts

If your importer expects script files only, keep the folder structure and import the `.lua` files.

## Required Studio setup

1. Create a new Baseplate experience.
2. Import the folders above into the matching services.
3. In Workspace, create a folder named `ForestMap`.
4. Add a large forest map with trees, rocks, paths and buildings.
5. Add a Part named `CreatureSpawn` somewhere in the forest. Set Anchored = true, Transparency = 1, CanCollide = false.
6. Add at least three Parts named `ObjectivePoint` inside a folder named `ObjectivePoints` in Workspace. Set them Anchored = true, Transparency = 1, CanCollide = false.
7. Press Play with multiple clients to test.

The creature is created by the server script as a simple placeholder model. Replace its appearance with your own creature model later; keep the server-side chase logic.

## Controls

- WASD: move
- Shift: sprint
- F: toggle flashlight

## Important

This is a playable systems foundation, not a finished art/map package. Build the forest environment in Studio and add your own original sounds, animations and creature model. Keep gameplay-critical checks on the server.
