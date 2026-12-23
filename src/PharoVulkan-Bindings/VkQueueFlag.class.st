"
What a queue family can do, VkQueueFlagBits, read off its flags word: graphicsBit, computeBit, transferBit and sparseBindingBit among others.
"
Class {
	#name : 'VkQueueFlag',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkQueueFlag class >> computeBit [
	"VK_QUEUE_COMPUTE_BIT"

	^ 2
]

{ #category : 'generated' }
VkQueueFlag class >> dataGraphBitARM [
	"VK_QUEUE_DATA_GRAPH_BIT_ARM"

	^ 1024
]

{ #category : 'generated' }
VkQueueFlag class >> graphicsBit [
	"VK_QUEUE_GRAPHICS_BIT"

	^ 1
]

{ #category : 'generated' }
VkQueueFlag class >> opticalFlowBitNV [
	"VK_QUEUE_OPTICAL_FLOW_BIT_NV"

	^ 256
]

{ #category : 'generated' }
VkQueueFlag class >> protectedBit [
	"VK_QUEUE_PROTECTED_BIT"

	^ 16
]

{ #category : 'generated' }
VkQueueFlag class >> sparseBindingBit [
	"VK_QUEUE_SPARSE_BINDING_BIT"

	^ 8
]

{ #category : 'generated' }
VkQueueFlag class >> transferBit [
	"VK_QUEUE_TRANSFER_BIT"

	^ 4
]

{ #category : 'generated' }
VkQueueFlag class >> videoDecodeBitKHR [
	"VK_QUEUE_VIDEO_DECODE_BIT_KHR"

	^ 32
]

{ #category : 'generated' }
VkQueueFlag class >> videoEncodeBitKHR [
	"VK_QUEUE_VIDEO_ENCODE_BIT_KHR"

	^ 64
]
