local module = {}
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
local function DefaultAttributeTypeIfNil(AttributeType: number)
	local Match = {
		0,
		0,
		"",
		"", -- what
		"",
		0,
		"",
		false,
		"",
		"",
		Vector3.new(),
		0,
		false,
		CFrame.new(),
	}
	return Match[AttributeType]
end
module.Setup = {
	"AnythingInserter",
	"Inserts anything in the attributes map. Use wisely",
	"rbxassetid://112832131144905",
	"Anything Inserter",
}
module.Button = nil
module.Reference = nil:: APIReference
module.Mode = "Auto"
module.Enabled = false
module.UI = require(script.InitUI) --script.AnythingInserter
module.Path = ""
module.ModeConfig = {
	Prop = {"Part", "Props", {
		Anchored = true,
		CastShadow = false,
		TopSurface = Enum.SurfaceType.Smooth,
		Transparency = .5, -- if prop preview is off
	}},
	StateComponent = {"BoolValue", "StateComponents", {}},
}
function module.Activate()
	local CoreGUI = game.CoreGui
	if not workspace:FindFirstChild("DebugMission") then
		warn("No DebugMission found in the Workspace. Cannot load plugin")
		return
	end
	local DebugMission = workspace:FindFirstChild("DebugMission")
	module.Enabled = not module.Enabled
	if module.Enabled then
		module.UI.Parent = CoreGUI
	else
		module.UI.Parent = script
	end
	local map
	if module.Reference then
		map = module.Reference.GetAttributesMap()
	else
		map = require(script.AttributesMapBackup)
	end
	module.UpdateList(map, DebugMission)
end

function module.CleanList()
	for _, v in module.UI.Main:GetChildren() do
		if v:IsA("TextButton") then
			v:Destroy()
		end
	end
end

function module.PredictType(v: string)
	local t = require(script.KnownTypes)[v]
	if t ~= nil then
		return t and module.ModeConfig.Prop or module.ModeConfig.StateComponent
	else
		warn("Could not find type for instance, now being parented as prop")
		return module.ModeConfig.Prop
	end
end

function module.UpdateList(Map: APIReference, DebugMission: Folder)
	module.CleanList()
	local List = module.UI.Main
	local Template = Instance.new("TextButton") --script.Button
	Template.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	Template.BackgroundTransparency = .5
	Template.FontFace = Font.fromEnum(Enum.Font.SciFi)
	Template.TextColor3 = Color3.fromRGB(255, 255, 255)
	Template.Size = UDim2.new(0, 256, 0, 48)
	Template.TextSize = 20
	local TemplateAspectRatio = Instance.new("UIAspectRatioConstraint")
	TemplateAspectRatio.AspectRatio = 5.333
	TemplateAspectRatio.AspectType = Enum.AspectType.FitWithinMaxSize
	TemplateAspectRatio.DominantAxis = Enum.DominantAxis.Width
	TemplateAspectRatio.Parent = Template
	local TemplateStroke = Instance.new("UIStroke")
	TemplateStroke.Parent = Template
	TemplateStroke.Color = Color3.fromRGB(0, 0, 0)
	TemplateStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	TemplateStroke.LineJoinMode = Enum.LineJoinMode.Round
	local Selection = game.Selection
	for i, v in Map do
		local Button = Template:Clone()
		Button.Parent = List
		Button.Name = i
		Button.Text = i
		Button.Activated:Connect(function()
			
			local Config
			if module.Mode == "Auto" then
				Config = module.PredictType(i)
			else
				Config = module.ModeConfig[module.Mode]
			end
			local InstanceRef = Instance.new(Config[1]):: Instance
			
			if module.Path ~= "" then
				InstanceRef.Parent = DebugMission[module.Path]
			else
				InstanceRef.Parent = DebugMission[Config[2]]
			end
			
			InstanceRef.Name = i
			if InstanceRef:IsA("BasePart") and game.ReplicatedStorage:FindFirstChild("Assets") and game.ReplicatedStorage.Assets.Props:FindFirstChild(i) then
				InstanceRef.Size = game.ReplicatedStorage.Assets.Props[i].Base.Size
			end
			if module.Mode == "StateComponent" then
				InstanceRef:SetAttribute("Type", i)
			end
			for a, b in Config[3] do
				InstanceRef[a] = b
			end
			for a, b in v do
				if v[2] == nil then
					local default = DefaultAttributeTypeIfNil(b[1])
					InstanceRef:SetAttribute(a, default)
				else
					InstanceRef:SetAttribute(a, b[2])
				end
			end
			Selection:Set({InstanceRef})
		end)
	end 
end

function module.HideUnsearched(Query: string)
	local List = module.UI.Main
	for _, v in List:QueryDescendants("TextButton") do
		v.Visible = true
	end
	for _, v in List:QueryDescendants("TextButton") do
		if not v.Name:lower():find(Query:lower()) then
			v.Visible = false
		end
	end
end

local function SelectButton(highlight: {TextButton}, unhighlight: {TextButton})
	for _, v in highlight do
		v.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		v.TextColor3 = Color3.fromRGB(0, 0, 0)
	end
	for _, v in unhighlight do
		v.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
	end
end

function module.Init()
	local UI = module.UI
	local Menu = UI.Menu
	local List = UI.Main
	Menu.Prop.Activated:Connect(function()
		module.Mode = "Prop"
		SelectButton({Menu.Prop}, {Menu.StateComponent, Menu.Auto})
	end)
	Menu.StateComponent.Activated:Connect(function()
		module.Mode = "StateComponent"
		SelectButton({Menu.StateComponent}, {Menu.Prop, Menu.Auto})
	end)
	Menu.Auto.Activated:Connect(function()
		module.Mode = "Auto"
		SelectButton({Menu.Auto}, {Menu.StateComponent, Menu.Prop})
	end)
	Menu.Close.Activated:Connect(function()
		module.Activate()
	end)
	Menu.Search.Changed:Connect(function()
		module.HideUnsearched(Menu.Search.Text)
	end)
	Menu.Path.Changed:Connect(function()
		module.Path = Menu.Path.Text
	end)
	local NumKeys = {
		Enum.KeyCode.One,
		Enum.KeyCode.Two,
		Enum.KeyCode.Three,
		Enum.KeyCode.Four,
		Enum.KeyCode.Five
	}
	game.UserInputService.InputBegan:Connect(function(input, gpe)
		if gpe then return end
		if table.find(NumKeys, input.KeyCode) then
			module.Enabled = true
			module.Activate() -- automatically hide the plugin
		end
	end)
end

return module
