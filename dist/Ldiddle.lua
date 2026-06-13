--[[
	Ldiddle (standalone bundle)
	A lightweight UI library for Roblox, written in Luau.

	This is a single-file build intended for the loadstring/HttpGet pattern:

		local Ldiddle = loadstring(game:HttpGet("https://raw.githubusercontent.com/.../Ldiddle.lua"))()
		local window = Ldiddle.CreateWindow({ Title = "My Hub" })
		local tab = window:AddTab("Main")
		tab:AddButton({ Text = "Click", Callback = function() print("hi") end })

	This file is generated from src/. Do not edit by hand; edit the modules in
	src/ and rebuild (see scripts/bundle.lua).
	Version: 0.1.0
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

-- ============================================================================
-- Util
-- ============================================================================
local Util = {}

function Util.create(className, props)
	local inst = Instance.new(className)
	if props then
		local children = props.Children
		for key, value in pairs(props) do
			if key ~= "Children" and key ~= "Parent" then
				inst[key] = value
			end
		end
		if children then
			for _, child in ipairs(children) do
				child.Parent = inst
			end
		end
		if props.Parent then
			inst.Parent = props.Parent
		end
	end
	return inst
end

function Util.corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = radius or UDim.new(0, 8)
	c.Parent = parent
	return c
end

function Util.stroke(parent, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

function Util.listLayout(parent, padding)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, padding or 6)
	layout.Parent = parent
	return layout
end

function Util.tween(inst, goal, duration, style)
	local info = TweenInfo.new(duration or 0.15, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local t = TweenService:Create(inst, info, goal)
	t:Play()
	return t
end

function Util.clamp(value, min, max)
	if value < min then return min end
	if value > max then return max end
	return value
end

function Util.lerp(a, b, alpha)
	return a + (b - a) * alpha
end

-- ============================================================================
-- Theme
-- ============================================================================
local Theme = {}

local Dark = {
	Background = Color3.fromRGB(24, 24, 28),
	Secondary = Color3.fromRGB(34, 34, 40),
	Accent = Color3.fromRGB(98, 114, 255),
	Text = Color3.fromRGB(236, 236, 240),
	MutedText = Color3.fromRGB(150, 150, 160),
	Stroke = Color3.fromRGB(48, 48, 56),
	CornerRadius = UDim.new(0, 8),
	Font = Enum.Font.GothamMedium,
	TextSize = 14,
}

local Light = {
	Background = Color3.fromRGB(244, 244, 248),
	Secondary = Color3.fromRGB(255, 255, 255),
	Accent = Color3.fromRGB(72, 90, 240),
	Text = Color3.fromRGB(28, 28, 32),
	MutedText = Color3.fromRGB(120, 120, 130),
	Stroke = Color3.fromRGB(220, 220, 228),
	CornerRadius = UDim.new(0, 8),
	Font = Enum.Font.GothamMedium,
	TextSize = 14,
}

local Midnight = {
	Background = Color3.fromRGB(14, 16, 24),
	Secondary = Color3.fromRGB(22, 26, 38),
	Accent = Color3.fromRGB(0, 200, 180),
	Text = Color3.fromRGB(224, 232, 244),
	MutedText = Color3.fromRGB(120, 132, 150),
	Stroke = Color3.fromRGB(36, 42, 58),
	CornerRadius = UDim.new(0, 10),
	Font = Enum.Font.GothamMedium,
	TextSize = 14,
}

local presets = { Dark = Dark, Light = Light, Midnight = Midnight }
Theme.Default = Dark

function Theme.Get(name)
	return presets[name] or Theme.Default
end

function Theme.Merge(base, override)
	local result = {}
	for key, value in pairs(base) do
		result[key] = value
	end
	for key, value in pairs(override) do
		result[key] = value
	end
	return result
end

-- ============================================================================
-- Button
-- ============================================================================
local Button = {}
Button.__index = Button

function Button.new(tab, config)
	local self = setmetatable({}, Button)
	local theme = tab.Theme
	local callback = config.Callback

	local frame = Util.create("TextButton", {
		Name = "Button",
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = theme.Secondary,
		AutoButtonColor = false,
		Text = config.Text or "Button",
		TextColor3 = theme.Text,
		Font = theme.Font,
		TextSize = theme.TextSize,
		BorderSizePixel = 0,
		Parent = tab.Page,
	})
	Util.corner(frame, UDim.new(0, 6))
	Util.stroke(frame, theme.Stroke, 1)

	frame.MouseEnter:Connect(function()
		Util.tween(frame, { BackgroundColor3 = theme.Stroke }, 0.12)
	end)
	frame.MouseLeave:Connect(function()
		Util.tween(frame, { BackgroundColor3 = theme.Secondary }, 0.12)
	end)
	frame.MouseButton1Click:Connect(function()
		Util.tween(frame, { BackgroundColor3 = theme.Accent }, 0.08)
		task.wait(0.08)
		Util.tween(frame, { BackgroundColor3 = theme.Secondary }, 0.12)
		if callback then
			task.spawn(callback)
		end
	end)

	self.Instance = frame
	return self
end

function Button:SetText(text)
	self.Instance.Text = text
end

-- ============================================================================
-- Toggle
-- ============================================================================
local Toggle = {}
Toggle.__index = Toggle

function Toggle.new(tab, config)
	local self = setmetatable({}, Toggle)
	local theme = tab.Theme
	local callback = config.Callback
	self.Value = config.Default or false

	local frame = Util.create("Frame", {
		Name = "Toggle",
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = theme.Secondary,
		BorderSizePixel = 0,
		Parent = tab.Page,
	})
	Util.corner(frame, UDim.new(0, 6))
	Util.stroke(frame, theme.Stroke, 1)

	Util.create("TextLabel", {
		Size = UDim2.new(1, -64, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = config.Text or "Toggle",
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Parent = frame,
	})

	local track = Util.create("TextButton", {
		Name = "Track",
		Size = UDim2.fromOffset(40, 20),
		Position = UDim2.new(1, -52, 0.5, -10),
		BackgroundColor3 = theme.Stroke,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		Parent = frame,
	})
	Util.corner(track, UDim.new(1, 0))

	local knob = Util.create("Frame", {
		Name = "Knob",
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.fromOffset(2, 2),
		BackgroundColor3 = theme.Text,
		BorderSizePixel = 0,
		Parent = track,
	})
	Util.corner(knob, UDim.new(1, 0))

	local function render(animated)
		local on = self.Value
		local knobGoal = on and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)
		local trackGoal = on and theme.Accent or theme.Stroke
		if animated then
			Util.tween(knob, { Position = knobGoal }, 0.12)
			Util.tween(track, { BackgroundColor3 = trackGoal }, 0.12)
		else
			knob.Position = knobGoal
			track.BackgroundColor3 = trackGoal
		end
	end

	local function flip()
		self.Value = not self.Value
		render(true)
		if callback then
			task.spawn(callback, self.Value)
		end
	end

	track.MouseButton1Click:Connect(flip)
	render(false)

	self.Instance = frame
	self._render = render
	self._callback = callback
	return self
end

function Toggle:Set(value)
	self.Value = value
	self._render(true)
	if self._callback then
		task.spawn(self._callback, value)
	end
end

-- ============================================================================
-- Slider
-- ============================================================================
local Slider = {}
Slider.__index = Slider

local function roundTo(value, decimals)
	local mult = 10 ^ decimals
	return math.floor(value * mult + 0.5) / mult
end

function Slider.new(tab, config)
	local self = setmetatable({}, Slider)
	local theme = tab.Theme
	local min = config.Min or 0
	local max = config.Max or 100
	local decimals = config.Decimals or 0
	local callback = config.Callback
	self.Value = Util.clamp(config.Default or min, min, max)

	local frame = Util.create("Frame", {
		Name = "Slider",
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundColor3 = theme.Secondary,
		BorderSizePixel = 0,
		Parent = tab.Page,
	})
	Util.corner(frame, UDim.new(0, 6))
	Util.stroke(frame, theme.Stroke, 1)

	Util.create("TextLabel", {
		Size = UDim2.new(1, -24, 0, 20),
		Position = UDim2.fromOffset(12, 6),
		BackgroundTransparency = 1,
		Text = config.Text or "Slider",
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Parent = frame,
	})

	local valueLabel = Util.create("TextLabel", {
		Size = UDim2.new(0, 60, 0, 20),
		Position = UDim2.new(1, -72, 0, 6),
		BackgroundTransparency = 1,
		Text = tostring(self.Value),
		TextColor3 = theme.MutedText,
		TextXAlignment = Enum.TextXAlignment.Right,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Parent = frame,
	})

	local track = Util.create("Frame", {
		Name = "Track",
		Size = UDim2.new(1, -24, 0, 6),
		Position = UDim2.fromOffset(12, 34),
		BackgroundColor3 = theme.Stroke,
		BorderSizePixel = 0,
		Parent = frame,
	})
	Util.corner(track, UDim.new(1, 0))

	local fill = Util.create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = theme.Accent,
		BorderSizePixel = 0,
		Parent = track,
	})
	Util.corner(fill, UDim.new(1, 0))

	local function setFromAlpha(alpha, fire)
		alpha = Util.clamp(alpha, 0, 1)
		local raw = Util.lerp(min, max, alpha)
		self.Value = roundTo(raw, decimals)
		fill.Size = UDim2.fromScale((self.Value - min) / (max - min), 1)
		valueLabel.Text = tostring(self.Value)
		if fire and callback then
			task.spawn(callback, self.Value)
		end
	end

	local dragging = false

	local function updateFromInput()
		local mouse = UserInputService:GetMouseLocation()
		local alpha = (mouse.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
		setFromAlpha(alpha, true)
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			updateFromInput()
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	RunService.RenderStepped:Connect(function()
		if dragging then
			updateFromInput()
		end
	end)

	setFromAlpha((self.Value - min) / (max - min), false)

	self.Instance = frame
	self._setFromAlpha = setFromAlpha
	self._min = min
	self._max = max
	return self
end

function Slider:Set(value)
	local alpha = (Util.clamp(value, self._min, self._max) - self._min) / (self._max - self._min)
	self._setFromAlpha(alpha, true)
end

-- ============================================================================
-- Dropdown
-- ============================================================================
local Dropdown = {}
Dropdown.__index = Dropdown
local ROW_HEIGHT = 28

function Dropdown.new(tab, config)
	local self = setmetatable({}, Dropdown)
	local theme = tab.Theme
	local options = config.Options or {}
	local callback = config.Callback
	self.Value = config.Default
	self.Open = false

	local frame = Util.create("Frame", {
		Name = "Dropdown",
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = theme.Secondary,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = tab.Page,
	})
	Util.corner(frame, UDim.new(0, 6))
	Util.stroke(frame, theme.Stroke, 1)

	local header = Util.create("TextButton", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = frame,
	})

	local baseText = config.Text or "Dropdown"

	local label = Util.create("TextLabel", {
		Size = UDim2.new(1, -40, 0, 34),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = baseText .. ": " .. (self.Value or "None"),
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Parent = header,
	})

	local arrow = Util.create("TextLabel", {
		Size = UDim2.fromOffset(24, 34),
		Position = UDim2.new(1, -28, 0, 0),
		BackgroundTransparency = 1,
		Text = "v",
		TextColor3 = theme.MutedText,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Parent = header,
	})

	local listContainer = Util.create("Frame", {
		Name = "List",
		Size = UDim2.new(1, -16, 0, 0),
		Position = UDim2.fromOffset(8, 36),
		BackgroundTransparency = 1,
		Parent = frame,
	})
	Util.listLayout(listContainer, 2)

	local function select(option)
		self.Value = option
		label.Text = baseText .. ": " .. option
		if callback then
			task.spawn(callback, option)
		end
	end

	for _, option in ipairs(options) do
		local row = Util.create("TextButton", {
			Name = option,
			Size = UDim2.new(1, 0, 0, ROW_HEIGHT - 2),
			BackgroundColor3 = theme.Background,
			AutoButtonColor = false,
			Text = option,
			TextColor3 = theme.MutedText,
			Font = theme.Font,
			TextSize = theme.TextSize,
			BorderSizePixel = 0,
			Parent = listContainer,
		})
		Util.corner(row, UDim.new(0, 4))
		row.MouseButton1Click:Connect(function()
			select(option)
			self:Toggle(false)
		end)
		row.MouseEnter:Connect(function()
			Util.tween(row, { TextColor3 = theme.Text }, 0.1)
		end)
		row.MouseLeave:Connect(function()
			Util.tween(row, { TextColor3 = theme.MutedText }, 0.1)
		end)
	end

	header.MouseButton1Click:Connect(function()
		self:Toggle()
	end)

	self.Instance = frame
	self._frame = frame
	self._arrow = arrow
	self._count = #options
	return self
end

function Dropdown:Toggle(state)
	if state == nil then
		self.Open = not self.Open
	else
		self.Open = state
	end
	local expanded = 34 + 4 + self._count * ROW_HEIGHT
	local goal = self.Open and expanded or 34
	Util.tween(self._frame, { Size = UDim2.new(1, 0, 0, goal) }, 0.15)
	Util.tween(self._arrow, { Rotation = self.Open and 180 or 0 }, 0.15)
end

function Dropdown:Get()
	return self.Value
end

-- ============================================================================
-- Textbox
-- ============================================================================
local Textbox = {}
Textbox.__index = Textbox

function Textbox.new(tab, config)
	local self = setmetatable({}, Textbox)
	local theme = tab.Theme
	local callback = config.Callback

	local frame = Util.create("Frame", {
		Name = "Textbox",
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = theme.Secondary,
		BorderSizePixel = 0,
		Parent = tab.Page,
	})
	Util.corner(frame, UDim.new(0, 6))
	Util.stroke(frame, theme.Stroke, 1)

	local hasLabel = config.Text ~= nil
	if hasLabel then
		Util.create("TextLabel", {
			Size = UDim2.new(0.4, -12, 1, 0),
			Position = UDim2.fromOffset(12, 0),
			BackgroundTransparency = 1,
			Text = config.Text,
			TextColor3 = theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = theme.Font,
			TextSize = theme.TextSize,
			Parent = frame,
		})
	end

	local inputWidth = hasLabel and UDim2.new(0.6, -12, 1, -10) or UDim2.new(1, -16, 1, -10)
	local inputX = hasLabel and UDim2.new(0.4, 4, 0, 5) or UDim2.fromOffset(8, 5)

	local box = Util.create("TextBox", {
		Name = "Input",
		Size = inputWidth,
		Position = inputX,
		BackgroundColor3 = theme.Background,
		Text = config.Default or "",
		PlaceholderText = config.Placeholder or "...",
		PlaceholderColor3 = theme.MutedText,
		TextColor3 = theme.Text,
		Font = theme.Font,
		TextSize = theme.TextSize,
		ClearTextOnFocus = config.ClearOnFocus or false,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = frame,
	})
	Util.corner(box, UDim.new(0, 4))
	Util.create("UIPadding", {
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
		Parent = box,
	})

	box.Focused:Connect(function()
		Util.tween(frame, { BackgroundColor3 = theme.Stroke }, 0.12)
	end)
	box.FocusLost:Connect(function()
		Util.tween(frame, { BackgroundColor3 = theme.Secondary }, 0.12)
		self.Value = box.Text
		if callback then
			task.spawn(callback, box.Text)
		end
	end)

	self.Value = config.Default or ""
	self.Instance = frame
	self._box = box
	return self
end

function Textbox:Set(text)
	self._box.Text = text
	self.Value = text
end

function Textbox:Get()
	return self._box.Text
end

-- ============================================================================
-- Label
-- ============================================================================
local Label = {}
Label.__index = Label

function Label.new(tab, text)
	local self = setmetatable({}, Label)
	local theme = tab.Theme

	local frame = Util.create("TextLabel", {
		Name = "Label",
		Size = UDim2.new(1, 0, 0, 22),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = theme.MutedText,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Parent = tab.Page,
	})

	self.Instance = frame
	return self
end

function Label:SetText(text)
	self.Instance.Text = text
end

-- ============================================================================
-- Tab
-- ============================================================================
local Tab = {}
Tab.__index = Tab

function Tab.new(window, name)
	local self = setmetatable({}, Tab)
	self.Window = window
	self.Theme = window.Theme
	self.Name = name
	local theme = window.Theme

	local button = Util.create("TextButton", {
		Name = name,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = theme.Accent,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = name,
		TextColor3 = theme.MutedText,
		Font = theme.Font,
		TextSize = theme.TextSize,
		BorderSizePixel = 0,
		Parent = window.TabBar,
	})
	Util.corner(button, UDim.new(0, 6))

	local page = Util.create("ScrollingFrame", {
		Name = name .. "Page",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
		Parent = window.Content,
	})
	Util.listLayout(page, 8)
	Util.create("UIPadding", {
		PaddingTop = UDim.new(0, 4),
		PaddingRight = UDim.new(0, 6),
		Parent = page,
	})

	button.MouseButton1Click:Connect(function()
		window:SelectTab(self)
	end)

	self.Button = button
	self.Page = page
	return self
end

function Tab:SetActive(active)
	local theme = self.Theme
	if active then
		self.Button.BackgroundColor3 = theme.Accent
	end
	Util.tween(self.Button, {
		BackgroundTransparency = active and 0 or 1,
		TextColor3 = active and theme.Text or theme.MutedText,
	}, 0.12)
end

function Tab:AddButton(config) return Button.new(self, config) end
function Tab:AddToggle(config) return Toggle.new(self, config) end
function Tab:AddSlider(config) return Slider.new(self, config) end
function Tab:AddDropdown(config) return Dropdown.new(self, config) end
function Tab:AddTextbox(config) return Textbox.new(self, config) end
function Tab:AddLabel(text) return Label.new(self, text) end

-- ============================================================================
-- Window
-- ============================================================================
local Window = {}
Window.__index = Window

local function getParentGui()
	-- Prefer CoreGui via executor-provided gethui when available (exploit env),
	-- otherwise fall back to PlayerGui, then CoreGui.
	local ok, hui = pcall(function()
		return gethui and gethui()
	end)
	if ok and hui then
		return hui
	end
	local player = Players.LocalPlayer
	if player then
		local pg = player:FindFirstChildOfClass("PlayerGui")
		if pg then
			return pg
		end
	end
	return game:GetService("CoreGui")
end

local function makeDraggable(handle, target)
	local dragging = false
	local dragStart, startPos

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

function Window.new(theme, config)
	local self = setmetatable({}, Window)
	self.Theme = theme
	self.Tabs = {}
	self.ActiveTab = nil

	local gui = Util.create("ScreenGui", {
		Name = "Ldiddle",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
	})

	local root = Util.create("Frame", {
		Name = "Root",
		Size = config.Size or UDim2.fromOffset(520, 360),
		Position = config.Position or UDim2.new(0.5, -260, 0.5, -180),
		BackgroundColor3 = theme.Background,
		BorderSizePixel = 0,
		Parent = gui,
	})
	Util.corner(root, theme.CornerRadius)
	Util.stroke(root, theme.Stroke, 1)

	local titleBar = Util.create("Frame", {
		Name = "TitleBar",
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = theme.Secondary,
		BorderSizePixel = 0,
		Parent = root,
	})
	Util.corner(titleBar, theme.CornerRadius)

	Util.create("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = config.Title or "Ldiddle",
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = theme.Font,
		TextSize = theme.TextSize + 2,
		Parent = titleBar,
	})

	local tabBar = Util.create("ScrollingFrame", {
		Name = "TabBar",
		Size = UDim2.new(0, 130, 1, -44),
		Position = UDim2.fromOffset(8, 40),
		BackgroundColor3 = theme.Secondary,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = root,
	})
	Util.corner(tabBar, theme.CornerRadius)
	Util.listLayout(tabBar, 4)
	Util.create("UIPadding", {
		PaddingTop = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 6),
		Parent = tabBar,
	})

	local content = Util.create("Frame", {
		Name = "Content",
		Size = UDim2.new(1, -154, 1, -44),
		Position = UDim2.fromOffset(146, 40),
		BackgroundTransparency = 1,
		Parent = root,
	})

	self.Gui = gui
	self.Root = root
	self.TabBar = tabBar
	self.Content = content

	makeDraggable(titleBar, root)

	local toggleKey = config.ToggleKey
	if toggleKey then
		UserInputService.InputBegan:Connect(function(input, processed)
			if processed then return end
			if input.KeyCode == toggleKey then
				root.Visible = not root.Visible
			end
		end)
	end

	gui.Parent = getParentGui()
	return self
end

function Window:AddTab(name)
	local tab = Tab.new(self, name)
	table.insert(self.Tabs, tab)
	if not self.ActiveTab then
		self:SelectTab(tab)
	end
	return tab
end

function Window:SelectTab(tab)
	for _, other in ipairs(self.Tabs) do
		other.Page.Visible = (other == tab)
		other:SetActive(other == tab)
	end
	self.ActiveTab = tab
end

function Window:Destroy()
	self.Gui:Destroy()
	self.Tabs = {}
	self.ActiveTab = nil
end

-- ============================================================================
-- Ldiddle (public API)
-- ============================================================================
local Ldiddle = {}
Ldiddle.Version = "0.1.0"
Ldiddle.Theme = Theme.Default
Ldiddle.Util = Util
Ldiddle.Themes = Theme

function Ldiddle.SetTheme(theme)
	if typeof(theme) == "string" then
		Ldiddle.Theme = Theme.Get(theme)
	else
		Ldiddle.Theme = Theme.Merge(Theme.Default, theme)
	end
end

function Ldiddle.CreateWindow(config)
	return Window.new(Ldiddle.Theme, config or {})
end

return Ldiddle
