# DynamicTouchButton v1.1.4

A lightweight Luau module for Roblox that allows creating custom mobile buttons inside the default `TouchGui`.

## What's New in v1.1.4
- **Image & Shading Controls**: Added `setImageSize`, `autoImageColor`, and `imageShadingSmoothness` (`0–1` clamp) for dynamic icon scaling and press/toggle shading.
- **Button Color Modes & Auto-Color**: Added `buttonColorMode` (`"background"` / `"border"`), `setActivationColor`, and `autoButtonColor` (automatic proportional color darkening when no custom activation color is set).
- **Description Labels**: Added `setDescription`, `setAlignDescription`, `setFontDescription`, and `setDescriptionColor` with automatic text scaling and alignment.
- **Native Analog & Movement Mode Sync**: Added `DynamicTouchButton.analogStickEnabled` with `DescendantAdded` locking across `DynamicThumbstickFrame`, `ThumbstickFrame`, and `ClassicThumbstickFrame`, synced with the active touch movement mode.
- **Global Controls & Registry**: Added `DynamicTouchButton.setAllEnabled` and `DynamicTouchButton.getButtons`, plus the `Credits` module (`require(script.Credits)`).

## Features
- `setName` – Change button name dynamically
- `setDescription` / `setAlignDescription` / `setFontDescription` / `setDescriptionColor` – Configure dynamic text labels inside buttons
- `setImage` – Define or change the icon asset
- `setImageSize` – Adjust icon size (`UDim2` or scale `number`)
- `autoImageColor` – Automatically invert/contrast icon color on state change
- `imageShadingSmoothness` – Control shading intensity (`0` to `1`) on active/held states
- `setImageTransparency` – Control icon transparency
- `setBackgroundColor` – Customize button background color
- `buttonColorMode` – Switch between `"background"` and `"border"` modes
- `setActivationColor` – Set a custom active/selected color
- `autoButtonColor` – Automatically derive a darker shade from `BackgroundColor` when no `SelectedColor` is set
- `setOrder` – Control layout order
- `setZIndex` – Control display order (`ZIndex`)
- `setAlignButton` – Alignment presets (`JumpAbove`, `JumpLeft`, `StickAbove`, `StickRight`, `Custom`)
- `setSize` – Adjust button size (`1–100` scale relative to `JumpButton`)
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
- `DynamicTouchButton.getButtons` – Retrieve all registered `DynamicTouchButton` instances
- `DynamicTouchButton.DynamicButtonsEnabled` – Globally enable/disable all dynamic buttons
- `DynamicTouchButton.jumpButtonActive` – Enable or disable the native `JumpButton`
- `DynamicTouchButton.analogStickEnabled` – Enable or disable native analog stick frames synced with movement mode
- `DynamicTouchButton.setAllEnabled` – Globally toggle dynamic buttons, alignment frames, jump button, and analog stick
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
     ├── Credits.luau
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
		:setDescription("Run")
		:setImage(9760497816)
		:setImageSize(0.65)
		:setSize(90)
		:setAlignButton("JumpAbove")
		:setBackgroundColor(Color3.fromRGB(126, 255, 100))
		:autoButtonColor(true)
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
		:setDescription("Use")
		:setAlignDescription(Enum.TextYAlignment.Bottom)
		:setFontDescription(Enum.Font.RobotoBold)
		:setDescriptionColor(Color3.new(1, 1, 1))
		:setImage(10173441836)
		:setImageSize(0.7)
		:setImageTransparency(0.2)
		:autoImageColor(true)
		:imageShadingSmoothness(0.15)
		:setBackgroundColor(Color3.fromRGB(0, 170, 255))
		:buttonColorMode("background")
		:autoButtonColor(true)
		:setSize(85)
		:setAlignButton("JumpAbove")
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

	-- List all registered buttons
	print("Total buttons:", #DynamicTouchButton.getButtons())

	-- Native controls & global toggle
	DynamicTouchButton.analogStickEnabled(false)
	DynamicTouchButton.jumpButtonActive(false)
	task.wait(1)
	DynamicTouchButton.setAllEnabled(true)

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

![Example with multiple buttons](images/example1.png)
![Example with multiple buttons](images/example2.png)
![Example with multiple buttons](images/example3.png)
![Example with multiple buttons](images/example4.png)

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

**Download the ready-to-use package:** 
[DynamicTouchButton.rbxm](./DynamicTouchButton.rbxm)
