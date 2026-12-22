"
VkPipelineDepthStencilStateCreateInfo: whether a pipeline tests and writes depth, which comparison it makes, and the stencil state it ignores. Declared field by field, so uFFI computes the offsets; the two embedded VkStencilOpState are twenty-eight bytes each, which puts the two depth bounds at ninety-six and one hundred and makes the structure one hundred and four bytes.

VkGraphicsPipeline is the one writer. initializeConstantFields stamps sType, the only field fixed by the type. A pipeline with no depth attachment is given no state at all rather than a disabled one, which is what the colour-only passes of this project do.
"
Class {
	#name : 'VkPipelineDepthStencilStateCreateInfo',
	#superclass : 'VkStructure',
	#classVars : [
		'OFFSET_BACK',
		'OFFSET_DEPTHBOUNDSTESTENABLE',
		'OFFSET_DEPTHCOMPAREOP',
		'OFFSET_DEPTHTESTENABLE',
		'OFFSET_DEPTHWRITEENABLE',
		'OFFSET_FLAGS',
		'OFFSET_FRONT',
		'OFFSET_MAXDEPTHBOUNDS',
		'OFFSET_MINDEPTHBOUNDS',
		'OFFSET_PNEXT',
		'OFFSET_STENCILTESTENABLE',
		'OFFSET_STYPE'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'field definition' }
VkPipelineDepthStencilStateCreateInfo class >> fieldsDesc [
	"The registry's order. The four VkBool32 enable fields and the comparison are four bytes
	 each, the two VkStencilOpState are twenty-eight bytes each and embedded rather than
	 pointed at, and the two bounds are floats, so uFFI lays the structure out to one hundred
	 and four bytes."

	^ #(
		int32 sType;
		void* pNext;
		uint32 flags;
		uint32 depthTestEnable;
		uint32 depthWriteEnable;
		int32 depthCompareOp;
		uint32 depthBoundsTestEnable;
		uint32 stencilTestEnable;
		VkStencilOpState front;
		VkStencilOpState back;
		float minDepthBounds;
		float maxDepthBounds
	)
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> back [
	"This method was automatically generated"
	^ VkStencilOpState fromHandle: (handle referenceStructAt: OFFSET_BACK length: VkStencilOpState byteSize)
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> back: anObject [
	"This method was automatically generated"
	handle structAt: OFFSET_BACK put: anObject getHandle length: VkStencilOpState byteSize
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> depthBoundsTestEnable [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_DEPTHBOUNDSTESTENABLE
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> depthBoundsTestEnable: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_DEPTHBOUNDSTESTENABLE put: anObject
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> depthCompareOp [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_DEPTHCOMPAREOP
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> depthCompareOp: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_DEPTHCOMPAREOP put: anObject
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> depthTestEnable [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_DEPTHTESTENABLE
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> depthTestEnable: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_DEPTHTESTENABLE put: anObject
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> depthWriteEnable [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_DEPTHWRITEENABLE
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> depthWriteEnable: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_DEPTHWRITEENABLE put: anObject
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> flags [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_FLAGS
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> flags: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_FLAGS put: anObject
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> front [
	"This method was automatically generated"
	^ VkStencilOpState fromHandle: (handle referenceStructAt: OFFSET_FRONT length: VkStencilOpState byteSize)
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> front: anObject [
	"This method was automatically generated"
	handle structAt: OFFSET_FRONT put: anObject getHandle length: VkStencilOpState byteSize
]

{ #category : 'initialization' }
VkPipelineDepthStencilStateCreateInfo >> initializeConstantFields [
	self sType: VkStructureType pipelineDepthStencilStateCreateInfo
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> maxDepthBounds [
	"This method was automatically generated"
	^handle floatAt: OFFSET_MAXDEPTHBOUNDS
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> maxDepthBounds: anObject [
	"This method was automatically generated"
	handle floatAt: OFFSET_MAXDEPTHBOUNDS put: anObject
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> minDepthBounds [
	"This method was automatically generated"
	^handle floatAt: OFFSET_MINDEPTHBOUNDS
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> minDepthBounds: anObject [
	"This method was automatically generated"
	handle floatAt: OFFSET_MINDEPTHBOUNDS put: anObject
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> pNext [
	"This method was automatically generated"
	^ExternalData fromHandle: (handle pointerAt: OFFSET_PNEXT) type: ExternalType void asPointerType
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> pNext: anObject [
	"This method was automatically generated"
	handle pointerAt: OFFSET_PNEXT put: anObject getHandle.
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> sType [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_STYPE
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> sType: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_STYPE put: anObject
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> stencilTestEnable [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_STENCILTESTENABLE
]

{ #category : 'accessing - structure variables' }
VkPipelineDepthStencilStateCreateInfo >> stencilTestEnable: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_STENCILTESTENABLE put: anObject
]
