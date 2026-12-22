"
How a depth or stencil test compares the incoming value with the stored one, one constant per operation. Only the operation this project tests with is named — less, which keeps the nearer fragment — because VkValueConstants answers nil for a value no constant here carries, so a view shows the raw number rather than a wrong name.

Vulkan's clip space puts the near plane at depth 0 and the far plane at depth 1, the opposite of OpenGL's -1 to 1 range, which is why nearer means smaller here and the depth buffer is cleared to 1.
"
Class {
	#name : 'VkCompareOp',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'reflecting' }
VkCompareOp class >> constantProtocol [

	^ 'constants'
]

{ #category : 'constants' }
VkCompareOp class >> less [
	"VK_COMPARE_OP_LESS — a fragment passes the depth test when its depth is smaller than the
	 one already stored. Vulkan's clip space puts the near plane at depth 0 and the far plane at
	 depth 1, so smaller means nearer and the buffer is cleared to 1."

	^ 1
]
