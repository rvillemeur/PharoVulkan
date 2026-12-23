"
The bits of VkAccessFlagBits2 (VK_KHR_synchronization2, core since Vulkan 1.3), the access half of the memory barriers a dependency info carries. The values are sixty-four bits wide, which is why a barrier declares its mask fields as uint64. VkPipelineStage2 holds the stage half of the same barriers.

shaderReadBit and shaderWriteBit cover a storage buffer used by a compute shader: each is the superset Vulkan defines for the narrower storage bits. transferReadBit is a copy or a blit reading the memory, transferWriteBit one writing it, and hostReadBit the host reading it back.
"
Class {
	#name : 'VkAccess2',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkAccess2 class >> accelerationStructureReadBitKHR [
	"VK_ACCESS_2_ACCELERATION_STRUCTURE_READ_BIT_KHR"

	^ 2097152
]

{ #category : 'generated' }
VkAccess2 class >> accelerationStructureWriteBitKHR [
	"VK_ACCESS_2_ACCELERATION_STRUCTURE_WRITE_BIT_KHR"

	^ 4194304
]

{ #category : 'generated' }
VkAccess2 class >> colorAttachmentReadBit [
	"VK_ACCESS_2_COLOR_ATTACHMENT_READ_BIT"

	^ 128
]

{ #category : 'generated' }
VkAccess2 class >> colorAttachmentReadNoncoherentBitEXT [
	"VK_ACCESS_2_COLOR_ATTACHMENT_READ_NONCOHERENT_BIT_EXT"

	^ 524288
]

{ #category : 'generated' }
VkAccess2 class >> colorAttachmentWriteBit [
	"VK_ACCESS_2_COLOR_ATTACHMENT_WRITE_BIT"

	^ 256
]

{ #category : 'generated' }
VkAccess2 class >> commandPreprocessReadBitEXT [
	"VK_ACCESS_2_COMMAND_PREPROCESS_READ_BIT_EXT"

	^ 131072
]

{ #category : 'generated' }
VkAccess2 class >> commandPreprocessWriteBitEXT [
	"VK_ACCESS_2_COMMAND_PREPROCESS_WRITE_BIT_EXT"

	^ 262144
]

{ #category : 'generated' }
VkAccess2 class >> conditionalRenderingReadBitEXT [
	"VK_ACCESS_2_CONDITIONAL_RENDERING_READ_BIT_EXT"

	^ 1048576
]

{ #category : 'generated' }
VkAccess2 class >> dataGraphReadBitARM [
	"VK_ACCESS_2_DATA_GRAPH_READ_BIT_ARM"

	^ 140737488355328
]

{ #category : 'generated' }
VkAccess2 class >> dataGraphWriteBitARM [
	"VK_ACCESS_2_DATA_GRAPH_WRITE_BIT_ARM"

	^ 281474976710656
]

{ #category : 'generated' }
VkAccess2 class >> depthStencilAttachmentReadBit [
	"VK_ACCESS_2_DEPTH_STENCIL_ATTACHMENT_READ_BIT"

	^ 512
]

{ #category : 'generated' }
VkAccess2 class >> depthStencilAttachmentWriteBit [
	"VK_ACCESS_2_DEPTH_STENCIL_ATTACHMENT_WRITE_BIT"

	^ 1024
]

{ #category : 'generated' }
VkAccess2 class >> descriptorBufferReadBitEXT [
	"VK_ACCESS_2_DESCRIPTOR_BUFFER_READ_BIT_EXT"

	^ 2199023255552
]

{ #category : 'generated' }
VkAccess2 class >> fragmentDensityMapReadBitEXT [
	"VK_ACCESS_2_FRAGMENT_DENSITY_MAP_READ_BIT_EXT"

	^ 16777216
]

{ #category : 'generated' }
VkAccess2 class >> fragmentShadingRateAttachmentReadBitKHR [
	"VK_ACCESS_2_FRAGMENT_SHADING_RATE_ATTACHMENT_READ_BIT_KHR"

	^ 8388608
]

{ #category : 'generated' }
VkAccess2 class >> hostReadBit [
	"VK_ACCESS_2_HOST_READ_BIT"

	^ 8192
]

{ #category : 'generated' }
VkAccess2 class >> hostWriteBit [
	"VK_ACCESS_2_HOST_WRITE_BIT"

	^ 16384
]

{ #category : 'generated' }
VkAccess2 class >> indexReadBit [
	"VK_ACCESS_2_INDEX_READ_BIT"

	^ 2
]

{ #category : 'generated' }
VkAccess2 class >> indirectCommandReadBit [
	"VK_ACCESS_2_INDIRECT_COMMAND_READ_BIT"

	^ 1
]

{ #category : 'generated' }
VkAccess2 class >> inputAttachmentReadBit [
	"VK_ACCESS_2_INPUT_ATTACHMENT_READ_BIT"

	^ 16
]

{ #category : 'generated' }
VkAccess2 class >> invocationMaskReadBitHUAWEI [
	"VK_ACCESS_2_INVOCATION_MASK_READ_BIT_HUAWEI"

	^ 549755813888
]

{ #category : 'generated' }
VkAccess2 class >> memoryDecompressionReadBitEXT [
	"VK_ACCESS_2_MEMORY_DECOMPRESSION_READ_BIT_EXT"

	^ 36028797018963968
]

{ #category : 'generated' }
VkAccess2 class >> memoryDecompressionWriteBitEXT [
	"VK_ACCESS_2_MEMORY_DECOMPRESSION_WRITE_BIT_EXT"

	^ 72057594037927936
]

{ #category : 'generated' }
VkAccess2 class >> memoryReadBit [
	"VK_ACCESS_2_MEMORY_READ_BIT"

	^ 32768
]

{ #category : 'generated' }
VkAccess2 class >> memoryWriteBit [
	"VK_ACCESS_2_MEMORY_WRITE_BIT"

	^ 65536
]

{ #category : 'generated' }
VkAccess2 class >> micromapReadBitEXT [
	"VK_ACCESS_2_MICROMAP_READ_BIT_EXT"

	^ 17592186044416
]

{ #category : 'generated' }
VkAccess2 class >> micromapWriteBitEXT [
	"VK_ACCESS_2_MICROMAP_WRITE_BIT_EXT"

	^ 35184372088832
]

{ #category : 'generated' }
VkAccess2 class >> none [
	"VK_ACCESS_2_NONE"

	^ 0
]

{ #category : 'generated' }
VkAccess2 class >> opticalFlowReadBitNV [
	"VK_ACCESS_2_OPTICAL_FLOW_READ_BIT_NV"

	^ 4398046511104
]

{ #category : 'generated' }
VkAccess2 class >> opticalFlowWriteBitNV [
	"VK_ACCESS_2_OPTICAL_FLOW_WRITE_BIT_NV"

	^ 8796093022208
]

{ #category : 'generated' }
VkAccess2 class >> resourceHeapReadBitEXT [
	"VK_ACCESS_2_RESOURCE_HEAP_READ_BIT_EXT"

	^ 288230376151711744
]

{ #category : 'generated' }
VkAccess2 class >> samplerHeapReadBitEXT [
	"VK_ACCESS_2_SAMPLER_HEAP_READ_BIT_EXT"

	^ 144115188075855872
]

{ #category : 'generated' }
VkAccess2 class >> shaderBindingTableReadBitKHR [
	"VK_ACCESS_2_SHADER_BINDING_TABLE_READ_BIT_KHR"

	^ 1099511627776
]

{ #category : 'generated' }
VkAccess2 class >> shaderReadBit [
	"VK_ACCESS_2_SHADER_READ_BIT"

	^ 32
]

{ #category : 'generated' }
VkAccess2 class >> shaderSampledReadBit [
	"VK_ACCESS_2_SHADER_SAMPLED_READ_BIT"

	^ 4294967296
]

{ #category : 'generated' }
VkAccess2 class >> shaderStorageReadBit [
	"VK_ACCESS_2_SHADER_STORAGE_READ_BIT"

	^ 8589934592
]

{ #category : 'generated' }
VkAccess2 class >> shaderStorageWriteBit [
	"VK_ACCESS_2_SHADER_STORAGE_WRITE_BIT"

	^ 17179869184
]

{ #category : 'generated' }
VkAccess2 class >> shaderTileAttachmentReadBitQCOM [
	"VK_ACCESS_2_SHADER_TILE_ATTACHMENT_READ_BIT_QCOM"

	^ 2251799813685248
]

{ #category : 'generated' }
VkAccess2 class >> shaderTileAttachmentWriteBitQCOM [
	"VK_ACCESS_2_SHADER_TILE_ATTACHMENT_WRITE_BIT_QCOM"

	^ 4503599627370496
]

{ #category : 'generated' }
VkAccess2 class >> shaderWriteBit [
	"VK_ACCESS_2_SHADER_WRITE_BIT"

	^ 64
]

{ #category : 'generated' }
VkAccess2 class >> transferReadBit [
	"VK_ACCESS_2_TRANSFER_READ_BIT"

	^ 2048
]

{ #category : 'generated' }
VkAccess2 class >> transferWriteBit [
	"VK_ACCESS_2_TRANSFER_WRITE_BIT"

	^ 4096
]

{ #category : 'generated' }
VkAccess2 class >> transformFeedbackCounterReadBitEXT [
	"VK_ACCESS_2_TRANSFORM_FEEDBACK_COUNTER_READ_BIT_EXT"

	^ 67108864
]

{ #category : 'generated' }
VkAccess2 class >> transformFeedbackCounterWriteBitEXT [
	"VK_ACCESS_2_TRANSFORM_FEEDBACK_COUNTER_WRITE_BIT_EXT"

	^ 134217728
]

{ #category : 'generated' }
VkAccess2 class >> transformFeedbackWriteBitEXT [
	"VK_ACCESS_2_TRANSFORM_FEEDBACK_WRITE_BIT_EXT"

	^ 33554432
]

{ #category : 'generated' }
VkAccess2 class >> uniformReadBit [
	"VK_ACCESS_2_UNIFORM_READ_BIT"

	^ 8
]

{ #category : 'generated' }
VkAccess2 class >> vertexAttributeReadBit [
	"VK_ACCESS_2_VERTEX_ATTRIBUTE_READ_BIT"

	^ 4
]

{ #category : 'generated' }
VkAccess2 class >> videoDecodeReadBitKHR [
	"VK_ACCESS_2_VIDEO_DECODE_READ_BIT_KHR"

	^ 34359738368
]

{ #category : 'generated' }
VkAccess2 class >> videoDecodeWriteBitKHR [
	"VK_ACCESS_2_VIDEO_DECODE_WRITE_BIT_KHR"

	^ 68719476736
]

{ #category : 'generated' }
VkAccess2 class >> videoEncodeReadBitKHR [
	"VK_ACCESS_2_VIDEO_ENCODE_READ_BIT_KHR"

	^ 137438953472
]

{ #category : 'generated' }
VkAccess2 class >> videoEncodeWriteBitKHR [
	"VK_ACCESS_2_VIDEO_ENCODE_WRITE_BIT_KHR"

	^ 274877906944
]
