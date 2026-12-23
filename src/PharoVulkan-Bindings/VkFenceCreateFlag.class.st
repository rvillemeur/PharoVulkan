"
How a fence is created, VkFenceCreateFlagBits. A fence created with signaledBit is already signalled, so the first wait on it returns at once. A frame loop that waits before it submits needs this on the fence it starts with, which is what VkFenceWrapper class >> createSignaledDevice: asks for.
"
Class {
	#name : 'VkFenceCreateFlag',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkFenceCreateFlag class >> signaledBit [
	"VK_FENCE_CREATE_SIGNALED_BIT"

	^ 1
]
