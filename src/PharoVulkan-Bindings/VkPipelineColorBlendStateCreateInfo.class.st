"
VkPipelineColorBlendStateCreateInfo: how the fragments of every colour attachment are combined with what is already in them — the run of per-attachment states, the logic operation that can replace blending, and the four blend constants. Declared field by field, so uFFI computes the eleven offsets of its fifty-six bytes.

VkGraphicsPipeline class >> colorBlendState is the one writer: it allocates the attachment run, writes it and points the state at it. The state owns that run, so freeColorBlendState: frees the run and nulls the field before freeing the state's own store. initializeConstantFields stamps sType, the only field fixed by the type. colorBlendRows decodes it for the Colour blend tab and nests the attachment's own report where the run is there.

Layout: The logic operation flag and its operation are a pair at twenty and twenty-four, the attachment count follows at twenty-eight and the run pointer re-aligns to thirty-two. The blend constants are one array of four floats at forty, which makes fifty-six bytes. blendConstantRed and its three siblings read and write one component of it.
"
Class {
	#name : 'VkPipelineColorBlendStateCreateInfo',
	#superclass : 'VkStructure',
	#classVars : [
		'OFFSET_ATTACHMENTCOUNT',
		'OFFSET_BLENDCONSTANTS',
		'OFFSET_FLAGS',
		'OFFSET_LOGICOP',
		'OFFSET_LOGICOPENABLE',
		'OFFSET_PATTACHMENTS',
		'OFFSET_PNEXT',
		'OFFSET_STYPE'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'generated' }
VkPipelineColorBlendStateCreateInfo class >> fieldsDesc [
	^ #(
		int32 sType;
		void* pNext;
		uint32 flags;
		uint32 logicOpEnable;
		int32 logicOp;
		uint32 attachmentCount;
		VkPipelineColorBlendAttachmentState* pAttachments;
		Float_4 blendConstants )
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> attachmentCount [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_ATTACHMENTCOUNT
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> attachmentCount: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_ATTACHMENTCOUNT put: anObject
]

{ #category : 'accessing' }
VkPipelineColorBlendStateCreateInfo >> blendConstantAlpha [
	^ handle floatAt: OFFSET_BLENDCONSTANTS + 12
]

{ #category : 'accessing' }
VkPipelineColorBlendStateCreateInfo >> blendConstantAlpha: aNumber [
	handle floatAt: OFFSET_BLENDCONSTANTS + 12 put: aNumber
]

{ #category : 'accessing' }
VkPipelineColorBlendStateCreateInfo >> blendConstantBlue [
	^ handle floatAt: OFFSET_BLENDCONSTANTS + 8
]

{ #category : 'accessing' }
VkPipelineColorBlendStateCreateInfo >> blendConstantBlue: aNumber [
	handle floatAt: OFFSET_BLENDCONSTANTS + 8 put: aNumber
]

{ #category : 'accessing' }
VkPipelineColorBlendStateCreateInfo >> blendConstantGreen [
	^ handle floatAt: OFFSET_BLENDCONSTANTS + 4
]

{ #category : 'accessing' }
VkPipelineColorBlendStateCreateInfo >> blendConstantGreen: aNumber [
	handle floatAt: OFFSET_BLENDCONSTANTS + 4 put: aNumber
]

{ #category : 'accessing' }
VkPipelineColorBlendStateCreateInfo >> blendConstantRed [
	^ handle floatAt: OFFSET_BLENDCONSTANTS
]

{ #category : 'accessing' }
VkPipelineColorBlendStateCreateInfo >> blendConstantRed: aNumber [
	handle floatAt: OFFSET_BLENDCONSTANTS put: aNumber
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> blendConstants [
	"This method was automatically generated"
	^(FFIArray ofType: #FFIFloat32 size: 4) fromHandle: (handle copyFrom: OFFSET_BLENDCONSTANTS to: OFFSET_BLENDCONSTANTS + 15)
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> blendConstants: anObject [
	"This method was automatically generated"
	handle replaceFrom: OFFSET_BLENDCONSTANTS to: OFFSET_BLENDCONSTANTS + 15 with: anObject getHandle startingAt: 1
]

{ #category : 'accessing' }
VkPipelineColorBlendStateCreateInfo >> colorBlendRows [
	"What this state asks for, rather than where its fields sit: how many attachments the run
	 holds, whether the run is given, and whether a logic operation replaces blending. Where
	 the run is there, the attachment's own report is nested in, because the attachment decodes
	 its own fields and this state would only restate them. Read only, so a view built from
	 this leaves the store alone."

	| rows |
	rows := Dictionary new
		        at: #attachmentCount put: self attachmentCount;
		        at: #attachmentRunGiven put: self pAttachments isNull not;
		        at: #logicOperation put: self logicOpEnable ~= 0;
		        yourself.
	self pAttachments isNull ifTrue: [ ^ rows ].
	^ rows
		  addAll:
			  (VkPipelineColorBlendAttachmentState fromHandle:
				   self pAttachments getHandle) blendAttachmentRows;
		  yourself
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> flags [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_FLAGS
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> flags: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_FLAGS put: anObject
]

{ #category : 'initialization' }
VkPipelineColorBlendStateCreateInfo >> initializeConstantFields [

	self sType: VkStructureType pipelineColorBlendStateCreateInfo
]

{ #category : 'inspector' }
VkPipelineColorBlendStateCreateInfo >> inspectorColorBlend: aBuilder [
	"What this state asks the driver for, rather than where the fields sit: the Layout and
	 Fields tabs answer that. The attachment's own rows show only where the run is there, so a
	 state whose run has been given back shows the three rows it can still answer. The rows
	 come from colorBlendRows, which only reads, so opening the tab changes nothing."

	<inspectorPresentationOrder: 30 title: 'Colour blend'>
	| rows items |
	rows := self colorBlendRows.
	items := OrderedCollection new
		         add: {
				         'Attachments'.
				         (rows at: #attachmentCount) };
		         add: {
				         'Attachment run given'.
				         (rows at: #attachmentRunGiven) };
		         add: {
				         'Logic operation'.
				         (rows at: #logicOperation) };
		         yourself.
	(rows includesKey: #blending) ifTrue: [
			items
				add: {
						'Blending'.
						(rows at: #blending) };
				add: {
						'Channels written'.
						(rows at: #colorWriteMaskNames) } ].
	^ PVFactRow
		  tableOf: (items collect: [ :each |
				   PVFactRow name: each first value: each second ])
		  nameColumn: 'Asks for'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> logicOp [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_LOGICOP
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> logicOp: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_LOGICOP put: anObject
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> logicOpEnable [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_LOGICOPENABLE
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> logicOpEnable: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_LOGICOPENABLE put: anObject
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> pAttachments [
	"This method was automatically generated"
	^VkPipelineColorBlendAttachmentState fromHandle: (handle pointerAt: OFFSET_PATTACHMENTS)
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> pAttachments: anObject [
	"This method was automatically generated"
	handle pointerAt: OFFSET_PATTACHMENTS put: anObject getHandle.
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> pNext [
	"This method was automatically generated"
	^ExternalData fromHandle: (handle pointerAt: OFFSET_PNEXT) type: ExternalType void asPointerType
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> pNext: anObject [
	"This method was automatically generated"
	handle pointerAt: OFFSET_PNEXT put: anObject getHandle.
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> sType [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_STYPE
]

{ #category : 'accessing - structure variables' }
VkPipelineColorBlendStateCreateInfo >> sType: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_STYPE put: anObject
]
