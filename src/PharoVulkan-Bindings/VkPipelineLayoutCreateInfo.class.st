"
The request vkCreatePipelineLayout reads: the descriptor set layouts a pipeline binds, as a count and a pointer at a run of handles, and the push constant ranges it declares, as a count and a pointer at a run of VkPushConstantRange. Neither run can be declared as a field, because uFFI in this image has no array field, so each is written by its caller and only pointed at from here: VkPipelineLayout class >> setLayoutsOutsideObjectMemory: lays out the handles by the stride VkPipelineLayout names, and pushConstantRangeOfBytes:stages: builds the one range this project declares.

VkPipelineLayout class >> createInfoForSetLayouts:count:pushConstantRange: is its one writer, and pipelineLayoutRows is what the Pipeline layout tab reads. A layout with no push constant range leaves both of its push constant fields as the zeroed block left them.
"
Class {
	#name : 'VkPipelineLayoutCreateInfo',
	#superclass : 'VkStructure',
	#classVars : [
		'OFFSET_FLAGS',
		'OFFSET_PNEXT',
		'OFFSET_PPUSHCONSTANTRANGES',
		'OFFSET_PSETLAYOUTS',
		'OFFSET_PUSHCONSTANTRANGECOUNT',
		'OFFSET_SETLAYOUTCOUNT',
		'OFFSET_STYPE'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'field definition' }
VkPipelineLayoutCreateInfo class >> fieldsDesc [
	"The request vkCreatePipelineLayout reads. The descriptor set layouts and the push constant
	 ranges are each a count and a pointer at a run, so neither can be declared as an array
	 field: uFFI in this image has no array field, and both runs are written by their caller
	 and only pointed at from here."

	^ #(
		int32 sType;
		void* pNext;
		uint32 flags;
		uint32 setLayoutCount;
		void* pSetLayouts;
		uint32 pushConstantRangeCount;
		void* pPushConstantRanges
	)
]

{ #category : 'constants' }
VkPipelineLayoutCreateInfo class >> setLayoutByteCount [
	"A descriptor set layout entry is one handle wide. The run this request points at has no
	 field specification to read a width from, because uFFI in this image cannot declare an
	 array field, so the stride is named by the structure that declares the pointer."

	^ ExternalAddress wordSize
]

{ #category : 'accessing - structure variables' }
VkPipelineLayoutCreateInfo >> flags [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_FLAGS
]

{ #category : 'accessing - structure variables' }
VkPipelineLayoutCreateInfo >> flags: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_FLAGS put: anObject
]

{ #category : 'initialization' }
VkPipelineLayoutCreateInfo >> initializeConstantFields [
	"The structure type is the only field fixed by the type. The counts and the pointers stay
	 as the zeroed block left them, which reads as a layout with no descriptor set and no push
	 constant range."

	self sType: VkStructureType pipelineLayoutCreateInfo
]

{ #category : 'inspector' }
VkPipelineLayoutCreateInfo >> inspectorPipelineLayout: aBuilder [
	"What the driver is asked to declare, rather than where the fields sit: the Layout and
	 Fields tabs answer that. The rows come from pipelineLayoutRows, which reads the store and
	 the two runs through the named stride, so opening the tab changes nothing and no handle is
	 dereferenced."

	<inspectorPresentationOrder: 30 title: 'Pipeline layout'>
	| rows |
	rows := self pipelineLayoutRows.
	^ PVFactRow
		  tableOf: {
				  (PVFactRow
					   name: 'Descriptor set layouts'
					   value: (rows at: #setLayoutCount)).
				  (PVFactRow
					   name: 'Set layout handles set'
					   value: (rows at: #setLayoutsSet)).
				  (PVFactRow
					   name: 'Push constant ranges'
					   value: (rows at: #pushConstantRangeCount)).
				  (PVFactRow
					   name: 'Push constant bytes'
					   value: (rows at: #pushConstantBytes)).
				  (PVFactRow
					   name: 'Push constant stages'
					   value: (rows at: #pushConstantStages)) }
		  nameColumn: 'Declares'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'accessing - structure variables' }
VkPipelineLayoutCreateInfo >> pNext [
	"This method was automatically generated"
	^ExternalData fromHandle: (handle pointerAt: OFFSET_PNEXT) type: ExternalType void asPointerType
]

{ #category : 'accessing - structure variables' }
VkPipelineLayoutCreateInfo >> pNext: anObject [
	"This method was automatically generated"
	handle pointerAt: OFFSET_PNEXT put: anObject getHandle.
]

{ #category : 'accessing - structure variables' }
VkPipelineLayoutCreateInfo >> pPushConstantRanges [
	"This method was automatically generated"
	^ExternalData fromHandle: (handle pointerAt: OFFSET_PPUSHCONSTANTRANGES) type: ExternalType void asPointerType
]

{ #category : 'accessing - structure variables' }
VkPipelineLayoutCreateInfo >> pPushConstantRanges: anObject [
	"This method was automatically generated"
	handle pointerAt: OFFSET_PPUSHCONSTANTRANGES put: anObject getHandle.
]

{ #category : 'accessing - structure variables' }
VkPipelineLayoutCreateInfo >> pSetLayouts [
	"This method was automatically generated"
	^ExternalData fromHandle: (handle pointerAt: OFFSET_PSETLAYOUTS) type: ExternalType void asPointerType
]

{ #category : 'accessing - structure variables' }
VkPipelineLayoutCreateInfo >> pSetLayouts: anObject [
	"This method was automatically generated"
	handle pointerAt: OFFSET_PSETLAYOUTS put: anObject getHandle.
]

{ #category : 'reporting' }
VkPipelineLayoutCreateInfo >> pipelineLayoutRows [
	"What this request declares: how many descriptor set layouts it binds and whether each
	 handle in the run is set, and the push constant range, read through the pointer where
	 there is one. A request declaring no range answers no bytes and no stages rather than
	 reading whatever lies at address zero. Read only, so the tab leaves the store alone."

	| range |
	range := self pushConstantRange.
	^ Dictionary new
		  at: #setLayoutCount put: self setLayoutCount;
		  at: #setLayoutsSet put: self setLayoutHandlesSet;
		  at: #pushConstantRangeCount put: self pushConstantRangeCount;
		  at: #pushConstantBytes
		  put: (range ifNil: [ 0 ] ifNotNil: [ range size ]);
		  at: #pushConstantStages
		  put: (range ifNil: [ 0 ] ifNotNil: [ range stageFlags ]);
		  yourself
]

{ #category : 'accessing' }
VkPipelineLayoutCreateInfo >> pushConstantRange [
	"The first push constant range of the run this request points at, as the structure it is,
	 or nil where the request declares none. Only one range is read: no pipeline of this
	 project declares a second, and a reader asking for one would dereference past the run."

	(self pushConstantRangeCount = 0 or: [ self pPushConstantRanges isNull ])
		ifTrue: [ ^ nil ].
	^ VkPushConstantRange fromHandle: self pPushConstantRanges getHandle
]

{ #category : 'accessing - structure variables' }
VkPipelineLayoutCreateInfo >> pushConstantRangeCount [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_PUSHCONSTANTRANGECOUNT
]

{ #category : 'accessing - structure variables' }
VkPipelineLayoutCreateInfo >> pushConstantRangeCount: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_PUSHCONSTANTRANGECOUNT put: anObject
]

{ #category : 'accessing - structure variables' }
VkPipelineLayoutCreateInfo >> sType [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_STYPE
]

{ #category : 'accessing - structure variables' }
VkPipelineLayoutCreateInfo >> sType: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_STYPE put: anObject
]

{ #category : 'accessing - structure variables' }
VkPipelineLayoutCreateInfo >> setLayoutCount [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_SETLAYOUTCOUNT
]

{ #category : 'accessing - structure variables' }
VkPipelineLayoutCreateInfo >> setLayoutCount: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_SETLAYOUTCOUNT put: anObject
]

{ #category : 'accessing' }
VkPipelineLayoutCreateInfo >> setLayoutHandlesSet [
	"Whether each descriptor set layout handle in the run this request points at is set, one
	 boolean per layout the request names. The run is a block of handles with no field
	 specification, so it is read by the stride this class names rather than by an offset
	 counted here. A request pointing nowhere answers none, so a reader is never shown a handle
	 read from address zero."

	self pSetLayouts isNull ifTrue: [ ^ #(  ) ].
	^ (1 to: self setLayoutCount) collect: [ :index |
		  (self pSetLayouts getHandle pointerAt:
			   index - 1 * self class setLayoutByteCount + 1) isNull not ]
]
