"
The stages of a pipeline a shader module or a push constant range is for, VkShaderStageFlagBits: vertexBit, fragmentBit and computeBit in this project.
"
Class {
	#name : 'VkShaderStage',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkShaderStage class >> all [
	"VK_SHADER_STAGE_ALL"

	^ 2147483647
]

{ #category : 'generated' }
VkShaderStage class >> allGraphics [
	"VK_SHADER_STAGE_ALL_GRAPHICS"

	^ 31
]

{ #category : 'generated' }
VkShaderStage class >> anyHitBitKHR [
	"VK_SHADER_STAGE_ANY_HIT_BIT_KHR"

	^ 512
]

{ #category : 'generated' }
VkShaderStage class >> callableBitKHR [
	"VK_SHADER_STAGE_CALLABLE_BIT_KHR"

	^ 8192
]

{ #category : 'generated' }
VkShaderStage class >> closestHitBitKHR [
	"VK_SHADER_STAGE_CLOSEST_HIT_BIT_KHR"

	^ 1024
]

{ #category : 'generated' }
VkShaderStage class >> clusterCullingBitHUAWEI [
	"VK_SHADER_STAGE_CLUSTER_CULLING_BIT_HUAWEI"

	^ 524288
]

{ #category : 'generated' }
VkShaderStage class >> computeBit [
	"VK_SHADER_STAGE_COMPUTE_BIT"

	^ 32
]

{ #category : 'generated' }
VkShaderStage class >> fragmentBit [
	"VK_SHADER_STAGE_FRAGMENT_BIT"

	^ 16
]

{ #category : 'generated' }
VkShaderStage class >> geometryBit [
	"VK_SHADER_STAGE_GEOMETRY_BIT"

	^ 8
]

{ #category : 'generated' }
VkShaderStage class >> intersectionBitKHR [
	"VK_SHADER_STAGE_INTERSECTION_BIT_KHR"

	^ 4096
]

{ #category : 'generated' }
VkShaderStage class >> meshBitEXT [
	"VK_SHADER_STAGE_MESH_BIT_EXT"

	^ 128
]

{ #category : 'generated' }
VkShaderStage class >> missBitKHR [
	"VK_SHADER_STAGE_MISS_BIT_KHR"

	^ 2048
]

{ #category : 'generated' }
VkShaderStage class >> raygenBitKHR [
	"VK_SHADER_STAGE_RAYGEN_BIT_KHR"

	^ 256
]

{ #category : 'generated' }
VkShaderStage class >> subpassShadingBitHUAWEI [
	"VK_SHADER_STAGE_SUBPASS_SHADING_BIT_HUAWEI"

	^ 16384
]

{ #category : 'generated' }
VkShaderStage class >> taskBitEXT [
	"VK_SHADER_STAGE_TASK_BIT_EXT"

	^ 64
]

{ #category : 'generated' }
VkShaderStage class >> tessellationControlBit [
	"VK_SHADER_STAGE_TESSELLATION_CONTROL_BIT"

	^ 2
]

{ #category : 'generated' }
VkShaderStage class >> tessellationEvaluationBit [
	"VK_SHADER_STAGE_TESSELLATION_EVALUATION_BIT"

	^ 4
]

{ #category : 'generated' }
VkShaderStage class >> vertexBit [
	"VK_SHADER_STAGE_VERTEX_BIT"

	^ 1
]
