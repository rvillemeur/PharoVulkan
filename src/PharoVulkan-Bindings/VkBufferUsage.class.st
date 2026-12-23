"
The usage bits a buffer is created with, VkBufferUsageFlagBits. VkBuffer class >> storageBufferUsage predates this class and answers the same value as storageBufferBit.
"
Class {
	#name : 'VkBufferUsage',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkBufferUsage class >> accelerationStructureBuildInputReadOnlyBitKHR [
	"VK_BUFFER_USAGE_ACCELERATION_STRUCTURE_BUILD_INPUT_READ_ONLY_BIT_KHR"

	^ 524288
]

{ #category : 'generated' }
VkBufferUsage class >> accelerationStructureStorageBitKHR [
	"VK_BUFFER_USAGE_ACCELERATION_STRUCTURE_STORAGE_BIT_KHR"

	^ 1048576
]

{ #category : 'generated' }
VkBufferUsage class >> conditionalRenderingBitEXT [
	"VK_BUFFER_USAGE_CONDITIONAL_RENDERING_BIT_EXT"

	^ 512
]

{ #category : 'generated' }
VkBufferUsage class >> descriptorHeapBitEXT [
	"VK_BUFFER_USAGE_DESCRIPTOR_HEAP_BIT_EXT"

	^ 268435456
]

{ #category : 'generated' }
VkBufferUsage class >> executionGraphScratchBitAMDX [
	"VK_BUFFER_USAGE_EXECUTION_GRAPH_SCRATCH_BIT_AMDX"

	^ 33554432
]

{ #category : 'generated' }
VkBufferUsage class >> indexBufferBit [
	"VK_BUFFER_USAGE_INDEX_BUFFER_BIT"

	^ 64
]

{ #category : 'generated' }
VkBufferUsage class >> indirectBufferBit [
	"VK_BUFFER_USAGE_INDIRECT_BUFFER_BIT"

	^ 256
]

{ #category : 'generated' }
VkBufferUsage class >> micromapBuildInputReadOnlyBitEXT [
	"VK_BUFFER_USAGE_MICROMAP_BUILD_INPUT_READ_ONLY_BIT_EXT"

	^ 8388608
]

{ #category : 'generated' }
VkBufferUsage class >> micromapStorageBitEXT [
	"VK_BUFFER_USAGE_MICROMAP_STORAGE_BIT_EXT"

	^ 16777216
]

{ #category : 'generated' }
VkBufferUsage class >> pushDescriptorsDescriptorBufferBitEXT [
	"VK_BUFFER_USAGE_PUSH_DESCRIPTORS_DESCRIPTOR_BUFFER_BIT_EXT"

	^ 67108864
]

{ #category : 'generated' }
VkBufferUsage class >> resourceDescriptorBufferBitEXT [
	"VK_BUFFER_USAGE_RESOURCE_DESCRIPTOR_BUFFER_BIT_EXT"

	^ 4194304
]

{ #category : 'generated' }
VkBufferUsage class >> samplerDescriptorBufferBitEXT [
	"VK_BUFFER_USAGE_SAMPLER_DESCRIPTOR_BUFFER_BIT_EXT"

	^ 2097152
]

{ #category : 'generated' }
VkBufferUsage class >> shaderBindingTableBitKHR [
	"VK_BUFFER_USAGE_SHADER_BINDING_TABLE_BIT_KHR"

	^ 1024
]

{ #category : 'generated' }
VkBufferUsage class >> shaderDeviceAddressBit [
	"VK_BUFFER_USAGE_SHADER_DEVICE_ADDRESS_BIT"

	^ 131072
]

{ #category : 'generated' }
VkBufferUsage class >> storageBufferBit [
	"VK_BUFFER_USAGE_STORAGE_BUFFER_BIT"

	^ 32
]

{ #category : 'generated' }
VkBufferUsage class >> storageTexelBufferBit [
	"VK_BUFFER_USAGE_STORAGE_TEXEL_BUFFER_BIT"

	^ 8
]

{ #category : 'generated' }
VkBufferUsage class >> tileMemoryBitQCOM [
	"VK_BUFFER_USAGE_TILE_MEMORY_BIT_QCOM"

	^ 134217728
]

{ #category : 'generated' }
VkBufferUsage class >> transferDstBit [
	"VK_BUFFER_USAGE_TRANSFER_DST_BIT"

	^ 2
]

{ #category : 'generated' }
VkBufferUsage class >> transferSrcBit [
	"VK_BUFFER_USAGE_TRANSFER_SRC_BIT"

	^ 1
]

{ #category : 'generated' }
VkBufferUsage class >> transformFeedbackBufferBitEXT [
	"VK_BUFFER_USAGE_TRANSFORM_FEEDBACK_BUFFER_BIT_EXT"

	^ 2048
]

{ #category : 'generated' }
VkBufferUsage class >> transformFeedbackCounterBufferBitEXT [
	"VK_BUFFER_USAGE_TRANSFORM_FEEDBACK_COUNTER_BUFFER_BIT_EXT"

	^ 4096
]

{ #category : 'generated' }
VkBufferUsage class >> uniformBufferBit [
	"VK_BUFFER_USAGE_UNIFORM_BUFFER_BIT"

	^ 16
]

{ #category : 'generated' }
VkBufferUsage class >> uniformTexelBufferBit [
	"VK_BUFFER_USAGE_UNIFORM_TEXEL_BUFFER_BIT"

	^ 4
]

{ #category : 'generated' }
VkBufferUsage class >> vertexBufferBit [
	"VK_BUFFER_USAGE_VERTEX_BUFFER_BIT"

	^ 128
]

{ #category : 'generated' }
VkBufferUsage class >> videoDecodeDstBitKHR [
	"VK_BUFFER_USAGE_VIDEO_DECODE_DST_BIT_KHR"

	^ 16384
]

{ #category : 'generated' }
VkBufferUsage class >> videoDecodeSrcBitKHR [
	"VK_BUFFER_USAGE_VIDEO_DECODE_SRC_BIT_KHR"

	^ 8192
]

{ #category : 'generated' }
VkBufferUsage class >> videoEncodeDstBitKHR [
	"VK_BUFFER_USAGE_VIDEO_ENCODE_DST_BIT_KHR"

	^ 32768
]

{ #category : 'generated' }
VkBufferUsage class >> videoEncodeSrcBitKHR [
	"VK_BUFFER_USAGE_VIDEO_ENCODE_SRC_BIT_KHR"

	^ 65536
]
