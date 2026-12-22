"
Named constants for VkBorderColor, the colour a sampler reads beyond the edge when its address mode is a border mode. This project clamps to the edge and never reads the border, but VkSamplerCreateInfo still carries the field, so floatTransparentBlack (VK_BORDER_COLOR_FLOAT_TRANSPARENT_BLACK = 0) names the value written to it rather than leaving a bare zero.
"
Class {
	#name : 'VkBorderColor',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'reflecting' }
VkBorderColor class >> constantProtocol [

	^ 'constants'
]

{ #category : 'constants' }
VkBorderColor class >> floatTransparentBlack [
	"VK_BORDER_COLOR_FLOAT_TRANSPARENT_BLACK — zero in every channel."

	^ 0
]
