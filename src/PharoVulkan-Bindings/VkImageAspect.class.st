"
The aspect of an image a copy, a view or a barrier names, VkImageAspectFlagBits: colorBit for a colour image, depthBit and stencilBit for the two halves of a depth-stencil one. VkRenderConfig class >> imageAspectColorBit delegates here, so the value has one home.
"
Class {
	#name : 'VkImageAspect',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkImageAspect class >> colorBit [
	"VK_IMAGE_ASPECT_COLOR_BIT"

	^ 1
]

{ #category : 'generated' }
VkImageAspect class >> depthBit [
	"VK_IMAGE_ASPECT_DEPTH_BIT"

	^ 2
]

{ #category : 'generated' }
VkImageAspect class >> memoryPlane0BitEXT [
	"VK_IMAGE_ASPECT_MEMORY_PLANE_0_BIT_EXT"

	^ 128
]

{ #category : 'generated' }
VkImageAspect class >> memoryPlane1BitEXT [
	"VK_IMAGE_ASPECT_MEMORY_PLANE_1_BIT_EXT"

	^ 256
]

{ #category : 'generated' }
VkImageAspect class >> memoryPlane2BitEXT [
	"VK_IMAGE_ASPECT_MEMORY_PLANE_2_BIT_EXT"

	^ 512
]

{ #category : 'generated' }
VkImageAspect class >> memoryPlane3BitEXT [
	"VK_IMAGE_ASPECT_MEMORY_PLANE_3_BIT_EXT"

	^ 1024
]

{ #category : 'generated' }
VkImageAspect class >> metadataBit [
	"VK_IMAGE_ASPECT_METADATA_BIT"

	^ 8
]

{ #category : 'generated' }
VkImageAspect class >> none [
	"VK_IMAGE_ASPECT_NONE"

	^ 0
]

{ #category : 'generated' }
VkImageAspect class >> plane0Bit [
	"VK_IMAGE_ASPECT_PLANE_0_BIT"

	^ 16
]

{ #category : 'generated' }
VkImageAspect class >> plane1Bit [
	"VK_IMAGE_ASPECT_PLANE_1_BIT"

	^ 32
]

{ #category : 'generated' }
VkImageAspect class >> plane2Bit [
	"VK_IMAGE_ASPECT_PLANE_2_BIT"

	^ 64
]

{ #category : 'generated' }
VkImageAspect class >> stencilBit [
	"VK_IMAGE_ASPECT_STENCIL_BIT"

	^ 4
]
