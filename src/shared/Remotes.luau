--!strict
-- RemoteEvent setup shared between server and client

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FOLDER_NAME = "PixelForgeRemotes"

local Remotes = {}

local function getOrCreateFolder(): Folder
	if RunService:IsServer() then
		local existing = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
		if existing and existing:IsA("Folder") then
			return existing
		end
		local folder = Instance.new("Folder")
		folder.Name = FOLDER_NAME
		folder.Parent = ReplicatedStorage
		return folder
	end
	return ReplicatedStorage:WaitForChild(FOLDER_NAME) :: Folder
end

local function getOrCreateRemote(folder: Folder, name: string): RemoteEvent
	if RunService:IsServer() then
		local existing = folder:FindFirstChild(name)
		if existing and existing:IsA("RemoteEvent") then
			return existing
		end
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
		return remote
	end
	return folder:WaitForChild(name) :: RemoteEvent
end

function Remotes.get(): { ActionRemote: RemoteEvent, StateRemote: RemoteEvent }
	local folder = getOrCreateFolder()
	return {
		ActionRemote = getOrCreateRemote(folder, "ActionRemote"),
		StateRemote = getOrCreateRemote(folder, "StateRemote"),
	}
end

return Remotes
