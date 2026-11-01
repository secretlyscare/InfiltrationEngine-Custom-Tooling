local module = {}

module.YieldForMission = false

module.Setup = {
	"Initiation",
	"Creates a DebugMission, removes lighting",
	"rbxassetid://74211640878573",
	"Initiation",
}
module.Button = nil
module.Reference = nil
module.Structure = {
	{
		Name = "Barrier",
	},
	{
		Name = "BotStorage",
	},
	{
		Name = "BotTemplates",
	},
	{
		Name = "Bots",
	},
	{
		Name = "Cells",
	},
	{
		Name = "CombatFlowMap",
	},
	{
		Name = "ConditionalGeometry",
	},
	{
		Name = "CustomItems",
	},
	{
		Name = "CustomProps",
	},
	{
		Name = "Disabled",
	},
	{
		Name = "Geometry",
	},
	{
		Name = "Glass",
	},
	{
		Name = "LoudSpawns",
	},
	{
		Name = "Nodes",
	},
	{
		Name = "Props",
	},
	{
		Name = "StateComponents",
	},
	{
		Name = "StateComponentTemplates",
	},
	{
		Name = "StateComponentsPreprocess",
	},
	{
		Name = "CustomMissionSettings",
		Class = "BoolValue",
	},
	{
		Name = "AuthorName",
		Class = "StringValue",
		Parent = "CustomMissionSettings",
	},
	{
		Name = "EnforceCellLinks",
		Class = "BoolValue",
		Properties = {Value = true},
		Parent = "CustomMissionSettings",
	},
	{
		Name = "ExportVersion",
		Class = "StringValue",
		Parent = "CustomMissionSettings",
	},
	{
		Name = "MissionDesc",
		Class = "StringValue",
		Parent = "CustomMissionSettings",
	},
	{
		Name = "MissionName",
		Class = "StringValue",
		Parent = "CustomMissionSettings",
	},
	{
		Name = "StringMissionSetup",
		Class = "StringValue",
	},
	{
		Name = "TableMissionSetup",
		Class = "StringValue"
	},
	
}
function module.Activate()
	module.Button.Enabled = false
	if not workspace:FindFirstChild("DebugMission") then
		local DebugMission = Instance.new("Folder")
		DebugMission.Parent = workspace
		DebugMission.Name = "DebugMission"
		for _, v in module.Structure do
			local InstanceRef = Instance.new(v.Class or "Folder")
			InstanceRef.Parent = DebugMission:FindFirstChild(v.Parent or "DebugMission", true) or DebugMission
			InstanceRef.Name = v.Name
			for a, b in v.Properties or {} do
				InstanceRef[a] = b
			end
		end
		local setup = script.MissionSetup:Clone()
		setup.Parent = DebugMission
	end
	if not game.ReplicatedStorage:FindFirstChild("Assets") then
		local s, e = pcall(function()
			return game.HttpService:GetAsync("https://raw.githubusercontent.com/MoonstoneSkies/InfiltrationEngine-Custom-Missions/main/Templates/Props.rbxm")
		end)
		if s and e ~= nil then
			local tobuffer = buffer.fromstring(e)
			game.SerializationService:DeserializeInstancesAsync(tobuffer)[1]:Clone().Parent = game.ReplicatedStorage
		end
	end
	game.Lighting:ClearAllChildren()
end
function module.Init()
	module.Button.Enabled = not workspace:FindFirstChild("DebugMission")	
end

return module
