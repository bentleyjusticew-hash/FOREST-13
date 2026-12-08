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

## Map generation

The `ServerScriptService/WorldBuilder.server.lua` script builds the first full map automatically when the server starts:
- Dense pine forest with a navigable trail network
- Ranger camp clearing, ranger station and supply hut
- Cave entrance and dark tunnel
- Rocks, logs, fog, night lighting and atmospheric color grading
- Spawn point, creature spawn and six randomized clue locations

You do not need to hand-build the blockout map. Import the scripts into their matching Roblox services, then press Play. The world builder creates the map and gameplay markers in Workspace.

The creature is created by the server script as a simple placeholder model. Replace its appearance with your own creature model later; keep the server-side chase logic.

## Controls

- WASD: move
- Shift: sprint
- F: toggle flashlight

## Important

This is a playable systems foundation, not a finished art/map package. Build the forest environment in Studio and add your own original sounds, animations and creature model. Keep gameplay-critical checks on the server.


## Front-end UI
The client now creates its own loading screen and main menu from
`StarterPlayer/StarterPlayerScripts/LoadingMenu.client.lua`. It includes an
atmospheric loading transition, Enter the Forest, Settings (master volume),
and a How to Survive controls page. The first-person camera and gameplay HUD
activate after the player enters the game.


## Current gameplay loop
- One to twelve players can enter an expedition.
- Each round starts with an intermission and a seven-minute timer.
- Three randomized research clues become searchable each round.
- The Forest Stalker patrols and pursues living players during the round.\n- Three usable hiding lockers let players conceal themselves; the stalker ignores hidden players.
- Once all clues are collected, the extraction gate at the end of the main trail unlocks.
- Surviving teammates must regroup at the gate to escape together.
- The round ends in victory on extraction, or defeat if the team is eliminated or time expires.
- Players do not automatically respawn mid-expedition; they return for the next round.

## Additional client UI
`Hiding.server.lua` creates the lockers and manages occupancy, concealment, and exit.\n\n`PauseAndStatus.client.lua` adds the ESC pause menu, master-volume toggle,
round announcements, and victory/defeat status screens.

## Studio test checklist
This project is script-generated and still needs a Roblox Studio playtest. Test
with one player first, then use Studio's local server test with multiple clients
to verify regroup extraction, creature pathfinding, respawns, and mobile UI.
