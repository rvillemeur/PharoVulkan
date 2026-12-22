"
VkPushConstantRange: one span of the push-constant block, the stages that read it and where it starts and ends, counted in bytes. Three four-byte fields, so the structure is twelve bytes.

VkPipelineLayout class >> pushConstantRangeOfBytes:stages: is its one writer. This project pushes a single four-by-four matrix of sixty-four bytes into the vertex stage, which is one range starting at zero, and the layout the range is given to owns it: the range is freed with the layout rather than by the caller.
"
Class {
	#name : 'VkPushConstantRange',
	#superclass : 'VkStructure',
	#classVars : [
		'OFFSET_OFFSET',
		'OFFSET_SIZE',
		'OFFSET_STAGEFLAGS'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'field definition' }
VkPushConstantRange class >> fieldsDesc [
	"Which shader stages read the range, and the span of the push-constant block they read,
	 both counted in bytes from the start of the block. Three four-byte words, so the structure
	 runs to twelve bytes."

	^ #(
		uint32 stageFlags;
		uint32 offset;
		uint32 size
	)
]

{ #category : 'accessing - structure variables' }
VkPushConstantRange >> offset [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_OFFSET
]

{ #category : 'accessing - structure variables' }
VkPushConstantRange >> offset: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_OFFSET put: anObject
]

{ #category : 'accessing' }
VkPushConstantRange >> size [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_SIZE
]

{ #category : 'accessing' }
VkPushConstantRange >> size: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_SIZE put: anObject
]

{ #category : 'accessing - structure variables' }
VkPushConstantRange >> stageFlags [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_STAGEFLAGS
]

{ #category : 'accessing - structure variables' }
VkPushConstantRange >> stageFlags: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_STAGEFLAGS put: anObject
]
