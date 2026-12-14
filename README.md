# DynamicTouchButton v1.1.0

A lightweight Luau module for Roblox that allows creating custom mobile buttons inside the default `TouchGui`.

## Features
- `setName` – Change button name dynamically
- `setImage` – Define or change the icon asset
- `setImageTransparency` – Control icon transparency
- `setBackgroundColor` – Customize button background color
- `setOrder` – Control layout order
- `setZIndex` – Control display order (`ZIndex`)
- `setAlign` – Alignment presets (`JumpAbove`, `JumpLeft`, `StickAbove`, `StickRight`, `Custom`)
- `setSize` – Adjust button size (1–100 scale relative to `JumpButton`)
- `setPosition` – Set button position (`UDim2`)
- `limitPosition` – Clamp `setPosition` inside the parent frame bounds
- `setEnabled` – Enable or disable individual buttons
- `oneClick` – Disable toggle mode (single press behavior)
- `setVibration` – Configure `PressHapticEffect` and `HoverHapticEffect`
- `Clicked` – Click / toggle event
- `InputBegan` – Isolated touch/input start detection
- `InputEnded` – Touch/input end detection
- `getInstance` – Direct access to the `ImageButton` instance
- `getPosition` / `getSize` / `isEnabled` – State getters
- `DynamicTouchButton.get` – Retrieve button by name
- `DynamicTouchButton.DynamicButtonsEnabled` – Globally enable/disable all dynamic buttons
- `DynamicTouchButton.jumpButtonActive` – Enable or disable the native `JumpButton`
- `Destroy` – Full cleanup and removal
- Automatic respawn handling and memory cleanup with `Janitor`

## Requirements

- `Janitor`
- `Signal`

## Installation
Recommended structure:
```lua
ReplicatedStorage
 └── TouchGuiButtons
     ├── Packages
     │   ├── Janitor.luau
     │   └── Signal.luau
     ├── DynamicTouchButton.luau
     └── Types.luau
```

## Usage

### Basic Example
```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DynamicTouchButton = require(ReplicatedStorage.TouchGuiButtons.DynamicTouchButton)

local sprintButton = DynamicTouchButton.new()
if sprintButton then
	sprintButton
		:setName("Sprint")
		:setImage(9760497816)
		:setSize(90)
		:setAlign("JumpAbove")
		:setBackgroundColor(Color3.fromRGB(126, 255, 100))
		:oneClick()
		:Clicked(function()
			print("Sprint triggered")
		end)
end
```
### Full Example
```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DynamicTouchButton = require(ReplicatedStorage.TouchGuiButtons.DynamicTouchButton)

local actionButton = DynamicTouchButton.new()
if actionButton then
	actionButton
		:setName("Action")
		:setImage(10173441836)
		:setImageTransparency(0.2)
		:setBackgroundColor(Color3.fromRGB(0, 170, 255))
		:setSize(85)
		:setAlign("JumpAbove")
		:setOrder(1)
		:setVibration(Enum.HapticEffectType.UIClick, Enum.HapticEffectType.UIHover)

	actionButton
		:Clicked(function(selected)
			print("Clicked. Toggle state:", selected)
		end)
		:InputBegan(function(input, selected)
			print("Input began:", input.UserInputType, selected)
		end)
		:InputEnded(function(input, selected)
			print("Input ended:", input.UserInputType, selected)
		end)

	-- Switch to one-click mode (no toggle)
	actionButton:oneClick()

	-- Enable / Disable individual button
	actionButton:setEnabled(false)
	task.wait(1)
	actionButton:setEnabled(true)

	-- Access UI instance directly
	local instance = actionButton:getInstance()
	print("Instance reference:", instance)

	-- Retrieve button from global registry
	local found = DynamicTouchButton.get("Action")
	if found then
		print("Found button in registry:", found.name)
	end

	-- Globally enable / disable all dynamic buttons
	DynamicTouchButton.DynamicButtonsEnabled(false)
	task.wait(1)
	DynamicTouchButton.DynamicButtonsEnabled(true)

	-- Destroy and cleanup
	task.delay(10, function()
		actionButton:Destroy()
	end)
end
```
## Events (Signal-Based)

All events are internally powered by `Signal`, allowing multiple listeners:

```lua
if actionButton then
	actionButton:Clicked(function(selected)
		print("Listener A:", selected)
	end)

	actionButton:Clicked(function(selected)
		print("Listener B:", selected)
	end)
end
```

## Example image

![Example with multiple buttons](images/Example2.png)

## Notes
DynamicTouchButton is designed to be:

- Simple for beginners
- Scalable for advanced projects
- Clean internally
- Performance-aware

If you find bugs or want to contribute, feel free to open an issue or submit a pull request.

## Rojo
To build the place from scratch, use:

```bash
rojo build -o "TouchGuiButtons.rbxlx"
```

Next, open `TouchGuiButtons.rbxlx` in Roblox Studio and start the Rojo server:

```bash
rojo serve
```

**Download the ready-to-use model:** 
[DynamicTouchButton.rbxm](./DynamicTouchButton.rbxm)
