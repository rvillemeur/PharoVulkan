"
How a depth or stencil test compares the incoming value with the stored one.

This project tests with less: a fragment passes when its depth is smaller than the one already stored. Vulkan's clip space puts the near plane at depth 0 and the far plane at depth 1, the opposite of OpenGL's -1 to 1 range, which is why smaller means nearer here and the depth buffer is cleared to 1.
"
Class {
	#name : 'VkCompareOp',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkCompareOp class >> always [
	"VK_COMPARE_OP_ALWAYS"

	^ 7
]

{ #category : 'generated' }
VkCompareOp class >> equal [
	"VK_COMPARE_OP_EQUAL"

	^ 2
]

{ #category : 'generated' }
VkCompareOp class >> greater [
	"VK_COMPARE_OP_GREATER"

	^ 4
]

{ #category : 'generated' }
VkCompareOp class >> greaterOrEqual [
	"VK_COMPARE_OP_GREATER_OR_EQUAL"

	^ 6
]

{ #category : 'generated' }
VkCompareOp class >> less [
	"VK_COMPARE_OP_LESS"

	^ 1
]

{ #category : 'generated' }
VkCompareOp class >> lessOrEqual [
	"VK_COMPARE_OP_LESS_OR_EQUAL"

	^ 3
]

{ #category : 'generated' }
VkCompareOp class >> never [
	"VK_COMPARE_OP_NEVER"

	^ 0
]

{ #category : 'generated' }
VkCompareOp class >> notEqual [
	"VK_COMPARE_OP_NOT_EQUAL"

	^ 5
]
