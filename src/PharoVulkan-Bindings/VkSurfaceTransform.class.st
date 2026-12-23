"
How a surface's contents are rotated or mirrored before they are presented, VkSurfaceTransformFlagBitsKHR. The driver reports which transforms a surface supports and which one it is currently in; this project asks for identityBit.
"
Class {
	#name : 'VkSurfaceTransform',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkSurfaceTransform class >> horizontalMirrorBit [
	"VK_SURFACE_TRANSFORM_HORIZONTAL_MIRROR_BIT_KHR"

	^ 16
]

{ #category : 'generated' }
VkSurfaceTransform class >> horizontalMirrorRotate180Bit [
	"VK_SURFACE_TRANSFORM_HORIZONTAL_MIRROR_ROTATE_180_BIT_KHR"

	^ 64
]

{ #category : 'generated' }
VkSurfaceTransform class >> horizontalMirrorRotate270Bit [
	"VK_SURFACE_TRANSFORM_HORIZONTAL_MIRROR_ROTATE_270_BIT_KHR"

	^ 128
]

{ #category : 'generated' }
VkSurfaceTransform class >> horizontalMirrorRotate90Bit [
	"VK_SURFACE_TRANSFORM_HORIZONTAL_MIRROR_ROTATE_90_BIT_KHR"

	^ 32
]

{ #category : 'generated' }
VkSurfaceTransform class >> identityBit [
	"VK_SURFACE_TRANSFORM_IDENTITY_BIT_KHR"

	^ 1
]

{ #category : 'generated' }
VkSurfaceTransform class >> inheritBit [
	"VK_SURFACE_TRANSFORM_INHERIT_BIT_KHR"

	^ 256
]

{ #category : 'generated' }
VkSurfaceTransform class >> rotate180Bit [
	"VK_SURFACE_TRANSFORM_ROTATE_180_BIT_KHR"

	^ 4
]

{ #category : 'generated' }
VkSurfaceTransform class >> rotate270Bit [
	"VK_SURFACE_TRANSFORM_ROTATE_270_BIT_KHR"

	^ 8
]

{ #category : 'generated' }
VkSurfaceTransform class >> rotate90Bit [
	"VK_SURFACE_TRANSFORM_ROTATE_90_BIT_KHR"

	^ 2
]
