"
Which parts of a pipeline are set while a command buffer is recorded rather than when the pipeline is built. This project sets viewport and scissor that way: the extent of the target is known then and not before, so one pipeline draws into a target of any size.
"
Class {
	#name : 'VkDynamicState',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkDynamicState class >> alphaToCoverageEnableEXT [
	"VK_DYNAMIC_STATE_ALPHA_TO_COVERAGE_ENABLE_EXT"

	^ 1000455007
]

{ #category : 'generated' }
VkDynamicState class >> alphaToOneEnableEXT [
	"VK_DYNAMIC_STATE_ALPHA_TO_ONE_ENABLE_EXT"

	^ 1000455008
]

{ #category : 'generated' }
VkDynamicState class >> attachmentFeedbackLoopEnableEXT [
	"VK_DYNAMIC_STATE_ATTACHMENT_FEEDBACK_LOOP_ENABLE_EXT"

	^ 1000524000
]

{ #category : 'generated' }
VkDynamicState class >> blendConstants [
	"VK_DYNAMIC_STATE_BLEND_CONSTANTS"

	^ 4
]

{ #category : 'generated' }
VkDynamicState class >> colorBlendAdvancedEXT [
	"VK_DYNAMIC_STATE_COLOR_BLEND_ADVANCED_EXT"

	^ 1000455018
]

{ #category : 'generated' }
VkDynamicState class >> colorBlendEnableEXT [
	"VK_DYNAMIC_STATE_COLOR_BLEND_ENABLE_EXT"

	^ 1000455010
]

{ #category : 'generated' }
VkDynamicState class >> colorBlendEquationEXT [
	"VK_DYNAMIC_STATE_COLOR_BLEND_EQUATION_EXT"

	^ 1000455011
]

{ #category : 'generated' }
VkDynamicState class >> colorWriteEnableEXT [
	"VK_DYNAMIC_STATE_COLOR_WRITE_ENABLE_EXT"

	^ 1000381000
]

{ #category : 'generated' }
VkDynamicState class >> colorWriteMaskEXT [
	"VK_DYNAMIC_STATE_COLOR_WRITE_MASK_EXT"

	^ 1000455012
]

{ #category : 'generated' }
VkDynamicState class >> conservativeRasterizationModeEXT [
	"VK_DYNAMIC_STATE_CONSERVATIVE_RASTERIZATION_MODE_EXT"

	^ 1000455014
]

{ #category : 'generated' }
VkDynamicState class >> coverageModulationModeNV [
	"VK_DYNAMIC_STATE_COVERAGE_MODULATION_MODE_NV"

	^ 1000455027
]

{ #category : 'generated' }
VkDynamicState class >> coverageModulationTableEnableNV [
	"VK_DYNAMIC_STATE_COVERAGE_MODULATION_TABLE_ENABLE_NV"

	^ 1000455028
]

{ #category : 'generated' }
VkDynamicState class >> coverageModulationTableNV [
	"VK_DYNAMIC_STATE_COVERAGE_MODULATION_TABLE_NV"

	^ 1000455029
]

{ #category : 'generated' }
VkDynamicState class >> coverageReductionModeNV [
	"VK_DYNAMIC_STATE_COVERAGE_REDUCTION_MODE_NV"

	^ 1000455032
]

{ #category : 'generated' }
VkDynamicState class >> coverageToColorEnableNV [
	"VK_DYNAMIC_STATE_COVERAGE_TO_COLOR_ENABLE_NV"

	^ 1000455025
]

{ #category : 'generated' }
VkDynamicState class >> coverageToColorLocationNV [
	"VK_DYNAMIC_STATE_COVERAGE_TO_COLOR_LOCATION_NV"

	^ 1000455026
]

{ #category : 'generated' }
VkDynamicState class >> cullMode [
	"VK_DYNAMIC_STATE_CULL_MODE"

	^ 1000267000
]

{ #category : 'generated' }
VkDynamicState class >> depthBias [
	"VK_DYNAMIC_STATE_DEPTH_BIAS"

	^ 3
]

{ #category : 'generated' }
VkDynamicState class >> depthBiasEnable [
	"VK_DYNAMIC_STATE_DEPTH_BIAS_ENABLE"

	^ 1000377002
]

{ #category : 'generated' }
VkDynamicState class >> depthBounds [
	"VK_DYNAMIC_STATE_DEPTH_BOUNDS"

	^ 5
]

{ #category : 'generated' }
VkDynamicState class >> depthBoundsTestEnable [
	"VK_DYNAMIC_STATE_DEPTH_BOUNDS_TEST_ENABLE"

	^ 1000267009
]

{ #category : 'generated' }
VkDynamicState class >> depthClampEnableEXT [
	"VK_DYNAMIC_STATE_DEPTH_CLAMP_ENABLE_EXT"

	^ 1000455003
]

{ #category : 'generated' }
VkDynamicState class >> depthClampRangeEXT [
	"VK_DYNAMIC_STATE_DEPTH_CLAMP_RANGE_EXT"

	^ 1000582000
]

{ #category : 'generated' }
VkDynamicState class >> depthClipEnableEXT [
	"VK_DYNAMIC_STATE_DEPTH_CLIP_ENABLE_EXT"

	^ 1000455016
]

{ #category : 'generated' }
VkDynamicState class >> depthClipNegativeOneToOneEXT [
	"VK_DYNAMIC_STATE_DEPTH_CLIP_NEGATIVE_ONE_TO_ONE_EXT"

	^ 1000455022
]

{ #category : 'generated' }
VkDynamicState class >> depthCompareOp [
	"VK_DYNAMIC_STATE_DEPTH_COMPARE_OP"

	^ 1000267008
]

{ #category : 'generated' }
VkDynamicState class >> depthTestEnable [
	"VK_DYNAMIC_STATE_DEPTH_TEST_ENABLE"

	^ 1000267006
]

{ #category : 'generated' }
VkDynamicState class >> depthWriteEnable [
	"VK_DYNAMIC_STATE_DEPTH_WRITE_ENABLE"

	^ 1000267007
]

{ #category : 'generated' }
VkDynamicState class >> discardRectangleEXT [
	"VK_DYNAMIC_STATE_DISCARD_RECTANGLE_EXT"

	^ 1000099000
]

{ #category : 'generated' }
VkDynamicState class >> discardRectangleEnableEXT [
	"VK_DYNAMIC_STATE_DISCARD_RECTANGLE_ENABLE_EXT"

	^ 1000099001
]

{ #category : 'generated' }
VkDynamicState class >> discardRectangleModeEXT [
	"VK_DYNAMIC_STATE_DISCARD_RECTANGLE_MODE_EXT"

	^ 1000099002
]

{ #category : 'generated' }
VkDynamicState class >> exclusiveScissorEnableNV [
	"VK_DYNAMIC_STATE_EXCLUSIVE_SCISSOR_ENABLE_NV"

	^ 1000205000
]

{ #category : 'generated' }
VkDynamicState class >> exclusiveScissorNV [
	"VK_DYNAMIC_STATE_EXCLUSIVE_SCISSOR_NV"

	^ 1000205001
]

{ #category : 'generated' }
VkDynamicState class >> extraPrimitiveOverestimationSizeEXT [
	"VK_DYNAMIC_STATE_EXTRA_PRIMITIVE_OVERESTIMATION_SIZE_EXT"

	^ 1000455015
]

{ #category : 'generated' }
VkDynamicState class >> fragmentShadingRateKHR [
	"VK_DYNAMIC_STATE_FRAGMENT_SHADING_RATE_KHR"

	^ 1000226000
]

{ #category : 'generated' }
VkDynamicState class >> frontFace [
	"VK_DYNAMIC_STATE_FRONT_FACE"

	^ 1000267001
]

{ #category : 'generated' }
VkDynamicState class >> lineRasterizationModeEXT [
	"VK_DYNAMIC_STATE_LINE_RASTERIZATION_MODE_EXT"

	^ 1000455020
]

{ #category : 'generated' }
VkDynamicState class >> lineStipple [
	"VK_DYNAMIC_STATE_LINE_STIPPLE"

	^ 1000259000
]

{ #category : 'generated' }
VkDynamicState class >> lineStippleEnableEXT [
	"VK_DYNAMIC_STATE_LINE_STIPPLE_ENABLE_EXT"

	^ 1000455021
]

{ #category : 'generated' }
VkDynamicState class >> lineWidth [
	"VK_DYNAMIC_STATE_LINE_WIDTH"

	^ 2
]

{ #category : 'generated' }
VkDynamicState class >> logicOpEXT [
	"VK_DYNAMIC_STATE_LOGIC_OP_EXT"

	^ 1000377003
]

{ #category : 'generated' }
VkDynamicState class >> logicOpEnableEXT [
	"VK_DYNAMIC_STATE_LOGIC_OP_ENABLE_EXT"

	^ 1000455009
]

{ #category : 'generated' }
VkDynamicState class >> patchControlPointsEXT [
	"VK_DYNAMIC_STATE_PATCH_CONTROL_POINTS_EXT"

	^ 1000377000
]

{ #category : 'generated' }
VkDynamicState class >> polygonModeEXT [
	"VK_DYNAMIC_STATE_POLYGON_MODE_EXT"

	^ 1000455004
]

{ #category : 'generated' }
VkDynamicState class >> primitiveRestartEnable [
	"VK_DYNAMIC_STATE_PRIMITIVE_RESTART_ENABLE"

	^ 1000377004
]

{ #category : 'generated' }
VkDynamicState class >> primitiveTopology [
	"VK_DYNAMIC_STATE_PRIMITIVE_TOPOLOGY"

	^ 1000267002
]

{ #category : 'generated' }
VkDynamicState class >> provokingVertexModeEXT [
	"VK_DYNAMIC_STATE_PROVOKING_VERTEX_MODE_EXT"

	^ 1000455019
]

{ #category : 'generated' }
VkDynamicState class >> rasterizationSamplesEXT [
	"VK_DYNAMIC_STATE_RASTERIZATION_SAMPLES_EXT"

	^ 1000455005
]

{ #category : 'generated' }
VkDynamicState class >> rasterizationStreamEXT [
	"VK_DYNAMIC_STATE_RASTERIZATION_STREAM_EXT"

	^ 1000455013
]

{ #category : 'generated' }
VkDynamicState class >> rasterizerDiscardEnable [
	"VK_DYNAMIC_STATE_RASTERIZER_DISCARD_ENABLE"

	^ 1000377001
]

{ #category : 'generated' }
VkDynamicState class >> rayTracingPipelineStackSizeKHR [
	"VK_DYNAMIC_STATE_RAY_TRACING_PIPELINE_STACK_SIZE_KHR"

	^ 1000347000
]

{ #category : 'generated' }
VkDynamicState class >> representativeFragmentTestEnableNV [
	"VK_DYNAMIC_STATE_REPRESENTATIVE_FRAGMENT_TEST_ENABLE_NV"

	^ 1000455031
]

{ #category : 'generated' }
VkDynamicState class >> sampleLocationsEXT [
	"VK_DYNAMIC_STATE_SAMPLE_LOCATIONS_EXT"

	^ 1000143000
]

{ #category : 'generated' }
VkDynamicState class >> sampleLocationsEnableEXT [
	"VK_DYNAMIC_STATE_SAMPLE_LOCATIONS_ENABLE_EXT"

	^ 1000455017
]

{ #category : 'generated' }
VkDynamicState class >> sampleMaskEXT [
	"VK_DYNAMIC_STATE_SAMPLE_MASK_EXT"

	^ 1000455006
]

{ #category : 'generated' }
VkDynamicState class >> scissor [
	"VK_DYNAMIC_STATE_SCISSOR"

	^ 1
]

{ #category : 'generated' }
VkDynamicState class >> scissorWithCount [
	"VK_DYNAMIC_STATE_SCISSOR_WITH_COUNT"

	^ 1000267004
]

{ #category : 'generated' }
VkDynamicState class >> shadingRateImageEnableNV [
	"VK_DYNAMIC_STATE_SHADING_RATE_IMAGE_ENABLE_NV"

	^ 1000455030
]

{ #category : 'generated' }
VkDynamicState class >> stencilCompareMask [
	"VK_DYNAMIC_STATE_STENCIL_COMPARE_MASK"

	^ 6
]

{ #category : 'generated' }
VkDynamicState class >> stencilOp [
	"VK_DYNAMIC_STATE_STENCIL_OP"

	^ 1000267011
]

{ #category : 'generated' }
VkDynamicState class >> stencilReference [
	"VK_DYNAMIC_STATE_STENCIL_REFERENCE"

	^ 8
]

{ #category : 'generated' }
VkDynamicState class >> stencilTestEnable [
	"VK_DYNAMIC_STATE_STENCIL_TEST_ENABLE"

	^ 1000267010
]

{ #category : 'generated' }
VkDynamicState class >> stencilWriteMask [
	"VK_DYNAMIC_STATE_STENCIL_WRITE_MASK"

	^ 7
]

{ #category : 'generated' }
VkDynamicState class >> tessellationDomainOriginEXT [
	"VK_DYNAMIC_STATE_TESSELLATION_DOMAIN_ORIGIN_EXT"

	^ 1000455002
]

{ #category : 'generated' }
VkDynamicState class >> vertexInputBindingStride [
	"VK_DYNAMIC_STATE_VERTEX_INPUT_BINDING_STRIDE"

	^ 1000267005
]

{ #category : 'generated' }
VkDynamicState class >> vertexInputEXT [
	"VK_DYNAMIC_STATE_VERTEX_INPUT_EXT"

	^ 1000352000
]

{ #category : 'generated' }
VkDynamicState class >> viewport [
	"VK_DYNAMIC_STATE_VIEWPORT"

	^ 0
]

{ #category : 'generated' }
VkDynamicState class >> viewportCoarseSampleOrderNV [
	"VK_DYNAMIC_STATE_VIEWPORT_COARSE_SAMPLE_ORDER_NV"

	^ 1000164006
]

{ #category : 'generated' }
VkDynamicState class >> viewportShadingRatePaletteNV [
	"VK_DYNAMIC_STATE_VIEWPORT_SHADING_RATE_PALETTE_NV"

	^ 1000164004
]

{ #category : 'generated' }
VkDynamicState class >> viewportSwizzleNV [
	"VK_DYNAMIC_STATE_VIEWPORT_SWIZZLE_NV"

	^ 1000455024
]

{ #category : 'generated' }
VkDynamicState class >> viewportWScalingEnableNV [
	"VK_DYNAMIC_STATE_VIEWPORT_W_SCALING_ENABLE_NV"

	^ 1000455023
]

{ #category : 'generated' }
VkDynamicState class >> viewportWScalingNV [
	"VK_DYNAMIC_STATE_VIEWPORT_W_SCALING_NV"

	^ 1000087000
]

{ #category : 'generated' }
VkDynamicState class >> viewportWithCount [
	"VK_DYNAMIC_STATE_VIEWPORT_WITH_COUNT"

	^ 1000267003
]
