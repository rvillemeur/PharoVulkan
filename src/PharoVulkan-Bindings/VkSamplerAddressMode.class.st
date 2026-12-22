"
Named constants for VkSamplerAddressMode, what a sampler reads for a coordinate outside 0..1. Key methods: repeat (VK_SAMPLER_ADDRESS_MODE_REPEAT = 0), which tiles the texture, and clampToEdge (VK_SAMPLER_ADDRESS_MODE_CLAMP_TO_EDGE = 2), which reads the edge texel; a face of the letter F maps to exactly 0..1, so clamping keeps a linear filter at the border from blending in the opposite edge. A VkValueConstants subclass, so the inherited nameForValue: names the mode for the Sampler tab.
"
Class {
	#name : 'VkSamplerAddressMode',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'constants' }
VkSamplerAddressMode class >> clampToEdge [
	"VK_SAMPLER_ADDRESS_MODE_CLAMP_TO_EDGE — a coordinate past an edge reads the edge texel."

	^ 2
]

{ #category : 'reflecting' }
VkSamplerAddressMode class >> constantProtocol [

	^ 'constants'
]

{ #category : 'constants' }
VkSamplerAddressMode class >> repeat [
	"VK_SAMPLER_ADDRESS_MODE_REPEAT — the texture tiles."

	^ 0
]
