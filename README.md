# Ldiddle

A lightweight, modular UI library for Roblox, written from scratch in Luau.

Ldiddle gives you a draggable window with a tabbed sidebar and a set of themeable
widgets (buttons, toggles, sliders, dropdowns, textboxes and labels). It has no
external dependencies and is type-checked with `--!strict`.

## Features

- Draggable window with a title bar and toggle key
- Tabbed navigation with a scrollable sidebar
- Widgets: Button, Toggle, Slider, Dropdown, Textbox, Label
- Built-in themes (`Dark`, `Light`, `Midnight`) plus custom theme overrides
- Smooth tween animations and a tiny utility layer for building your own widgets
- Fully typed Luau with strict mode enabled

## Project structure

```
src/
  init.lua            -- main entry point (the Ldiddle module)
  Theme.lua           -- theme presets and helpers
  Util.lua            -- instance / tween helpers
  components/
    Window.lua        -- root container + tab management
    Tab.lua           -- page + widget factory methods
    Button.lua
    Toggle.lua
    Slider.lua
    Dropdown.lua
    Textbox.lua
    Label.lua
examples/
  demo.client.lua     -- end-to-end usage example
default.project.json  -- Rojo project mapping
```

## Installation

### Option A — loadstring (single file)

Use the prebuilt standalone bundle at [`dist/Ldiddle.lua`](dist/Ldiddle.lua).
Host that file anywhere it can be fetched over HTTP (raw GitLab URL, a CDN,
a GitHub raw URL, etc.) and load it at runtime:

```lua
local Ldiddle = loadstring(game:HttpGet("https://raw.githubusercontent.com/example123"))()

local window = Ldiddle.CreateWindow({ Title = "My Hub" })
local tab = window:AddTab("Main")
tab:AddButton({ Text = "Click", Callback = function() print("hi") end })
```

The bundle inlines every module and `return`s the `Ldiddle` table, so the
trailing `()` gives you the library directly. It also auto-detects an executor
`gethui()` and falls back to `PlayerGui`/`CoreGui` for parenting the UI.

> The raw GitLab URL for this repo's bundle looks like:
> `https://gitlab.com/elviathan-group/ldiddle/-/raw/main/dist/Ldiddle.lua`

### Option B — Rojo (source modules)

Ldiddle is also structured for [Rojo](https://rojo.space/). With Rojo installed:

```sh
rojo build -o Ldiddle.rbxlx
```

This maps `src/` to `ReplicatedStorage.Ldiddle` and the demo to
`StarterPlayerScripts`. You can also copy `src/` into a single ModuleScript named
`Ldiddle` and require it directly.

## Usage

```lua
local Ldiddle = require(ReplicatedStorage.Ldiddle)

Ldiddle.SetTheme("Midnight") -- or pass a custom { Accent = ... } table

local window = Ldiddle.CreateWindow({
    Title = "My Hub",
    ToggleKey = Enum.KeyCode.RightShift,
})

local tab = window:AddTab("Main")

tab:AddButton({ Text = "Click me", Callback = function()
    print("clicked")
end })

tab:AddToggle({ Text = "Enable", Default = false, Callback = function(on)
    print("toggled", on)
end })

tab:AddSlider({ Text = "Speed", Min = 0, Max = 100, Default = 50, Callback = function(v)
    print("slider", v)
end })

tab:AddDropdown({ Text = "Mode", Options = { "A", "B", "C" }, Callback = print })

tab:AddTextbox({ Text = "Name", Placeholder = "Type...", Callback = print })

tab:AddLabel("Some info text")
```

See [`examples/demo.client.lua`](examples/demo.client.lua) for a complete script.

## API overview

| Method | Description |
| --- | --- |
| `Ldiddle.CreateWindow(config)` | Create and mount a window |
| `Ldiddle.SetTheme(name or table)` | Switch the active theme |
| `window:AddTab(name)` | Add a tab, returns a Tab |
| `window:Destroy()` | Remove the window |
| `tab:AddButton/AddToggle/AddSlider/AddDropdown/AddTextbox/AddLabel` | Add widgets |

Most widgets expose `:Set(...)` / `:Get()` so you can drive them from code.

## License

[MIT](LICENSE)
