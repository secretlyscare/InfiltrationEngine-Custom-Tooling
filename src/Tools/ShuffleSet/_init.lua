local module = {}
local Util = require(script.Util)
type Token = string
type Hook = (...any) -> nil
type HookType = "APIExtensionLoaded"|"APIExtensionUnloaded"|"PreSerialize"|"PreSerializeMissionSetup"|"SerializerUnloaded"
type APIExtension = { [string] : (...any) -> ...any }
type APIReference = {
	-- Generic
	GetAPIVersion 			: () -> number,
	GetCodeVersion 			: () -> number,
	GetAttributesMap 		: () -> { [string] : { [number] : any } },
	GetAttributeTypes 		: () -> { [string] : number },
	GetRegistrantFactory	: (author: string, plugin: string) -> ((hookName: string) -> string), 

	-- HookTypes
	GetHookTypes 			: () -> { [number] : string },
	IsHookTypeValid 		: (hookType: string, warnCaller: string?) -> boolean,

	-- Hooks
	AddHook 				: (hookType: HookType, registrant: string, hook: Hook, hookState: {any}?) -> Token,
	RemoveHook 				: (token: Token) -> nil,

	-- APIExtensions
	AddAPIExtension 		: (name: string, author: string, contents: APIExtension) -> Token,
	GetAPIExtension			: (name: string, author: string) -> APIExtension,
	RemoveAPIExtension		: (token: Token) -> nil
}
module.Setup = {
	"ShuffleSet",
	"Creates a preview of possible shuffle target seeds",
	"rbxassetid://76525404680211",
	"Shuffle Set",
}
local TakenCollections = {}
local TakenShuffles = {}
local BreakShuffles = {}

local function GetShuffle(v, i)
	local victimshuffle = v.ShuffleTargets[i]
	if table.find(BreakShuffles, victimshuffle) then return end
	if table.find(TakenCollections, victimshuffle) then victimshuffle = GetShuffle(v, math.random(1, #v.ShuffleTargets)) end
	table.insert(TakenCollections, victimshuffle)
	return victimshuffle
end
local function GetCollection(v, i)
	local victimshuffle = v.PartCollections[i]
	--if table.find(BreakShuffles, victimshuffle) then return end
	if table.find(TakenShuffles, victimshuffle) then victimshuffle = GetCollection(v, math.random(1, #v.PartCollections)) end
	table.insert(TakenShuffles, victimshuffle)
	return victimshuffle
end
local function CreateRender(Root)
	local x = Instance.new("Model")
	x.Name = "_ShuffleTargetRender"
	x.Parent = Root
	return x
end
module.Reference = nil:: APIReference
module.PositionTrackConnections = {}
local function GenerateRandom(v, i)
	Random.new():Shuffle(v.PartCollections)
	Random.new():Shuffle(v.ShuffleTargets)
	return GetCollection(v, i), GetShuffle(v, i)
end
local function CreateSingleTarget(victimshuffle: BasePart, victimcollection, DebugMission, Root, v, i)
	table.insert(TakenCollections, victimshuffle)
	local DebugModel = Instance.new("Model")
	local parts = Util.GetPartsInBounds(DebugMission, victimcollection)
	for _, part in parts do
		local clone = part:Clone()
		if part.Name == "ShuffleTarget" then
			table.insert(BreakShuffles, part)
			clone.Parent = Root:FindFirstChild("_ShuffleTargetRender") or CreateRender(Root)
		else
			clone.Parent = DebugModel
		end

		if part:FindFirstAncestor("Props") and game.ReplicatedStorage:FindFirstChild("Assets") and game.ReplicatedStorage.Assets.Props:FindFirstChild(part.Name) then
			if not workspace:FindFirstChild("PropPreviewModels") then continue end -- Filter if prop preview is enabled
			local Assets = game.ReplicatedStorage:FindFirstChild("Assets")
			local Props = Assets.Props
			local Prop = Props:FindFirstChild(part.Name):Clone():: Model
			if not Prop or #Prop:GetDescendants() <= 1 then continue end
			Prop.Parent = DebugModel
			clone.Transparency = 1
			Prop.PrimaryPart = Prop:FindFirstChild("Base")
			Prop:PivotTo(clone:GetPivot())
		end
	end
	DebugModel.Parent = Root
	local CloneOrigin = victimcollection:Clone()
	CloneOrigin.Parent = DebugModel
	CloneOrigin.Transparency = 1
	DebugModel.PrimaryPart = CloneOrigin
	DebugModel:PivotTo(victimshuffle:GetPivot())
	table.insert(module.PositionTrackConnections, victimshuffle:GetPropertyChangedSignal("Position"):Connect(function()
		DebugModel:PivotTo(victimshuffle:GetPivot())
	end))
	table.insert(module.PositionTrackConnections, victimshuffle:GetPropertyChangedSignal("Parent"):Connect(function()
		if not victimshuffle or not victimshuffle.Parent then
			DebugModel:Destroy()
		end
	end))
	return DebugModel
end

local function CreateTarget(v, DebugMission, Root)
	for i=1, #v.ShuffleTargets do
		local victimcollection, victimshuffle = GenerateRandom(v, i)
		if victimshuffle == nil or victimcollection == nil then continue end
		CreateSingleTarget(victimshuffle, victimcollection, DebugMission, Root, v, i)
	end
end
local function SortDict(self, func: any)
	local tab = {}

	for i, v in self do
		table.insert(tab, v)
	end

	table.sort(tab, func)
	local newtab = {}
	for i = 1,#tab do
		newtab[tostring(i)] = tab[i]
	end
	return newtab
end
local function Create(DebugMission, Root)
	local Tags = Util.GetShuffleTags(DebugMission)
	Tags = SortDict(Tags, function() return function(a, b)
		return tonumber(a) < tonumber(b)
		end end)
	local LowestPriority = 0
	for priority, c in Tags do
	for tag, v in c do
		
		--[[for a, b in v do
			b.PartCollections = {Util.GetPartCollections(DebugMission, tag)}
		end]]
		CreateTarget(v, DebugMission, Root)
		
	end
	end
	print("Shuffle Set - loaded shuffle targets into workspace")
end
local function Cleanup(root)
	TakenCollections = {}
	TakenShuffles = {}
	root:ClearAllChildren()
	for i, v: RBXScriptConnection in module.PositionTrackConnections do
		v:Disconnect()
	end
end
local function RefreshAll(root, debugMission)
	Cleanup(root)
	Create(debugMission, root)
end
local Active = false
module.HoldingControl = false
function module.Init()
	if workspace:FindFirstChild("ShuffleTargetRendering") then
		workspace.ShuffleTargetRendering:Destroy()
	end
	game.UserInputService.InputBegan:Connect(function(input)
		module.HoldingControl = input:IsModifierKeyDown(Enum.ModifierKey.Ctrl)
	end)
	game.UserInputService.InputEnded:Connect(function(input)
		module.HoldingControl = input:IsModifierKeyDown(Enum.ModifierKey.Ctrl)
	end)
	workspace.DescendantAdded:Connect(function(desc)
		if desc.Name == "ShuffleTarget" and desc:FindFirstAncestor("Props") and Active then
			RefreshAll(workspace.ShuffleTargetRendering, workspace.DebugMission)
		end
	end)
	for i, v in Util.GetAllShuffleTargets(workspace.DebugMission) do
		v:GetAttributeChangedSignal("ShuffleTag"):Connect(function()
			if not Active then return end
			RefreshAll(workspace.ShuffleTargetRendering, workspace.DebugMission)
		end)
	end
		
end

function module.Activate()
	if not workspace:FindFirstChild("DebugMission") then return end
	
	if not workspace:FindFirstChild("ShuffleTargetRendering") then
		local RenderFolder = Instance.new("Folder")
		RenderFolder.Parent = workspace
		RenderFolder.Name = "ShuffleTargetRendering"
		Instance.new("WorldModel", RenderFolder)
		Instance.new("Model", RenderFolder:FindFirstChildOfClass("WorldModel")).Name = "_ShuffleTargetRender"
	end
	local root = workspace.ShuffleTargetRendering:FindFirstChildOfClass("WorldModel")
	--[[workspace.DescendantAdded:Connect(function(ins)
		if ins.Name == "ShuffleTarget" and Active and ins:GetAttribute("ShuffleTag") ~= nil then
			local tag = Util.GetShuffleTags(workspace.DebugMission)[ins:GetAttribute("ShuffleTag")]
			CreateTarget(tag)
		end
	end)]]
	
	
	if not module.HoldingControl then
		Active = not Active
	else
		print("Shuffle Set - Refreshing...")
	end
	if Active or module.HoldingControl then
		Create(workspace:FindFirstChild("DebugMission"), root)
		Util.SetAllTargetTransparency(workspace:FindFirstChild("DebugMission"), 1)
	else
		print("Shuffle Set - Cleaning up...")
		Cleanup(root)
		Util.SetAllTargetTransparency(workspace:FindFirstChild("DebugMission"), .5)
	end
end
return module
