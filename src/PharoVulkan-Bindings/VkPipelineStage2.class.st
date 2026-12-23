"
The bits of VkPipelineStageFlagBits2 (VK_KHR_synchronization2), the stage half of the memory barriers a dependency info carries and of the submissions in a VkSubmitInfo2. The values are sixty-four bits wide, which is why a barrier declares its mask fields as uint64. VkAccess2 holds the access half of the same barriers.

allTransferBit covers copies and blits, hostBit the host reading memory back, fragmentShaderBit the stage a sampled texture is read in, computeShaderBit a dispatch, and colorAttachmentOutputBit the stage a swapchain image is waited for in.
"
Class {
	#name : 'VkPipelineStage2',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkPipelineStage2 class >> accelerationStructureBuildBitKHR [
	"VK_PIPELINE_STAGE_2_ACCELERATION_STRUCTURE_BUILD_BIT_KHR"

	^ 33554432
]

{ #category : 'generated' }
VkPipelineStage2 class >> accelerationStructureCopyBitKHR [
	"VK_PIPELINE_STAGE_2_ACCELERATION_STRUCTURE_COPY_BIT_KHR"

	^ 268435456
]

{ #category : 'generated' }
VkPipelineStage2 class >> allCommandsBit [
	"VK_PIPELINE_STAGE_2_ALL_COMMANDS_BIT"

	^ 65536
]

{ #category : 'generated' }
VkPipelineStage2 class >> allGraphicsBit [
	"VK_PIPELINE_STAGE_2_ALL_GRAPHICS_BIT"

	^ 32768
]

{ #category : 'generated' }
VkPipelineStage2 class >> allTransferBit [
	"VK_PIPELINE_STAGE_2_ALL_TRANSFER_BIT"

	^ 4096
]

{ #category : 'generated' }
VkPipelineStage2 class >> blitBit [
	"VK_PIPELINE_STAGE_2_BLIT_BIT"

	^ 17179869184
]

{ #category : 'generated' }
VkPipelineStage2 class >> bottomOfPipeBit [
	"VK_PIPELINE_STAGE_2_BOTTOM_OF_PIPE_BIT"

	^ 8192
]

{ #category : 'generated' }
VkPipelineStage2 class >> clearBit [
	"VK_PIPELINE_STAGE_2_CLEAR_BIT"

	^ 34359738368
]

{ #category : 'generated' }
VkPipelineStage2 class >> clusterCullingShaderBitHUAWEI [
	"VK_PIPELINE_STAGE_2_CLUSTER_CULLING_SHADER_BIT_HUAWEI"

	^ 2199023255552
]

{ #category : 'generated' }
VkPipelineStage2 class >> colorAttachmentOutputBit [
	"VK_PIPELINE_STAGE_2_COLOR_ATTACHMENT_OUTPUT_BIT"

	^ 1024
]

{ #category : 'generated' }
VkPipelineStage2 class >> commandPreprocessBitEXT [
	"VK_PIPELINE_STAGE_2_COMMAND_PREPROCESS_BIT_EXT"

	^ 131072
]

{ #category : 'generated' }
VkPipelineStage2 class >> computeShaderBit [
	"VK_PIPELINE_STAGE_2_COMPUTE_SHADER_BIT"

	^ 2048
]

{ #category : 'generated' }
VkPipelineStage2 class >> conditionalRenderingBitEXT [
	"VK_PIPELINE_STAGE_2_CONDITIONAL_RENDERING_BIT_EXT"

	^ 262144
]

{ #category : 'generated' }
VkPipelineStage2 class >> convertCooperativeVectorMatrixBitNV [
	"VK_PIPELINE_STAGE_2_CONVERT_COOPERATIVE_VECTOR_MATRIX_BIT_NV"

	^ 17592186044416
]

{ #category : 'generated' }
VkPipelineStage2 class >> copyBit [
	"VK_PIPELINE_STAGE_2_COPY_BIT"

	^ 4294967296
]

{ #category : 'generated' }
VkPipelineStage2 class >> copyIndirectBitKHR [
	"VK_PIPELINE_STAGE_2_COPY_INDIRECT_BIT_KHR"

	^ 70368744177664
]

{ #category : 'generated' }
VkPipelineStage2 class >> dataGraphBitARM [
	"VK_PIPELINE_STAGE_2_DATA_GRAPH_BIT_ARM"

	^ 4398046511104
]

{ #category : 'generated' }
VkPipelineStage2 class >> drawIndirectBit [
	"VK_PIPELINE_STAGE_2_DRAW_INDIRECT_BIT"

	^ 2
]

{ #category : 'generated' }
VkPipelineStage2 class >> earlyFragmentTestsBit [
	"VK_PIPELINE_STAGE_2_EARLY_FRAGMENT_TESTS_BIT"

	^ 256
]

{ #category : 'generated' }
VkPipelineStage2 class >> fragmentDensityProcessBitEXT [
	"VK_PIPELINE_STAGE_2_FRAGMENT_DENSITY_PROCESS_BIT_EXT"

	^ 8388608
]

{ #category : 'generated' }
VkPipelineStage2 class >> fragmentShaderBit [
	"VK_PIPELINE_STAGE_2_FRAGMENT_SHADER_BIT"

	^ 128
]

{ #category : 'generated' }
VkPipelineStage2 class >> fragmentShadingRateAttachmentBitKHR [
	"VK_PIPELINE_STAGE_2_FRAGMENT_SHADING_RATE_ATTACHMENT_BIT_KHR"

	^ 4194304
]

{ #category : 'generated' }
VkPipelineStage2 class >> geometryShaderBit [
	"VK_PIPELINE_STAGE_2_GEOMETRY_SHADER_BIT"

	^ 64
]

{ #category : 'generated' }
VkPipelineStage2 class >> hostBit [
	"VK_PIPELINE_STAGE_2_HOST_BIT"

	^ 16384
]

{ #category : 'generated' }
VkPipelineStage2 class >> indexInputBit [
	"VK_PIPELINE_STAGE_2_INDEX_INPUT_BIT"

	^ 68719476736
]

{ #category : 'generated' }
VkPipelineStage2 class >> invocationMaskBitHUAWEI [
	"VK_PIPELINE_STAGE_2_INVOCATION_MASK_BIT_HUAWEI"

	^ 1099511627776
]

{ #category : 'generated' }
VkPipelineStage2 class >> lateFragmentTestsBit [
	"VK_PIPELINE_STAGE_2_LATE_FRAGMENT_TESTS_BIT"

	^ 512
]

{ #category : 'generated' }
VkPipelineStage2 class >> memoryDecompressionBitEXT [
	"VK_PIPELINE_STAGE_2_MEMORY_DECOMPRESSION_BIT_EXT"

	^ 35184372088832
]

{ #category : 'generated' }
VkPipelineStage2 class >> meshShaderBitEXT [
	"VK_PIPELINE_STAGE_2_MESH_SHADER_BIT_EXT"

	^ 1048576
]

{ #category : 'generated' }
VkPipelineStage2 class >> micromapBuildBitEXT [
	"VK_PIPELINE_STAGE_2_MICROMAP_BUILD_BIT_EXT"

	^ 1073741824
]

{ #category : 'generated' }
VkPipelineStage2 class >> none [
	"VK_PIPELINE_STAGE_2_NONE"

	^ 0
]

{ #category : 'generated' }
VkPipelineStage2 class >> opticalFlowBitNV [
	"VK_PIPELINE_STAGE_2_OPTICAL_FLOW_BIT_NV"

	^ 536870912
]

{ #category : 'generated' }
VkPipelineStage2 class >> preRasterizationShadersBit [
	"VK_PIPELINE_STAGE_2_PRE_RASTERIZATION_SHADERS_BIT"

	^ 274877906944
]

{ #category : 'generated' }
VkPipelineStage2 class >> rayTracingShaderBitKHR [
	"VK_PIPELINE_STAGE_2_RAY_TRACING_SHADER_BIT_KHR"

	^ 2097152
]

{ #category : 'generated' }
VkPipelineStage2 class >> resolveBit [
	"VK_PIPELINE_STAGE_2_RESOLVE_BIT"

	^ 8589934592
]

{ #category : 'generated' }
VkPipelineStage2 class >> subpassShaderBitHUAWEI [
	"VK_PIPELINE_STAGE_2_SUBPASS_SHADER_BIT_HUAWEI"

	^ 549755813888
]

{ #category : 'generated' }
VkPipelineStage2 class >> taskShaderBitEXT [
	"VK_PIPELINE_STAGE_2_TASK_SHADER_BIT_EXT"

	^ 524288
]

{ #category : 'generated' }
VkPipelineStage2 class >> tessellationControlShaderBit [
	"VK_PIPELINE_STAGE_2_TESSELLATION_CONTROL_SHADER_BIT"

	^ 16
]

{ #category : 'generated' }
VkPipelineStage2 class >> tessellationEvaluationShaderBit [
	"VK_PIPELINE_STAGE_2_TESSELLATION_EVALUATION_SHADER_BIT"

	^ 32
]

{ #category : 'generated' }
VkPipelineStage2 class >> topOfPipeBit [
	"VK_PIPELINE_STAGE_2_TOP_OF_PIPE_BIT"

	^ 1
]

{ #category : 'generated' }
VkPipelineStage2 class >> transformFeedbackBitEXT [
	"VK_PIPELINE_STAGE_2_TRANSFORM_FEEDBACK_BIT_EXT"

	^ 16777216
]

{ #category : 'generated' }
VkPipelineStage2 class >> vertexAttributeInputBit [
	"VK_PIPELINE_STAGE_2_VERTEX_ATTRIBUTE_INPUT_BIT"

	^ 137438953472
]

{ #category : 'generated' }
VkPipelineStage2 class >> vertexInputBit [
	"VK_PIPELINE_STAGE_2_VERTEX_INPUT_BIT"

	^ 4
]

{ #category : 'generated' }
VkPipelineStage2 class >> vertexShaderBit [
	"VK_PIPELINE_STAGE_2_VERTEX_SHADER_BIT"

	^ 8
]

{ #category : 'generated' }
VkPipelineStage2 class >> videoDecodeBitKHR [
	"VK_PIPELINE_STAGE_2_VIDEO_DECODE_BIT_KHR"

	^ 67108864
]

{ #category : 'generated' }
VkPipelineStage2 class >> videoEncodeBitKHR [
	"VK_PIPELINE_STAGE_2_VIDEO_ENCODE_BIT_KHR"

	^ 134217728
]
