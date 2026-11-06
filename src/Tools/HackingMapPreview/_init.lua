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
module.Setup = {
	"HackIcon",
	"Creates a preview of available network node hacks",
	"rbxassetid://75873859308359",
	"Digital Eye",
}
module.Button = nil
local StandardNetworkDeviceHacks = {
		{
			Priority = 6,
			HackDesc = "PING - Highlight Node",
			Icon = "rbxassetid://15198378702",
			NetworkResources = 10,
			Suspicion = 0,
			DeployTime = 8
		},
		{
			Priority = 8,
			HackDesc = "TRAVERSAL - Compromise Node",
			Icon = "rbxassetid://13732221147",
			NetworkResources = 30,
			Suspicion = 2,
			DeployTime = 10,
		},
		{
			Priority = 5,
			HackDesc = "INTERFERENCE - Temporarily Disable Node",
			Icon = "rbxassetid://14109134404",
			NetworkResources = 20,
			Suspicion = 0,
			DeployTime = 0,
		},
		{
			Priority = 4,
			HackDesc = "KILLSWITCH - Permanently Disable Node",
			Icon = "rbxassetid://103724573987295",
			NetworkResources = 20,
			Suspicion = 2,
			DeployTime = 10,
		},
		{
			Priority = 7,
			HackDesc = "DEVICE_SCAN - Mark Nearby People",
			Icon = "rbxassetid://89449044781266",
			NetworkResources = 50,
			Suspicion = 1,
			DeployTime = 16,
		},
}
local DefaultIcons = {
	AccessPoint = StandardNetworkDeviceHacks,
	NetworkSwitch = StandardNetworkDeviceHacks,
	CameraRoutingNodes = {
		{
			Priority = 6,
			HackDesc = "CAMERA_LOOP - Overwrite Incoming Camera Feeds",
			Icon = "rbxassetid://130837339837352",
			NetworkResources = 13,
			Suspicion = 1,
			DeployTime = 20
		}
	}
}
local NetworkNodes = {
	AccessPoint = "ACCESS_POINT",
	NetworkSwitch = "NETWORK_SWITCH",
	ServerRackWideTerminal = "SERVER",
	HackableComputer = "COMPUTER",
	Laptop = "COMPUTER",
	LaptopOld = "COMPUTER",
}
local NetworkImageIds = {
	AccessPoint = "rbxassetid://13681162491",
	NetworkSwitch = "rbxassetid://13670903675",
	ServerRackWideTerminal = "rbxassetid://14471831744",
	HackableComputer = "rbxassetid://14691991770",
	Laptop = "rbxassetid://14691991770",
	LaptopOld = "rbxassetid://14691991770",
}
local Selection = game:GetService("Selection")
local HoverText = "PLACEHOLDER - Compromised"
local HoverFormat = `<font color="#cfcfcf"><font size="18"><b>%dk1</b></font></font><br/>%dk2 - <font color="#a05bf9">%rs Resources,</font> %dt Detection Risk`
local PurpleFont = `<font color="#a05bf9">`
local IncludeLocalizedStrings = {
	["Hacking.AuthorizeOverride"] = "AUTHORIZE - Allow Lockdown Override",
	["Hacking.CameraGuardLure"] = "DISTRACTION - Lure the camera operator upstairs",
	["Hacking.CheckCardIssueLogs"] = "SEARCH - Check Card Issue Logs",
	["Hacking.CloneCredentials"] = "SEARCH - Clone Credentials Stored on Device",
	["Hacking.ComandeerTurret"] = "COMMANDEER - Take over turret for Rose",
	["Hacking.CompromiseHalcyonServers"] = "COMPROMISE - Access Halcyon's Servers",
	["Hacking.ConnectDownload"] = "CONNECT - Connect servers and start download",
	["Hacking.CreateCredentials"] = "FABRICATE - Create All-Access Credential",
	["Hacking.DecryptHardDrive"] = "DECRYPT - Unlock Hard Drive",
	["Hacking.FabricateClientData"] = "FABRICATE - Fake client data",
	["Hacking.FindSecurityDoorCode"] = "SEARCH - Find Security Door Code",
	["Hacking.IdentifySecondInCommand"] = "SEARCH - Identify Falcon's Second in Command",
	["Hacking.KeycardEscalation"] = "Escalation - Keycards Open Higher Level Doors",
	["Hacking.LakehouseIdentifyTech"] = "IDENTIFY - Find Network Tech's Name",
	["Hacking.LockdownCellBlock"] = "LOCKDOWN - Lockdown Cell Block",
	["Hacking.MeetingRoomA"] = "SCHEDULE_MEETING - Call Manager to Conference Room A",
	["Hacking.MeetingRoomB"] = "SCHEDULE_MEETING - Call Manager to Conference Room B",
	["Hacking.MeetingRoomC"] = "SCHEDULE_MEETING - Call Manager to Conference Room C",
	["Hacking.OpenCellA"] = "OPEN A - Open Cell A",
	["Hacking.OpenCellB"] = "OPEN B - Open Cell B",
	["Hacking.OpenCellC"] = "OPEN C - Open Cell C",
	["Hacking.OpenCellD"] = "OPEN D - Open Cell D",
	["Hacking.OpenSideDoor"] = "OPEN - Unlock side passage doorway",
	["Hacking.OverrideElevator"] = "OVERRIDE - Call Elevator to Floor",
	["Hacking.OverrideLockdown"] = "OVERRIDE - Lift Security Lockdown",
	["Hacking.ProvideAuthorizationKey"] = "AUTHORIZE - Provide administrative key",
	["Hacking.ReconnectDownload"] = "RECONNECT - Reconnect Download",
	["Hacking.RecoverCredentials"] = "RECOVER - Recover Deleted Credentials",
	["Hacking.ScheduleClientMeeting"] = "SCHEDULE - Add client meeting to calender",
	["Hacking.SearchAccessLogs"] = "SEARCH - Review Vault Access Logs",
	["Hacking.SearchClientData"] = "SEARCH - Find Client Data",
	["Hacking.SearchOperativePhotos"] = "SEARCH - Search Photos for Operative Ids",
	["Hacking.SearchOperativeRecordsFull"] = "FULL SEARCH - Check Heavily Protected Files for Site Operatives",
	["Hacking.SearchOperativeRecordsPartial"] = "SEARCH - Locate Photos of Site Operatives",
	["Hacking.SearchSafeCode"] = "SEARCH - Find Safe Code",
	["Hacking.SearchSecurityCode"] = "SEARCH - Find Security Code",
	["Hacking.SearchSystemScematics"] = "SEARCH - Find System Schematics",
	["Hacking.SearchVaultCode"] = "SEARCH - Find Vault Code",
	["Hacking.TakeoverDoorControls"] = "TAKEOVER - Take over blast door controls",
	["Hacking.TamperWithProjectFiles"] = "TAMPER - Lure falcon to this server room",
	["Hacking.UnlockHallwayDoor"] = "UNLOCK - Unlock Hallway Door",
	["Hacking.UnlockLoadingArea"] = "UNLOCK - Unlock Loading Area Gate",
	["Hacking.UnlockLoadingAreaDoor"] = "UNLOCK - Unlock Loading Area Door",
	["Hacking.VaultGuardLure"] = "URGENT_MESSAGE - Call Vault Guard to Security Center",
	["Hacking.FindPhonePin"] = "SEARCH - Find Phone Pin",
	["Hacking.ShutdownMetalDetectors"] = "SHUTDOWN - Disables Vault Metal Detectors",
	["Hacking.SearchLotInfo"] = "SEARCH - Search for info on the auction lots",
	["Name.Admin"] = "ADMIN",
	["Name.Control"] = "CONTROL",
	["Name.Falcon"] = "FALCON",
	["Name.Project"] = "PROJECT",
	["Name.Security"] = "SECURITY",
	["Name.Quincy"] = "QUINCY",
	["UI.CWilson"] = "CWILSON",
	["UI.MGrey"] = "MGREY",
	["UI.Photography"] = "PHOTOGRAPHY",
	["UI.RFID"] = "RFID",
	["UI.Vault"] = "VAULT",
}
module.Active = false
module.UI = require(script.InitUI)--script.HackingMapPreview:Clone()
module.UI.Parent = script
local function CleanupHacks()
	for i, v in module.UI.List:GetChildren() do
		if v:IsA("ImageButton") then
			v:Destroy()
		end
	end
end
local function Cleanup()
	module.UI.Parent = script
	CleanupHacks()
end

module.CachedText = nil

local function Localized(self: string)
	local DebugMission = workspace:FindFirstChild("DebugMission") or game.ReplicatedStorage:FindFirstChild("DebugMission")
	local tb = require(DebugMission.MissionSetup).CustomStrings
	if tb == nil then tb = {} end
	for i, v in IncludeLocalizedStrings do
		tb[i] = v
	end
	return tb[self] or "UNLOCALIZED_STRING"
end

local function RefreshHoverText()
	local HoverKeys = string.split(HoverText, " - ")
	local Key2 = HoverKeys[2]
	if #HoverKeys > 2 then
	for i=3, #HoverKeys do
		Key2 = Key2.." - "..HoverKeys[i]
	end end
	module.UI.HoverLabel.Text = `<font color="#cfcfcf"><font size="18">{HoverKeys[1]}</font></font><br/>{Key2}`
end

local function ResetHoverText()
	HoverText = module.CachedText
	RefreshHoverText()
end

local function AddHack(hackInfo: {})
	local HackButton = Instance.new("ImageButton")
	HackButton.Image = "rbxassetid://13749858361"
	HackButton.BackgroundTransparency = 1
	local Icon = Instance.new("ImageLabel")
	Icon.Parent = HackButton
	Icon.Image = hackInfo.Icon or "rbxassetid://13727834556"
	Icon.BackgroundTransparency = 1
	Icon.ImageColor3 = Color3.fromRGB(20, 20, 20)
	HackButton.Parent = module.UI.List
	HackButton.Name = `Option{hackInfo.Priority}`
	HackButton.Size = UDim2.new(0, 100, 0, 100)
	Icon.Size = UDim2.new(.5, 0, .5, 0)
	Icon.Position = UDim2.new(.25, 0, .25, 0)
	local HoverColorButton = false
	if hackInfo["Click"] ~= nil then
		HoverColorButton = true
		HackButton.Activated:Connect(hackInfo.Click)
	end
	HackButton.MouseEnter:Connect(function()
		if HoverColorButton then 
			game.TweenService:Create(HackButton, TweenInfo.new(.3), {ImageColor3 = Color3.fromHex("a05bf9")}):Play()
		end
		local DetectionRisk = tonumber(hackInfo.Suspicion)*tonumber(hackInfo.DeployTime)
		local DetectionText = DetectionRisk == 0 and `<font color="#c8c8c8">Undetectable</font>` or `{DetectionRisk} Detection Risk`
		HoverText = `{hackInfo.HackDesc} - {PurpleFont}{hackInfo.NetworkResources} Resources,</font> {DetectionText}`
		if hackInfo.FabricatedHack then HoverText = hackInfo.HackDesc end
		RefreshHoverText()	
	end)
	HackButton.MouseLeave:Connect(function()
		game.TweenService:Create(HackButton, TweenInfo.new(.3), {ImageColor3 = Color3.fromRGB(255, 255, 255)}):Play()
		ResetHoverText()
	end)
end

local function Hide(enabled: boolean)
	module.UI.Enabled = enabled
end

--[[local function CreateUI()
	return require(script.InitUI)
end]]

local function GetNode(nodeId: number|string)
	for _, v in workspace.DebugMission.Props:QueryDescendants("BasePart") do
		if tostring(v:GetAttribute("NetworkId")) == tostring(nodeId) then
			return v
		end
	end
end

local function Update()
	if not module.Active then Hide(false) end
	Hide(true)
	CleanupHacks()
	local DebugMission = workspace:FindFirstChild("DebugMission") or game.ReplicatedStorage:FindFirstChild("DebugMission")
	if not DebugMission then return end
	local Selected = Selection:Get():: {Instance}
	if #Selected > 1 then return end
	if #Selected <= 0 then
		Hide(false)
	end
	for i, v in Selected do
		if v:FindFirstAncestor("Props") and v:FindFirstAncestor("DebugMission") then
			if NetworkNodes[v.Name] == nil then Hide(false) continue end
			local StandardHoverName = NetworkNodes[v.Name]
			local NameTag = Localized(v:GetAttribute("NetworkNameTag")) ~= "UNLOCALIZED_STRING" and `_{Localized(v:GetAttribute("NetworkNameTag"))}` or ""
			HoverText = `{StandardHoverName}_{v:GetAttribute("NetworkId")}{NameTag} - {PurpleFont}Compromised</font>`
			module.CachedText = HoverText
			for _, hack in DefaultIcons[v.Name] or {} do
				AddHack(hack)
			end
			for _, component: Instance in DebugMission.StateComponents:QueryDescendants("BoolValue") do
				if component:GetAttribute("Type") == "CustomHack" and component:GetAttribute("NodeId") == v:GetAttribute("NetworkId") then
					AddHack({
						Priority = component:GetAttribute("Priority"),
						HackDesc = Localized(component:GetAttribute("DescriptionKey")),
						Icon = "rbxassetid://"..component:GetAttribute("IconId"),
						NetworkResources = tonumber(component:GetAttribute("DeployCost")),
						Suspicion = tonumber(component:GetAttribute("Suspicion")) or 0,
						DeployTime = tonumber(component:GetAttribute("DeployTime")) or 0,
						Click = function()
							Selection:Set({component})
						end,
					})
				end
			end
			local CamerasWatchedByNode = 0
			for _, camera: BasePart in DebugMission.Props:QueryDescendants("BasePart") do
				if camera.Name == "SecurityCamera" or camera.Name == "DomeCamera" and (camera:GetAttribute("NetworkDestination") == v:GetAttribute("NetworkId")) then
					if camera:GetAttribute("NetworkDestination") ~= v:GetAttribute("NetworkId") then continue end
					CamerasWatchedByNode += 1
				end
			end
			if CamerasWatchedByNode >= 1 then
				for _, hack in DefaultIcons.CameraRoutingNodes do
					hack.NetworkResources = math.floor(13 + CamerasWatchedByNode * 6.5)
					AddHack(hack)
				end
			end
			RefreshHoverText()
		elseif v:FindFirstAncestor("StateComponents") and v:FindFirstAncestor("DebugMission") and v:GetAttribute("Type") == "CustomHack" then
			local prop = GetNode(v:GetAttribute("NodeId"))
			local DetectionRisk = tonumber(v:GetAttribute("Suspicion"))*(tonumber(v:GetAttribute("DeployTime")) or 0)
			local DetectionText = DetectionRisk == 0 and `<font color="#c8c8c8">Undetectable</font>` or `{DetectionRisk} Detection Risk`
			HoverText = `{Localized(v:GetAttribute("DescriptionKey"))} - {PurpleFont}{v:GetAttribute("DeployCost")} Resources, </font>{DetectionText}`
			module.CachedText = HoverText
			local NameTag = Localized(v:GetAttribute("NetworkNameTag")) ~= "UNLOCALIZED_STRING" and `_{Localized(v:GetAttribute("NetworkNameTag"))}` or ""
			RefreshHoverText()
			AddHack({
				Priority = 1,
				HackDesc = `{NetworkNodes[prop.Name]}_{prop:GetAttribute("NetworkId")}{NameTag} - Go To Prop`,
				Icon = NetworkImageIds[v.Name],
				NetworkResources = 67,
				Suspicion = 6767,
				DeployTime = 67,
				FabricatedHack = true, -- because I made this hack up
				Click = function()
					Selection:Set({prop})
				end,
			})
		else Hide(false) end
	end
end

function module.Activate()
	module.Active = not module.Active
	
	if not module.Active then Cleanup() print("Digital Eye - Ending...")
	else 
		module.UI.Parent = game.CoreGui 
		Update() 
		print("Digital Eye - selected network nodes will display hack preview")
	end
end

function module.Init()
	--module.UI = CreateUI()
	if game.CoreGui:FindFirstChild("HackingMapPreview") then
		module.UI:Destroy()
		module.UI = game.CoreGui:FindFirstChild("HackingMapPreview")
		module.UI.Parent = script
	end
	Selection.SelectionChanged:Connect(Update)
end


return module
