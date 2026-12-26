local Types = require(script.types)
--local DynamicShapeModule = require(script.modules.creator.DynamicShape)

local Library: Types.LibraryType = {
	Windows = {},

	-- funcs  --
	Init = nil,
	Window = nil,
	KeySystem = nil,
	Notification = nil,
	--
	AddLanguage = nil,
	SetLanguage = nil,
	--
	LoadAsset = nil,

	-- objs --
	ScreenGui = nil,
	HUI = gethui and gethui() or game:GetService("CoreGui") or game.Players.LocalPlayer.PlayerGui,

	-- modules --
	Creator = nil,

	--
	Island = nil,
}

function Library:Init(Parent)
	self.Creator = require(script.modules.creator):Init(Library)
	repeat
		task.wait()
	until self.Creator.IsLoaded

	self.ScreenGui = self.Creator:New("ScreenGui", {
		Name = "WindUI",
		Parent = Parent,
		ScreenInsets = "None",
		IgnoreGuiInset = true,
	}, {
		self.Creator:New("Folder", {
			Name = "Overlay",
		}),
		self.Creator:New("Folder", {
			Name = "Windows",
			Parent = Library.ScreenGui,
		}),
		self.Creator:New("Folder", {
			Name = "KeySystem",
			Parent = Library.ScreenGui,
		}),
		self.Creator:New("Frame", {
			Name = "Calibrate",
			Size = UDim2.new(0, 0, 0, 0),
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
		}),
	})

	--[[DynamicShapeModule:Prewarm({ "Squircle" }, {
		Parent = self.ScreenGui,
		Budget = 6,
	})]]

		local function UpdateUIScale()
		local Camera = workspace.CurrentCamera
		local Viewport = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
		local Scale = math.clamp(math.min(Viewport.X / 900, Viewport.Y / 560), 0.5, 1)
		self.Creator:SetUIScale(Scale)
	end

	UpdateUIScale()

	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateUIScale)
	end
	require(script.components.ui.Notification):Init(self.ScreenGui)

	--

	self.Island = require(script.components.core.island):New({ Parent = self.ScreenGui.Overlay, Draggable = true })

	return self
end

--

function Library:AddLanguage(Lang, Values)
	self.Creator.LanguageModule.Localizations[Lang] = Values

	return self
end
function Library:SetLanguage(Language)
	self.Creator.LanguageModule:SetLanguage(Language)

	return self
end

function Library:LoadAsset(...)
	return self.Creator:LoadAsset(...)
end

--

function Library:Window(Properties)
	return require(script.components.ui.Window):New(Properties, self)
end

function Library:Notification(Properties)
	return require(script.components.ui.Notification):New(Properties)
end

function Library:KeySystem(Properties)
	return require(script.components.ui.KeySystem):New(Properties, self)
end

_G.WindUI = Library

return Library:Init(Library.HUI)
