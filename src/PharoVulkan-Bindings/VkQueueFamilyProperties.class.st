"
Properties of one queue family on a physical device.
queueFlags is a bitmask — use VkQueueFlag computeBit to test for compute support.
Key methods: queueFlags, queueCount, supportsCompute.
"
Class {
	#name : 'VkQueueFamilyProperties',
	#superclass : 'VkStructure',
	#classVars : [
		'OFFSET_MINIMAGETRANSFERGRANULARITY',
		'OFFSET_QUEUECOUNT',
		'OFFSET_QUEUEFLAGS',
		'OFFSET_TIMESTAMPVALIDBITS'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'generated' }
VkQueueFamilyProperties class >> fieldsDesc [
	^ #(
		uint32 queueFlags;
		uint32 queueCount;
		uint32 timestampValidBits;
		VkExtent3D minImageTransferGranularity )
]

{ #category : 'accessing - structure variables' }
VkQueueFamilyProperties >> minImageTransferGranularity [
	"This method was automatically generated"
	^ VkExtent3D fromHandle: (handle referenceStructAt: OFFSET_MINIMAGETRANSFERGRANULARITY length: VkExtent3D byteSize)
]

{ #category : 'accessing - structure variables' }
VkQueueFamilyProperties >> minImageTransferGranularity: anObject [
	"This method was automatically generated"
	handle structAt: OFFSET_MINIMAGETRANSFERGRANULARITY put: anObject getHandle length: VkExtent3D byteSize
]

{ #category : 'accessing - structure variables' }
VkQueueFamilyProperties >> queueCount [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_QUEUECOUNT
]

{ #category : 'accessing - structure variables' }
VkQueueFamilyProperties >> queueCount: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_QUEUECOUNT put: anObject
]

{ #category : 'accessing - structure variables' }
VkQueueFamilyProperties >> queueFlags [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_QUEUEFLAGS
]

{ #category : 'accessing - structure variables' }
VkQueueFamilyProperties >> queueFlags: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_QUEUEFLAGS put: anObject
]

{ #category : 'testing' }
VkQueueFamilyProperties >> supportsCompute [
    "True when this queue family supports compute operations."
    ^ (self queueFlags bitAnd: VkQueueFlag computeBit) ~= 0
]

{ #category : 'accessing - structure variables' }
VkQueueFamilyProperties >> timestampValidBits [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_TIMESTAMPVALIDBITS
]

{ #category : 'accessing - structure variables' }
VkQueueFamilyProperties >> timestampValidBits: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_TIMESTAMPVALIDBITS put: anObject
]
