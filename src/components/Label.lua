--!strict
--[[
	Label
	A simple, non-interactive text display.
]]

local Util = require(script.Parent.Parent.Util)

local Label = {}
Label.__index = Label

function Label.new(tab: any, text: string): any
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
	}) :: TextLabel

	self.Instance = frame
	return self
end

--[[
	Update the label text.
]]
function Label:SetText(text: string): ()
	self.Instance.Text = text
end

return Label
