--!strict
-- DataManager: lädt und speichert Spielerdaten über DataStoreService.
-- ModuleScript in ServerScriptService.Server — wird von Main.server.lua initialisiert.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local DataManager = {}

local dataStore = DataStoreService:GetDataStore(GameConfig.DataStoreName)

-- Session-Cache: UserId -> Spielerdaten
local sessionData: { [number]: { [string]: any } } = {}

local function deepCopy(source: { [string]: any }): { [string]: any }
	local copy = {}
	for key, value in source do
		if typeof(value) == "table" then
			copy[key] = deepCopy(value)
		else
			copy[key] = value
		end
	end
	return copy
end

-- Fehlende Felder aus den Defaults ergänzen (wichtig nach Updates von DefaultPlayerData)
local function reconcile(data: { [string]: any }, defaults: { [string]: any })
	for key, value in defaults do
		if data[key] == nil then
			if typeof(value) == "table" then
				data[key] = deepCopy(value)
			else
				data[key] = value
			end
		end
	end
end

local function retryCall<T...>(callback: () -> T...): (boolean, ...any)
	local lastError
	for _ = 1, GameConfig.SaveRetries do
		local results = table.pack(pcall(callback))
		if results[1] then
			return table.unpack(results)
		end
		lastError = results[2]
		task.wait(GameConfig.SaveRetryDelaySeconds)
	end
	return false, lastError
end

function DataManager.Load(player: Player)
	local key = tostring(player.UserId)
	local success, result = retryCall(function()
		return dataStore:GetAsync(key)
	end)

	local data
	if success and typeof(result) == "table" then
		data = result
	else
		if not success then
			warn(`[DataManager] Laden für {player.Name} fehlgeschlagen: {result}`)
		end
		data = deepCopy(GameConfig.DefaultPlayerData)
	end

	reconcile(data, GameConfig.DefaultPlayerData)
	sessionData[player.UserId] = data
	return data
end

function DataManager.Get(player: Player): { [string]: any }?
	return sessionData[player.UserId]
end

function DataManager.Save(player: Player)
	local data = sessionData[player.UserId]
	if data == nil then
		return
	end

	local key = tostring(player.UserId)
	local success, err = retryCall(function()
		dataStore:SetAsync(key, data, { player.UserId })
	end)

	if not success then
		warn(`[DataManager] Speichern für {player.Name} fehlgeschlagen: {err}`)
	end
end

function DataManager.SaveAndRelease(player: Player)
	DataManager.Save(player)
	sessionData[player.UserId] = nil
end

function DataManager.Init()
	Players.PlayerAdded:Connect(function(player)
		DataManager.Load(player)
	end)

	Players.PlayerRemoving:Connect(function(player)
		DataManager.SaveAndRelease(player)
	end)

	-- Spieler, die schon vor Init beigetreten sind (z. B. bei Studio-Play)
	for _, player in Players:GetPlayers() do
		if sessionData[player.UserId] == nil then
			task.spawn(DataManager.Load, player)
		end
	end

	-- Autosave
	task.spawn(function()
		while true do
			task.wait(GameConfig.AutoSaveIntervalSeconds)
			for _, player in Players:GetPlayers() do
				DataManager.Save(player)
			end
		end
	end)

	-- Beim Server-Shutdown alle Daten sichern
	game:BindToClose(function()
		if RunService:IsStudio() then
			-- In Studio kurz warten, damit SetAsync noch durchläuft
			task.wait(2)
		end
		for _, player in Players:GetPlayers() do
			DataManager.SaveAndRelease(player)
		end
	end)
end

return DataManager
