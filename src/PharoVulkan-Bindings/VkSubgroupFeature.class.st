"
The operations a device supports between the invocations of a subgroup, VkSubgroupFeatureFlagBits, used to read the supportedOperations field of VkPhysicalDeviceSubgroupProperties.
"
Class {
	#name : 'VkSubgroupFeature',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkSubgroupFeature class >> arithmeticBit [
	"VK_SUBGROUP_FEATURE_ARITHMETIC_BIT"

	^ 4
]

{ #category : 'generated' }
VkSubgroupFeature class >> ballotBit [
	"VK_SUBGROUP_FEATURE_BALLOT_BIT"

	^ 8
]

{ #category : 'generated' }
VkSubgroupFeature class >> basicBit [
	"VK_SUBGROUP_FEATURE_BASIC_BIT"

	^ 1
]

{ #category : 'generated' }
VkSubgroupFeature class >> clusteredBit [
	"VK_SUBGROUP_FEATURE_CLUSTERED_BIT"

	^ 64
]

{ #category : 'generated' }
VkSubgroupFeature class >> partitionedBitEXT [
	"VK_SUBGROUP_FEATURE_PARTITIONED_BIT_EXT"

	^ 256
]

{ #category : 'generated' }
VkSubgroupFeature class >> quadBit [
	"VK_SUBGROUP_FEATURE_QUAD_BIT"

	^ 128
]

{ #category : 'generated' }
VkSubgroupFeature class >> rotateBit [
	"VK_SUBGROUP_FEATURE_ROTATE_BIT"

	^ 512
]

{ #category : 'generated' }
VkSubgroupFeature class >> rotateClusteredBit [
	"VK_SUBGROUP_FEATURE_ROTATE_CLUSTERED_BIT"

	^ 1024
]

{ #category : 'generated' }
VkSubgroupFeature class >> shuffleBit [
	"VK_SUBGROUP_FEATURE_SHUFFLE_BIT"

	^ 16
]

{ #category : 'generated' }
VkSubgroupFeature class >> shuffleRelativeBit [
	"VK_SUBGROUP_FEATURE_SHUFFLE_RELATIVE_BIT"

	^ 32
]

{ #category : 'generated' }
VkSubgroupFeature class >> voteBit [
	"VK_SUBGROUP_FEATURE_VOTE_BIT"

	^ 2
]
