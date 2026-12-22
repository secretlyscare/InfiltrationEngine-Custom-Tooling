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
	"IconLibrary",
	"A library of InfiltrationEngine icon and asset ids",
	"rbxassetid://116749120073095",
	"Icon Library",
}
module.Button = nil
module.DockUI = nil
module.UseDockUI = true
module.DockWidgetInfo = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Left)
module.YieldForMission = false
module.Reference = nil:: APIReference

module.UIHolderFrame = nil
module.UIList = 1

local CoreGui = game.CoreGui
local lib = require(`@self/lib`)

local function Create(Class: string, properties: {[string]: any}, children: {Instance}?, attributes: {[string]: any}?): Instance
	local instance = Instance.new(Class)
	for i, v in properties do
		instance[i] = v
	end
	if children then
		for i, v in children do
			v.Parent = instance
		end
	end
	if attributes then
		for i, v in attributes do
			instance:SetAttribute(i, v)
		end
	end
	return instance
end

local Pallete = {
	Background = Color3.fromHex("191a1f"),
	Darker1 = Color3.fromHex("1e1f24"),
	Darker2 = Color3.fromHex("131316"),
	Text = Color3.fromRGB(255, 255, 255)
}

local DefaultButton = {
	"TextButton",
	{
		Text = "",
		Size = UDim2.new(0, 100, 0, 110),
		BackgroundColor3 = Pallete.Darker2
	},
	{
		Create("UICorner", {CornerRadius = UDim.new(0, 10)}),
	}
}

function module.AddButton(id)
	local UI = module.UIHolderFrame
	local UIButton = Create(unpack(DefaultButton)):: TextButton
	UIButton:SetAttribute("Category", id.Category or "")
	UIButton.Name = id.Name
	UIButton.Parent = UI
	local UIIconPreview = Create("ImageLabel", {
		Size = UDim2.new(0, 90, 0, 90),
		Position = UDim2.new(0, 5, 0, 5),
		BackgroundColor3 = Pallete.Darker1,
		Image = `rbxassetid://{string.gsub(id.Icon, "rbxassetid://", "")}`
	}, {Create("UICorner", {CornerRadius = UDim.new(0, 10)})})
	UIIconPreview.Parent = UIButton
	local NameText = Create("TextBox", {
		PlaceholderText = "",
		TextEditable = false,
		Text = id.Name,
		Size = UDim2.new(.9, 0, 0, 10),
		Position = UDim2.new(0.05, 0, 0, 100),
		BackgroundTransparency = 1,
		TextColor3 = Pallete.Text,
	}):: TextBox
	NameText.Parent = UIButton
	local function DisplayIconId(noPrefix: boolean?)
		local shownText = UIIconPreview.Image
		if noPrefix == true then
			shownText = shownText:gsub("rbxassetid://", "")
			for _, v in module.UIHolderFrame:GetDescendants() do
				if v:IsA("TextBox") and v.Parent ~= UIButton then
					v:ReleaseFocus()
				end
			end
		end
		NameText.Text = shownText
		NameText:CaptureFocus()
		NameText.SelectionStart = 0
		NameText.CursorPosition = #NameText.Text+1
		NameText.FocusLost:Wait()
		NameText.Text = id.Name
	end
	UIButton.MouseButton1Click:Connect(DisplayIconId)
	UIButton.MouseButton2Click:Connect(function() DisplayIconId(true) end) -- Connects to a seperate function to pass custom argument
end

function module.Activate()
	module.DockUI.Enabled = not module.DockUI.Enabled
end

function module.HideUnsearched(List, Query: string)
	for _, v in List:QueryDescendants("TextButton") do
		v.Visible = true
	end
	for _, v in List:QueryDescendants("TextButton") do
		local selfCategories = string.split((v:GetAttribute("Category") or ""):lower(), "|")
		local HasCategory = false
		for _, category in selfCategories do
			if category:find(Query:lower()) then
				HasCategory = true
				break
			end
		end
		if not v.Name:lower():find(Query:lower()) 
			and not v:GetAttribute("SearchExclude") 
			and not HasCategory then
			v.Visible = false
		end
	end
end

local function UpdateUI()
	for i, v: Instance in module.DockUI:GetChildren() do
		if not v:IsA("GuiObject") then continue end
		local UIList = v:GetAttribute("UIListItem") or 1 -- UI list determines the visible UI tab
		v.Visible = module.UIList == UIList
	end
end

function module.SetupAPI()
	module.Reference.AddAPIExtension("IconLibrary", "Scare", {
		AddIcon = module.AddButton,
		AddPermanentIcon = function(data)
			warn("Icon Library - A plugin is currently adding an icon to your library. If you didn't approve this, consider vetting your plugins")
			local PluginSettingStore = script.Parent.Parent.PluginSettingStorage
			local currentValue = game:GetService("HttpService"):JSONDecode(PluginSettingStore.Value)
			local iconName = "Custom Icon"
			currentValue[`IconLibrary_{#currentValue}`] = data.Id
			PluginSettingStore.Value = game:GetService("HttpService"):JSONEncode(currentValue)
			module.AddButton(data)
		end,
		PluginIcons = lib,
		GetLocalIcons = function()
			local t = {}
			local PluginSettingStore = script.Parent.Parent.PluginSettingStorage
			local currentValue = game:GetService("HttpService"):JSONDecode(PluginSettingStore.Value)
			for i, v in currentValue do
				if i:find("IconLibrary") then
					table.insert(t, {Category = "Custom", Icon = v, Name = "Custom Icon"})
				end
			end
			return t
		end,
		GetAllIcons = function()
			local t = {}
			local PluginSettingStore = script.Parent.Parent.PluginSettingStorage
			local currentValue = game:GetService("HttpService"):JSONDecode(PluginSettingStore.Value)
			for i, v in currentValue do
				if i:find("IconLibrary") then
					table.insert(t, {Category = "Custom", Icon = v, Name = "Custom Icon"})
				end
			end
			for i, v in lib do
				table.insert(t, v)
			end
			return t
		end,
	})
end

function module.SetupCustomUI(UI: ScrollingFrame)
	local PluginSettingStore = script.Parent.Parent.PluginSettingStorage
	local currentValue = game:GetService("HttpService"):JSONDecode(PluginSettingStore.Value)
	for i, v in currentValue do
		if i:find("IconLibrary") then
			module.AddButton({Category = "Custom", Icon = v, Name = "Custom Icon"})
		end
	end
	
	local PreviewSize = UDim2.new(0, 100, 0, 100)
	
	-- Button
	
	local CustomIconButton = Create(unpack(DefaultButton))
	CustomIconButton.Parent = UI
	CustomIconButton:SetAttribute("SearchExclude", true)
	CustomIconButton.Name = "A0"
	CustomIconButton.BorderSizePixel = 0
	Create("TextLabel", {
		Size = UDim2.new(0, 90, 0, 90),
		Position = UDim2.new(0, 5, 0, 5),
		BackgroundColor3 = Pallete.Darker1,
		TextColor3 = Pallete.Text,
		TextScaled = true,
		Text = "+",
		RichText = true,
		Parent = CustomIconButton
	}, {Create("UICorner", {CornerRadius = UDim.new(0, 10)}), Create("UIStroke", {Thickness = 2})})
	Create("TextBox", {
		PlaceholderText = "",
		TextEditable = false,
		Text = "Custom Icon",
		Size = UDim2.new(.9, 0, 0, 10),
		Position = UDim2.new(0.05, 0, 0, 100),
		BackgroundTransparency = 1,
		TextColor3 = Pallete.Text,
		Parent = CustomIconButton
	})
	CustomIconButton.Activated:Connect(function()
		module.UIList = 2
		UpdateUI()
	end)
	
	-- UI
	
	local Holder = Create("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			Parent = module.DockUI,	
			Visible = false
		}, nil, {UIListItem = 2,}
	)
	
	local ImageBox = Create("TextBox", {
		PlaceholderText = "Asset ID...",
		TextEditable = true,
		Text = "",
		Size = UDim2.new(.9, 0, 0, 50),
		Position = UDim2.new(0.05, 0, 0, 10),
		BackgroundColor3 = Pallete.Darker1,
		TextColor3 = Pallete.Text,
		PlaceholderColor3 = Pallete.Text,
		Parent = Holder,
		TextSize = 20,
	})
	local ImagePreview = Create("ImageLabel", {
		BackgroundColor3 = Pallete.Darker1,
		Position = UDim2.new(.5, -(PreviewSize.X.Offset/2), 0, PreviewSize.Y.Offset/3*2+70),
		Size = PreviewSize,
		Parent = Holder,
	})
	local SubmitButton = Create("TextButton", {
		Text = "Create",
		TextColor3 = Pallete.Text,
		Size = UDim2.new(.7, 0, 0, 50),
		Position = UDim2.new(.15, 0, 0, 250),
		Parent = Holder,
		BackgroundColor3 = Pallete.Darker1,
		TextScaled = true,
	}, {
		Create("UICorner", {CornerRadius = UDim.new(0, 10)}),
		Create("UIStroke", {Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
	})
	local Cancel = Create("TextButton", {
		Text = "Close",
		TextColor3 = Pallete.Text,
		Size = UDim2.new(.7, 0, 0, 50),
		Position = UDim2.new(.15, 0, 0, 320),
		Parent = Holder,
		BackgroundColor3 = Pallete.Darker1,
		TextScaled = true,
	}, {
		Create("UICorner", {CornerRadius = UDim.new(0, 10)}),
		Create("UIStroke", {Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
	})
	local text = ImageBox.Text:: string
	ImageBox:GetPropertyChangedSignal("Text"):Connect(function()
		text = ImageBox.Text
		if not text:find("rbxassetid://") then
			text = "rbxassetid://"..text
		end
		ImagePreview.Image = text
	end)
	
	-- Activation
	
	SubmitButton.Activated:Connect(function()
		if text ~= "" then
			currentValue = game:GetService("HttpService"):JSONDecode(PluginSettingStore.Value)
			local iconName = "Custom Icon"
			currentValue[`IconLibrary_{#currentValue}`] = text
			PluginSettingStore.Value = game:GetService("HttpService"):JSONEncode(currentValue)
			module.UIList = 1
			module.AddButton({
				Category = "Custom",
				Icon = text,
				iconName
			})
			UpdateUI()
		else
			warn("Required fields missing for button creation")
		end
	end)
	Cancel.Activated:Connect(function()
		module.UIList = 1
		UpdateUI()
	end)
	
end

function module.Init()
	UpdateUI() -- Make sure UI on secondary lists aren't visible
	module.DockUI.Name = "InfiltrationEngineIcons"
	module.DockUI.Title = "Icon	Library"
	local UI = Create(
		"ScrollingFrame",
		{
			Size = UDim2.new(1, 0, .9, 0),
			Position = UDim2.new(0, 0, .1, 0),
			BackgroundTransparency = 1,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(0, 0, 0, 0)
		},
		{
			Create("UIGridLayout", {CellPadding = UDim2.new(0, 10, 0, 10), CellSize = UDim2.new(0, 100, 0, 115)}),
			Create("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 10)}),
		}
	)
	UI:SetAttribute("UIListItem", 1)
	local SearchBar = Create("TextBox", {
		PlaceholderText = "Search...",
		PlaceholderColor3 = Pallete.Text,
		TextColor3 = Pallete.Text,
		Text = "",
		BackgroundColor3 = Pallete.Darker2,
		Size = UDim2.new(1, 0, .1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		Parent = module.DockUI,
		TextSize = 13
	}):: TextBox
	SearchBar:SetAttribute("UIListItem", 1)
	SearchBar:GetPropertyChangedSignal("Text"):Connect(function()
		module.HideUnsearched(UI, SearchBar.Text)
	end)
	UI.Parent = module.DockUI
	module.UIHolderFrame = UI
	
	-- Custom icons
	
	module.SetupCustomUI(UI)
	
	-- API (for the bot seed calculator guy)
	
	
	task.spawn(function()
		repeat task.wait(1) until module.Reference ~= nil
		module.SetupAPI()
	end)
	
	for _, id in lib do
		module.AddButton(id)
	end
end


return module
