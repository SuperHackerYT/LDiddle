--!strict
--[[
	Dropdown
	A selector that expands to show a list of options.
]]

local Util = require(script.Parent.Parent.Util)

local Dropdown = {}
Dropdown.__index = Dropdown

export type DropdownConfig = {
	Text: string?,
	Options: { string }?,
	Default: string?,
	Callback: ((value: string) -> ())?,
}

local ROW_HEIGHT = 28

function Dropdown.new(tab: any, config: DropdownConfig): any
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
	}) :: Frame
	Util.corner(frame, UDim.new(0, 6))
	Util.stroke(frame, theme.Stroke, 1)

	local header = Util.create("TextButton", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Parent = frame,
	}) :: TextButton

	local label = Util.create("TextLabel", {
		Size = UDim2.new(1, -40, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = (config.Text or "Dropdown") .. ": " .. (self.Value or "None"),
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Parent = header,
	}) :: TextLabel

	local arrow = Util.create("TextLabel", {
		Size = UDim2.fromOffset(24, 34),
		Position = UDim2.new(1, -28, 0, 0),
		BackgroundTransparency = 1,
		Text = "v",
		TextColor3 = theme.MutedText,
		Font = theme.Font,
		TextSize = theme.TextSize,
		Parent = header,
	}) :: TextLabel

	local listContainer = Util.create("Frame", {
		Name = "List",
		Size = UDim2.new(1, -16, 0, 0),
		Position = UDim2.fromOffset(8, 36),
		BackgroundTransparency = 1,
		Parent = frame,
	}) :: Frame
	Util.listLayout(listContainer, 2)

	local baseText = config.Text or "Dropdown"

	local function select(option: string)
		self.Value = option
		label.Text = baseText .. ": " .. option
		if callback then
			task.spawn(callback, option)
		end
	end

	for _, option in options do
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
		}) :: TextButton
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

--[[
	Expand or collapse the option list. Pass an explicit state or toggle.
]]
function Dropdown:Toggle(state: boolean?): ()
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

--[[
	Return the currently selected option.
]]
function Dropdown:Get(): string?
	return self.Value
end

return Dropdown
