--!strict

export type VibrationConfig = {
	PressHapticEffect: Enum.HapticEffectType?,
	HoverHapticEffect: Enum.HapticEffectType?,
}

export type AlignmentType = "JumpAbove" | "JumpLeft" | "StickAbove" | "StickRight" | "Custom"

export type DynamicTouchButtonConfig = {
	name: string?,
	imageID: number?,
	size: number?,
	position: UDim2?,
	ZIndex: number?,
	ImageTransparency: number?,
	BackgroundColor: Color3?,
	order: number?,
	alignment: AlignmentType?,
	Vibration: VibrationConfig?,
}

export type DynamicTouchButton = {
	setName: (self: DynamicTouchButton, Name: string) -> DynamicTouchButton,
	setImage: (self: DynamicTouchButton, imageID: number) -> DynamicTouchButton,
	setImageTransparency: (self: DynamicTouchButton, transparency: number) -> DynamicTouchButton,
	setBackgroundColor: (self: DynamicTouchButton, Color: Color3) -> DynamicTouchButton,
	setOrder: (self: DynamicTouchButton, order: number) -> DynamicTouchButton,
	setZIndex: (self: DynamicTouchButton, zIndex: number) -> DynamicTouchButton,
	setAlign: (self: DynamicTouchButton, align: AlignmentType) -> DynamicTouchButton,
	setSize: (self: DynamicTouchButton, size: number) -> DynamicTouchButton,
	setPosition: (self: DynamicTouchButton, position: UDim2) -> DynamicTouchButton,
	limitPosition: (self: DynamicTouchButton, enabled: boolean) -> DynamicTouchButton,
	setEnabled: (self: DynamicTouchButton, enabled: boolean) -> DynamicTouchButton,
	setVibration: (
		self: DynamicTouchButton,
		PressHapticEffect: Enum.HapticEffectType?,
		HoverHapticEffect: Enum.HapticEffectType?
	) -> DynamicTouchButton,

	getInstance: (self: DynamicTouchButton) -> ImageButton,
	getPosition: (self: DynamicTouchButton) -> UDim2,
	getSize: (self: DynamicTouchButton) -> number,

	isEnabled: (self: DynamicTouchButton) -> boolean,

	Clicked: (self: DynamicTouchButton, func: (selected: boolean?) -> ()) -> DynamicTouchButton,
	InputBegan: (self: DynamicTouchButton, func: (input: InputObject, selected: boolean?) -> ()) -> DynamicTouchButton,
	InputEnded: (self: DynamicTouchButton, func: (input: InputObject, selected: boolean?) -> ()) -> DynamicTouchButton,

	oneClick: (self: DynamicTouchButton) -> DynamicTouchButton,

	Destroy: (self: DynamicTouchButton) -> (),
}

local RunService = game:GetService("RunService")

if not RunService:IsStudio() then
	print("📱 Running DynamicTouchButton v1.1.0 by @lucasrtt132.")
end

return {
	background = {
		selected = "rbxassetid://14112658774",
		deselected = "rbxassetid://6256840888",
	},
}
