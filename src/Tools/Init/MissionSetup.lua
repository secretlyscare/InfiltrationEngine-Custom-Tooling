-- This asset is licensed under Creative Commons BY-NC-SA 4.0

--[[
	This sample defines a custom disguise for players
]]

return {
	CustomStrings = {
	},
	DialogueTrigger = {},
	DialogueTriggerV2 = {},
	Dialogue = {},
	CustomDisguises = {},
	Globals = {},
	Internals = {},
	ClientState = {},

	--[[
	ForcedLoadout = {
		Guns = {},
		Items = {},
	},
	Character = {
		Perks = {},
		Speaker = {}
	}
	]] -- This is left commented out due to its impact on the mission when included.
	
	HackingMapIntel = {},

	HackingMapFullyRevealed = false,
	LightingSettings = "Daytime",
	SoundTravelDistance = 1,

	Colors = {
		Wood = Color3.fromRGB(99, 95, 98),
		WoodLight = Color3.fromRGB(149, 137, 136),
		Metal = Color3.fromRGB(105, 106, 113),
	},
	CameraConfig = {
		Main = {
			OperatorTag = "CamOperator",
			RoomTag = "SecurityCenter",
		}
	},
	Cells = {
	},
	CustomMissionChallenges = {},
	CustomMissionIntel = {},
	Preplanning = {},
	EnforceClass = {
		None = {}, -- Never sees through disguise
	},
	Objectives = {
		Mission = {},
		Stealth = {},
		Stealth2 = {},
		Combat = {},
		Intel = {},
		Intel2 = {},
		Intel3 = {},
		Intel4 = {},
		Timer = {
			ShowTimer = "",
			TrackVariable = "",
		},
	},
	ExtraLoot = {},
}
