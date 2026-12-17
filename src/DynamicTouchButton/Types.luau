--!strict

export type VibrationConfig = {
	PressHapticEffect: Enum.HapticEffectType?,
	HoverHapticEffect: Enum.HapticEffectType?,
}

export type AlignmentType = "JumpAbove" | "JumpLeft" | "StickAbove" | "StickRight" | "Custom"

export type ColorModes = "Background" | "Border"

export type DynamicTouchButton = {
	setName: (self: DynamicTouchButton, Name: string) -> DynamicTouchButton,
	setDescription: (self: DynamicTouchButton, text: string) -> DynamicTouchButton,
	setAlignDescription: (self: DynamicTouchButton, align: Enum.TextYAlignment) -> DynamicTouchButton,
	setFontDescription: (self: DynamicTouchButton, font: Enum.Font) -> DynamicTouchButton,
	setDescriptionColor: (self: DynamicTouchButton, color: Color3) -> DynamicTouchButton,
	setImage: (self: DynamicTouchButton, imageID: number) -> DynamicTouchButton,
	setImageSize: (self: DynamicTouchButton, size: UDim2 | number) -> DynamicTouchButton,
	autoImageColor: (self: DynamicTouchButton, enabled: boolean) -> DynamicTouchButton,
	autoButtonColor: (self: DynamicTouchButton, enabled: boolean) -> DynamicTouchButton,
	imageShadingSmoothness: (self: DynamicTouchButton, smoothness: number) -> DynamicTouchButton,
	setImageTransparency: (self: DynamicTouchButton, transparency: number) -> DynamicTouchButton,
	setBackgroundColor: (self: DynamicTouchButton, Color: Color3) -> DynamicTouchButton,
	buttonColorMode: (self: DynamicTouchButton, mode: ColorModes) -> DynamicTouchButton,
	setActivationColor: (self: DynamicTouchButton, color: Color3) -> DynamicTouchButton,
	setOrder: (self: DynamicTouchButton, order: number) -> DynamicTouchButton,
	setZIndex: (self: DynamicTouchButton, zIndex: number) -> DynamicTouchButton,
	setAlignButton: (self: DynamicTouchButton, align: AlignmentType) -> DynamicTouchButton,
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

return {}