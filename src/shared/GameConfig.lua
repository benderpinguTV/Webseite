--!strict
-- GameConfig: zentrale Spieleinstellungen.
-- Liegt in ReplicatedStorage.Shared, damit Server UND Client darauf zugreifen können.

local GameConfig = {
	-- Allgemein
	GameName = "Mein Spiel",
	Version = "0.1.0",

	-- Spieler-Startwerte (werden vom DataManager als Default-Profil benutzt)
	DefaultPlayerData = {
		Coins = 0,
		Level = 1,
		XP = 0,
	},

	-- DataStore
	DataStoreName = "PlayerData_v1",
	AutoSaveIntervalSeconds = 120,
	SaveRetries = 3,
	SaveRetryDelaySeconds = 2,
}

return GameConfig
