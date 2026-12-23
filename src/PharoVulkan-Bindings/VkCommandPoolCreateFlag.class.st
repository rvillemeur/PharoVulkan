"
How a command pool behaves, VkCommandPoolCreateFlagBits.

resetCommandBufferBit is the one every pool here asks for: it lets one command buffer be reset on its own, with vkResetCommandBuffer or by beginning it again. Without it a buffer can only be recycled by resetting the whole pool.
"
Class {
	#name : 'VkCommandPoolCreateFlag',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkCommandPoolCreateFlag class >> protectedBit [
	"VK_COMMAND_POOL_CREATE_PROTECTED_BIT"

	^ 4
]

{ #category : 'generated' }
VkCommandPoolCreateFlag class >> resetCommandBufferBit [
	"VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT"

	^ 2
]

{ #category : 'generated' }
VkCommandPoolCreateFlag class >> transientBit [
	"VK_COMMAND_POOL_CREATE_TRANSIENT_BIT"

	^ 1
]
