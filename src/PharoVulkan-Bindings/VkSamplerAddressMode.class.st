"
What a sampler reads for a coordinate outside 0..1. repeat tiles the texture. clampToEdge reads the edge texel; a face of the letter F maps to exactly 0..1, so clamping keeps a linear filter at the border from blending in the opposite edge.
"
Class {
	#name : 'VkSamplerAddressMode',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkSamplerAddressMode class >> clampToBorder [
	"VK_SAMPLER_ADDRESS_MODE_CLAMP_TO_BORDER"

	^ 3
]

{ #category : 'generated' }
VkSamplerAddressMode class >> clampToEdge [
	"VK_SAMPLER_ADDRESS_MODE_CLAMP_TO_EDGE"

	^ 2
]

{ #category : 'generated' }
VkSamplerAddressMode class >> mirrorClampToEdge [
	"VK_SAMPLER_ADDRESS_MODE_MIRROR_CLAMP_TO_EDGE"

	^ 4
]

{ #category : 'generated' }
VkSamplerAddressMode class >> mirroredRepeat [
	"VK_SAMPLER_ADDRESS_MODE_MIRRORED_REPEAT"

	^ 1
]

{ #category : 'generated' }
VkSamplerAddressMode class >> repeat [
	"VK_SAMPLER_ADDRESS_MODE_REPEAT"

	^ 0
]
