"
Which of a device's pipeline slots a command or a subpass means. graphics is zero, so a zeroed subpass description already asks for it. VkCommandBuffer still passes the two values inline to vkCmdBindPipeline and vkCmdBindDescriptorSets.
"
Class {
	#name : 'VkPipelineBindPoint',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkPipelineBindPoint class >> compute [
	"VK_PIPELINE_BIND_POINT_COMPUTE"

	^ 1
]

{ #category : 'generated' }
VkPipelineBindPoint class >> dataGraphARM [
	"VK_PIPELINE_BIND_POINT_DATA_GRAPH_ARM"

	^ 1000507000
]

{ #category : 'generated' }
VkPipelineBindPoint class >> executionGraphAMDX [
	"VK_PIPELINE_BIND_POINT_EXECUTION_GRAPH_AMDX"

	^ 1000134000
]

{ #category : 'generated' }
VkPipelineBindPoint class >> graphics [
	"VK_PIPELINE_BIND_POINT_GRAPHICS"

	^ 0
]

{ #category : 'generated' }
VkPipelineBindPoint class >> rayTracingKHR [
	"VK_PIPELINE_BIND_POINT_RAY_TRACING_KHR"

	^ 1000165000
]

{ #category : 'generated' }
VkPipelineBindPoint class >> subpassShadingHUAWEI [
	"VK_PIPELINE_BIND_POINT_SUBPASS_SHADING_HUAWEI"

	^ 1000369003
]
