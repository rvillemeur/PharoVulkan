"
The colour a sampler reads beyond the edge when its address mode is a border mode. This project clamps to the edge and never reads the border, but VkSamplerCreateInfo still carries the field, so floatTransparentBlack, zero in every channel, names the value written to it rather than leaving a bare zero.
"
Class {
	#name : 'VkBorderColor',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkBorderColor class >> floatCustomEXT [
	"VK_BORDER_COLOR_FLOAT_CUSTOM_EXT"

	^ 1000287003
]

{ #category : 'generated' }
VkBorderColor class >> floatOpaqueBlack [
	"VK_BORDER_COLOR_FLOAT_OPAQUE_BLACK"

	^ 2
]

{ #category : 'generated' }
VkBorderColor class >> floatOpaqueWhite [
	"VK_BORDER_COLOR_FLOAT_OPAQUE_WHITE"

	^ 4
]

{ #category : 'generated' }
VkBorderColor class >> floatTransparentBlack [
	"VK_BORDER_COLOR_FLOAT_TRANSPARENT_BLACK"

	^ 0
]

{ #category : 'generated' }
VkBorderColor class >> intCustomEXT [
	"VK_BORDER_COLOR_INT_CUSTOM_EXT"

	^ 1000287004
]

{ #category : 'generated' }
VkBorderColor class >> intOpaqueBlack [
	"VK_BORDER_COLOR_INT_OPAQUE_BLACK"

	^ 3
]

{ #category : 'generated' }
VkBorderColor class >> intOpaqueWhite [
	"VK_BORDER_COLOR_INT_OPAQUE_WHITE"

	^ 5
]

{ #category : 'generated' }
VkBorderColor class >> intTransparentBlack [
	"VK_BORDER_COLOR_INT_TRANSPARENT_BLACK"

	^ 1
]
