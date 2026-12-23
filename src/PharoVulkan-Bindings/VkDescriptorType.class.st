"
What a descriptor stands for. storageBuffer is what the compute shaders of this project read and write; combinedImageSampler is one descriptor carrying a sampler and an image view together, which a shader reads through a sampled image.
"
Class {
	#name : 'VkDescriptorType',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkDescriptorType class >> accelerationStructureKHR [
	"VK_DESCRIPTOR_TYPE_ACCELERATION_STRUCTURE_KHR"

	^ 1000150000
]

{ #category : 'generated' }
VkDescriptorType class >> accelerationStructureNV [
	"VK_DESCRIPTOR_TYPE_ACCELERATION_STRUCTURE_NV"

	^ 1000165000
]

{ #category : 'generated' }
VkDescriptorType class >> blockMatchImageQCOM [
	"VK_DESCRIPTOR_TYPE_BLOCK_MATCH_IMAGE_QCOM"

	^ 1000440001
]

{ #category : 'generated' }
VkDescriptorType class >> combinedImageSampler [
	"VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER"

	^ 1
]

{ #category : 'generated' }
VkDescriptorType class >> inlineUniformBlock [
	"VK_DESCRIPTOR_TYPE_INLINE_UNIFORM_BLOCK"

	^ 1000138000
]

{ #category : 'generated' }
VkDescriptorType class >> inputAttachment [
	"VK_DESCRIPTOR_TYPE_INPUT_ATTACHMENT"

	^ 10
]

{ #category : 'generated' }
VkDescriptorType class >> mutableEXT [
	"VK_DESCRIPTOR_TYPE_MUTABLE_EXT"

	^ 1000351000
]

{ #category : 'generated' }
VkDescriptorType class >> partitionedAccelerationStructureNV [
	"VK_DESCRIPTOR_TYPE_PARTITIONED_ACCELERATION_STRUCTURE_NV"

	^ 1000570000
]

{ #category : 'generated' }
VkDescriptorType class >> sampleWeightImageQCOM [
	"VK_DESCRIPTOR_TYPE_SAMPLE_WEIGHT_IMAGE_QCOM"

	^ 1000440000
]

{ #category : 'generated' }
VkDescriptorType class >> sampledImage [
	"VK_DESCRIPTOR_TYPE_SAMPLED_IMAGE"

	^ 2
]

{ #category : 'generated' }
VkDescriptorType class >> sampler [
	"VK_DESCRIPTOR_TYPE_SAMPLER"

	^ 0
]

{ #category : 'generated' }
VkDescriptorType class >> storageBuffer [
	"VK_DESCRIPTOR_TYPE_STORAGE_BUFFER"

	^ 7
]

{ #category : 'generated' }
VkDescriptorType class >> storageBufferDynamic [
	"VK_DESCRIPTOR_TYPE_STORAGE_BUFFER_DYNAMIC"

	^ 9
]

{ #category : 'generated' }
VkDescriptorType class >> storageImage [
	"VK_DESCRIPTOR_TYPE_STORAGE_IMAGE"

	^ 3
]

{ #category : 'generated' }
VkDescriptorType class >> storageTexelBuffer [
	"VK_DESCRIPTOR_TYPE_STORAGE_TEXEL_BUFFER"

	^ 5
]

{ #category : 'generated' }
VkDescriptorType class >> tensorARM [
	"VK_DESCRIPTOR_TYPE_TENSOR_ARM"

	^ 1000460000
]

{ #category : 'generated' }
VkDescriptorType class >> uniformBuffer [
	"VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER"

	^ 6
]

{ #category : 'generated' }
VkDescriptorType class >> uniformBufferDynamic [
	"VK_DESCRIPTOR_TYPE_UNIFORM_BUFFER_DYNAMIC"

	^ 8
]

{ #category : 'generated' }
VkDescriptorType class >> uniformTexelBuffer [
	"VK_DESCRIPTOR_TYPE_UNIFORM_TEXEL_BUFFER"

	^ 4
]
