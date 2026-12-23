"
How the driver arranges the texels of an image in memory. The host cannot read optimal directly; a readback therefore copies the image into a buffer rather than mapping its memory.
"
Class {
	#name : 'VkImageTiling',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkImageTiling class >> drmFormatModifierEXT [
	"VK_IMAGE_TILING_DRM_FORMAT_MODIFIER_EXT"

	^ 1000158000
]

{ #category : 'generated' }
VkImageTiling class >> linear [
	"VK_IMAGE_TILING_LINEAR"

	^ 1
]

{ #category : 'generated' }
VkImageTiling class >> optimal [
	"VK_IMAGE_TILING_OPTIMAL"

	^ 0
]
