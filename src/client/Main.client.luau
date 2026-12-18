--!strict
-- Main Client entry point wiring Stage2D Illustrated Diorama, GameHUD, and Remotes

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared") :: Folder
local GameConfig = require(Shared:WaitForChild("GameConfig") :: ModuleScript)
local Remotes = require(Shared:WaitForChild("Remotes") :: ModuleScript)
local Types = require(Shared:WaitForChild("Types") :: ModuleScript)

local GameHUD = require(script.Parent.GameHUD)

local remoteRefs = Remotes.get()
local ActionRemote = remoteRefs.ActionRemote
local StateRemote = remoteRefs.StateRemote

local hud = GameHUD.mount(function(action: string, arg1: any?, arg2: any?)
	ActionRemote:FireServer(action, arg1, arg2)
end)

local lastPendingId: string? = nil

StateRemote.OnClientEvent:Connect(function(kind: string, payload: any, toast: string?)
	if kind == "FullState" then
		local state = payload :: Types.ClientStateSnapshot
		hud.stage.applyState(state)
		hud.applyFullState(state, toast)

		local pending = state.profile.pendingGear
		if pending and pending.id ~= lastPendingId then
			lastPendingId = pending.id
			local rInfo = GameConfig.RARITIES[pending.rarity]
			hud.stage.playForgeVfx(rInfo.color)
			if rInfo.order >= 5 then
				hud.stage.playRarityCinematic(rInfo.name, rInfo.color, pending.name)
			end
		elseif not pending then
			lastPendingId = nil
		end
	elseif kind == "CombatTick" then
		local combat = payload :: Types.CombatSnapshot
		hud.stage.playCombatTick(combat)
		hud.applyCombatTick(combat)
	elseif kind == "Toast" and typeof(payload) == "string" then
		hud.showToast(payload)
	elseif kind == "ChatMessage" and typeof(payload) == "table" then
		hud.pushChatMessage(tostring(payload.channel or "Monde"), tostring(payload.sender or "Champi"), tostring(payload.text or ""))
	end
end)

ActionRemote:FireServer("RequestSync")
print("[PixelForge] Client v0.9 LoM-Craft-Audio-VFX mounted.")
