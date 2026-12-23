"
Which triangle faces the driver discards before rasterization: frontBit those facing the viewer, backBit those facing away. none discards no face, so both windings are rasterized. nameForFlags: names that empty word, because culling nothing is a mode in Vulkan rather than an absence.
"
Class {
	#name : 'VkCullMode',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkCullMode class >> backBit [
	"VK_CULL_MODE_BACK_BIT"

	^ 2
]

{ #category : 'generated' }
VkCullMode class >> frontAndBack [
	"VK_CULL_MODE_FRONT_AND_BACK"

	^ 3
]

{ #category : 'generated' }
VkCullMode class >> frontBit [
	"VK_CULL_MODE_FRONT_BIT"

	^ 1
]

{ #category : 'decoding' }
VkCullMode class >> nameForNoBits [
	"Culling nothing is a mode of its own in Vulkan rather than an absence of bits, so the word
	 of no bits is named here. The inherited decoder would answer nothing at all for it, which
	 reads as a missing value."

	^ 'none'
]

{ #category : 'generated' }
VkCullMode class >> none [
	"VK_CULL_MODE_NONE"

	^ 0
]
