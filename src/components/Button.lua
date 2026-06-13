--!strict
--[[
	Button
	A clickable widget that fires a callback.
]]

local Util = require(script.Parent.Parent.Util)

local Button = {}
Button.__index = Button

export type ButtonConfig = {
	Text: string?,
	Callback: (() -> ())?,
}

function Button.new(tab: any, config: ButtonConfig): any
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
	}) :: TextButton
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

--[[
	Update the button label.
]]
function Button:SetText(text: string): ()
	self.Instance.Text = text
end

return Button
