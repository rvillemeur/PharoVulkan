"
VkStencilOpState: how one face's stencil test behaves — the three operations it applies on failure, on success and on a depth failure, the comparison it makes, and its compare, write and reference masks. Seven four-byte fields, so the structure is twenty-eight bytes.

Nothing in this project writes a stencil operation. The structure exists because VkPipelineDepthStencilStateCreateInfo embeds two of them by value, and a short field list there would make uFFI lay the two depth bounds over the driver's stencil state. Both copies stay as the zeroed block left them, which is what a disabled stencil test reads as.
"
Class {
	#name : 'VkStencilOpState',
	#superclass : 'VkStructure',
	#classVars : [
		'OFFSET_COMPAREMASK',
		'OFFSET_COMPAREOP',
		'OFFSET_DEPTHFAILOP',
		'OFFSET_FAILOP',
		'OFFSET_PASSOP',
		'OFFSET_REFERENCE',
		'OFFSET_WRITEMASK'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'field definition' }
VkStencilOpState class >> fieldsDesc [
	"Four enumerations and three masks, every field four bytes wide and tightly packed, so the
	 structure runs to twenty-eight bytes. Nothing here writes a stencil operation: the two
	 copies embedded in VkPipelineDepthStencilStateCreateInfo stay as the zeroed block left
	 them, which is what a disabled stencil test reads as."

	^ #(
		int32 failOp;
		int32 passOp;
		int32 depthFailOp;
		int32 compareOp;
		uint32 compareMask;
		uint32 writeMask;
		uint32 reference
	)
]

{ #category : 'accessing - structure variables' }
VkStencilOpState >> compareMask [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_COMPAREMASK
]

{ #category : 'accessing - structure variables' }
VkStencilOpState >> compareMask: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_COMPAREMASK put: anObject
]

{ #category : 'accessing - structure variables' }
VkStencilOpState >> compareOp [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_COMPAREOP
]

{ #category : 'accessing - structure variables' }
VkStencilOpState >> compareOp: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_COMPAREOP put: anObject
]

{ #category : 'accessing - structure variables' }
VkStencilOpState >> depthFailOp [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_DEPTHFAILOP
]

{ #category : 'accessing - structure variables' }
VkStencilOpState >> depthFailOp: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_DEPTHFAILOP put: anObject
]

{ #category : 'accessing - structure variables' }
VkStencilOpState >> failOp [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_FAILOP
]

{ #category : 'accessing - structure variables' }
VkStencilOpState >> failOp: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_FAILOP put: anObject
]

{ #category : 'accessing - structure variables' }
VkStencilOpState >> passOp [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_PASSOP
]

{ #category : 'accessing - structure variables' }
VkStencilOpState >> passOp: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_PASSOP put: anObject
]

{ #category : 'accessing - structure variables' }
VkStencilOpState >> reference [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_REFERENCE
]

{ #category : 'accessing - structure variables' }
VkStencilOpState >> reference: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_REFERENCE put: anObject
]

{ #category : 'accessing - structure variables' }
VkStencilOpState >> writeMask [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_WRITEMASK
]

{ #category : 'accessing - structure variables' }
VkStencilOpState >> writeMask: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_WRITEMASK put: anObject
]
