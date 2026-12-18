local Consumer = require(script.Parent.APIConsumer)
local toolbar = plugin:CreateToolbar("Infil2")
local Tools = script.Parent.Tools
local API = nil
for _, v in Tools:GetChildren() do
	if not v:IsA("ModuleScript") and v:IsA("Folder") and v:FindFirstChild("_init") then
		-- This is used to allow building from source while sustaining
		local module = Instance.new("ModuleScript")
		module.Parent = v.Parent
		module.Source = v._init.Source
		v._init:Destroy()
		for _, b in v:GetChildren() do
			b.Parent = module
		end
		module.Name = v.Name
		v:Destroy()
		v = module
	end
	task.spawn(function()
		local content = require(v)
		local success, NoButton = pcall(function() return v.NoButton end)
		if not success then NoButton = false end
		local s, YieldForMission = pcall(function() return content.YieldForMission end)
		local success3, UseDockUI = pcall(function() return content.UseDockUI end)
		if not s or YieldForMission == nil then YieldForMission = true end
		if YieldForMission then 
			repeat task.wait() until workspace:FindFirstChild("DebugMission") 
				or game.ReplicatedStorage:FindFirstChild("DebugMission") 
		end
		if success3 and UseDockUI then
			content.DockUI = plugin:CreateDockWidgetPluginGuiAsync(content.Setup[1], content.DockWidgetInfo)
		end
		if NoButton == false then
			local button = toolbar:CreateButton(unpack(content.Setup))
			content.Button = button
			button.Click:Connect(content.Activate)
		end
		content.Reference = API
		content.Init()
	end)
end

local PluginSettingStore = script.Parent.PluginSettingStorage
local HttpService = game:GetService("HttpService")
local success, playerSettings = pcall(function()
	return plugin:GetSetting("PluginSettings")
end)
if success and playerSettings ~= nil then
	PluginSettingStore.Value = HttpService:JSONEncode(playerSettings)
else
	plugin:SetSetting("PluginSettings", {})
	PluginSettingStore.Value = "{}"
end
PluginSettingStore:GetPropertyChangedSignal("Value"):Connect(function()
	local self = PluginSettingStore.Value
	plugin:SetSetting("PluginSettings", HttpService:JSONDecode(self))
end)

API = Consumer.WaitForAPI(15)
while task.wait(10) do
	local s, e = Consumer.TryGetAPI()
	if s then API = e end
	for _, v in Tools:GetChildren() do
		if not v:IsA("ModuleScript") then continue end
		local content = require(v)
		content.Reference = API
	end
end
