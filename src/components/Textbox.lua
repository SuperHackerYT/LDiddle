--!strict
--[[
	Textbox
	A single-line text input field.
]]

local Util = require(script.Parent.Parent.Util)

local Textbox = {}
Textbox.__index = Textbox

export type TextboxConfig = {
	Text: string?,
	Placeholder: string?,
	Default: string?,
	ClearOnFocus: boolean?,
	Callback: ((value: string) -> ())?,
}

function Textbox.new(tab: any, config: TextboxConfig): any
	local self = setmetatable({}, Textbox)
	local theme = tab.Theme
	local callback = config.Callback

	local frame = Util.create("Frame", {
		Name = "Textbox",
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = theme.Secondary,
		BorderSizePixel = 0,
		Parent = tab.Page,
	}) :: Frame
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
	}) :: TextBox
	Util.corner(box, UDim.new(0, 4))
	Util.create("UIPadding", {
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
		Parent = box,
	})

	box.Focused:Connect(function()
		Util.tween(frame, { BackgroundColor3 = theme.Stroke }, 0.12)
	end)
	box.FocusLost:Connect(function(enterPressed)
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

--[[
	Set the textbox content programmatically.
]]
function Textbox:Set(text: string): ()
	self._box.Text = text
	self.Value = text
end

--[[
	Return the current text.
]]
function Textbox:Get(): string
	return self._box.Text
end

return Textbox
