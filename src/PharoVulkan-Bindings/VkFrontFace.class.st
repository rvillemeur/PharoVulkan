"
Which winding of a triangle's vertices makes its front face. The vertex data of this project winds counterClockwise in framebuffer space, the convention Vulkan shares with OpenGL.
"
Class {
	#name : 'VkFrontFace',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkFrontFace class >> clockwise [
	"VK_FRONT_FACE_CLOCKWISE"

	^ 1
]

{ #category : 'generated' }
VkFrontFace class >> counterClockwise [
	"VK_FRONT_FACE_COUNTER_CLOCKWISE"

	^ 0
]
