--!strict
-- Client-Einstiegspunkt.
-- Die Endung .client.lua macht daraus in Studio ein LocalScript
-- (landet über StarterPlayerScripts bei jedem Spieler).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

print(`[Client] {GameConfig.GameName} geladen.`)
