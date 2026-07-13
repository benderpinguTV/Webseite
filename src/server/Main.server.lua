--!strict
-- Main: Server-Einstiegspunkt.
-- Die Endung .server.lua macht daraus in Studio ein normales Script (kein ModuleScript).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
local DataManager = require(script.Parent:WaitForChild("DataManager"))

print(`[Main] {GameConfig.GameName} v{GameConfig.Version} startet...`)

DataManager.Init()

print("[Main] Server bereit.")
