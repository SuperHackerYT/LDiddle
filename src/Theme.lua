--!strict
--[[
	Theme
	Centralised colour and styling definitions for Ldiddle.
]]

local Theme = {}

export type Theme = {
	Background: Color3,
	Secondary: Color3,
	Accent: Color3,
	Text: Color3,
	MutedText: Color3,
	Stroke: Color3,
	CornerRadius: UDim,
	Font: Enum.Font,
	TextSize: number,
}

export type ThemeName = "Dark" | "Light" | "Midnight"

local Dark: Theme = {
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

local Light: Theme = {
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

local Midnight: Theme = {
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

local presets: { [string]: Theme } = {
	Dark = Dark,
	Light = Light,
	Midnight = Midnight,
}

Theme.Default = Dark

--[[
	Return a named preset, falling back to the default theme.
]]
function Theme.Get(name: string): Theme
	return presets[name] or Theme.Default
end

--[[
	Shallow-merge an override table onto a base theme, returning a new theme.
]]
function Theme.Merge(base: Theme, override: { [string]: any }): Theme
	local result: { [string]: any } = {}
	for key, value in base :: any do
		result[key] = value
	end
	for key, value in override do
		result[key] = value
	end
	return result :: any
end

return Theme
