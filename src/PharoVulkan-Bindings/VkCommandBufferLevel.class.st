"
The two levels of a command buffer. A primary buffer is submitted to a queue; a secondary buffer is recorded into a primary one. This project allocates primary buffers only, and VkCommandPool class >> allocationLevel names the choice.
"
Class {
	#name : 'VkCommandBufferLevel',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkCommandBufferLevel class >> primary [
	"VK_COMMAND_BUFFER_LEVEL_PRIMARY"

	^ 0
]

{ #category : 'generated' }
VkCommandBufferLevel class >> secondary [
	"VK_COMMAND_BUFFER_LEVEL_SECONDARY"

	^ 1
]
