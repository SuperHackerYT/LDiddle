--!strict
--[[
	Tab
	A selectable page within a Window. Exposes widget factory methods.
]]

local Util = require(script.Parent.Parent.Util)
local Button = require(script.Parent.Button)
local Toggle = require(script.Parent.Toggle)
local Slider = require(script.Parent.Slider)
local Dropdown = require(script.Parent.Dropdown)
local Textbox = require(script.Parent.Textbox)
local Label = require(script.Parent.Label)

local Tab = {}
Tab.__index = Tab

function Tab.new(window: any, name: string): any
	local self = setmetatable({}, Tab)
	self.Window = window
	self.Theme = window.Theme
	self.Name = name

	local theme = window.Theme

	-- Tab button in the side bar.
	local button = Util.create("TextButton", {
		Name = name,
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = theme.Background,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = name,
		TextColor3 = theme.MutedText,
		Font = theme.Font,
		TextSize = theme.TextSize,
		BorderSizePixel = 0,
		Parent = window.TabBar,
	}) :: TextButton
	Util.corner(button, UDim.new(0, 6))

	-- Scrollable page for this tab's widgets.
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
	}) :: ScrollingFrame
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

--[[
	Visually mark the tab as active/inactive.
]]
function Tab:SetActive(active: boolean): ()
	local theme = self.Theme
	Util.tween(self.Button, {
		BackgroundTransparency = active and 0 or 1,
		TextColor3 = active and theme.Text or theme.MutedText,
	}, 0.12)
	if active then
		self.Button.BackgroundColor3 = theme.Accent
	end
end

function Tab:AddButton(config: any): any
	return Button.new(self, config)
end

function Tab:AddToggle(config: any): any
	return Toggle.new(self, config)
end

function Tab:AddSlider(config: any): any
	return Slider.new(self, config)
end

function Tab:AddDropdown(config: any): any
	return Dropdown.new(self, config)
end

function Tab:AddTextbox(config: any): any
	return Textbox.new(self, config)
end

function Tab:AddLabel(text: string): any
	return Label.new(self, text)
end

return Tab
