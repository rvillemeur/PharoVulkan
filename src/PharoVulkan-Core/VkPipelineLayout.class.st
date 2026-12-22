"
Vulkan pipeline layout. Combines descriptor set layouts and optional push constant ranges into a VkPipelineLayout_H used when creating pipelines. Key method: initializeOn:setLayouts:.
"
Class {
	#name : 'VkPipelineLayout',
	#superclass : 'Object',
	#instVars : [
		'handle',
		'device',
		'setLayouts',
		'pushConstantRange'
	],
	#category : 'PharoVulkan-Core-Resources',
	#package : 'PharoVulkan-Core',
	#tag : 'Resources'
}

{ #category : 'instance creation' }
VkPipelineLayout class >> createInfoForSetLayouts: aSetLayoutRun count: anInteger pushConstantRange: aRangeOrNil [
	"The request vkCreatePipelineLayout reads, over the run of descriptor set layout handles
	 the caller wrote. A layout with no push constant range leaves the count and the pointer
	 as the zeroed block left them. The caller frees getHandle, the run and the range."

	| info |
	info := VkPipelineLayoutCreateInfo externalInstance.
	info
		setLayoutCount: anInteger;
		pSetLayouts: aSetLayoutRun.
	aRangeOrNil ifNotNil: [
		info
			pushConstantRangeCount: self pushConstantRangesPerLayout;
			pPushConstantRanges: aRangeOrNil getHandle ].
	^ info
]

{ #category : 'instance creation' }
VkPipelineLayout class >> handleForCreateInfo: aCreateInfo on: aDevice [
	"The one call to vkCreatePipelineLayout in the project. The out parameter is freed
	 whichever way the call goes, and the result is checked before the handle is read: reading
	 it after a failed call would dereference whatever the out parameter held."

	| out result |
	out := ExternalAddress allocate: ExternalAddress wordSize.
	^ [
	  result := Vk
		            createPipelineLayout: aDevice handle
		            createInfo: aCreateInfo getHandle
		            allocator: ExternalAddress null
		            pipelineLayoutOut: out.
	  Vk checkResult: result.
	  VkPipelineLayout_H fromHandle: (out pointerAt: 1) ] ensure: [ out free ]
]

{ #category : 'factory' }
VkPipelineLayout class >> on: aDevice setLayouts: layouts [
    ^ self new initializeOn: aDevice setLayouts: layouts
]

{ #category : 'factory' }
VkPipelineLayout class >> on: aDevice setLayouts: layouts pushConstantRange: aRangeOrNil [
	"A layout carrying one push constant range, built with pushConstantRangeOfBytes:stages:.
	 The layout takes the range over and frees it with itself."

	^ self new
		  initializeOn: aDevice
		  setLayouts: layouts
		  pushConstantRange: aRangeOrNil
]

{ #category : 'constants' }
VkPipelineLayout class >> pushConstantOffset [
	"The push constant block starts at the beginning of the range every pipeline here
	 declares: one range holds one structure, so nothing precedes it."

	^ 0
]

{ #category : 'instance creation' }
VkPipelineLayout class >> pushConstantRangeOfBytes: anInteger stages: aStageMask [
	"The one push constant range a pipeline of this project declares: it starts at the
	 beginning of the block and runs for the bytes the shader reads. The caller frees
	 getHandle."

	| range |
	range := VkPushConstantRange externalInstance.
	range
		stageFlags: aStageMask;
		offset: self pushConstantOffset;
		size: anInteger.
	^ range
]

{ #category : 'constants' }
VkPipelineLayout class >> pushConstantRangesPerLayout [
	"One range: a pipeline of this project pushes a single structure, read by one stage."

	^ 1
]

{ #category : 'constants' }
VkPipelineLayout class >> setLayoutByteCount [
	"Delegates so the stride has one home: the run is laid out for the create info structure
	 that points at it, and that structure names the width of an entry."

	^ VkPipelineLayoutCreateInfo setLayoutByteCount
]

{ #category : 'instance creation' }
VkPipelineLayout class >> setLayoutsOutsideObjectMemory: aCollectionOfSetLayouts [
	"The descriptor set layout handles as the run the request points at, outside object memory
	 so the garbage collector cannot move them while the driver reads them. The caller owns the
	 block and must free it."

	| run |
	run := ExternalAddress allocate:
		       aCollectionOfSetLayouts size * self setLayoutByteCount.
	aCollectionOfSetLayouts doWithIndex: [ :each :index |
		run
			pointerAt: index - 1 * self setLayoutByteCount + 1
			put: each handle getHandle ].
	^ run
]

{ #category : 'lifecycle' }
VkPipelineLayout >> create [
	"The layout the pipelines are created against. The descriptor set layout handles are laid
	 out in a run outside object memory, because the garbage collector must not move them
	 while the driver reads them, and the run is freed whichever way the creation goes. The
	 push constant range, where there is one, stays allocated for as long as the layout does:
	 the driver copies it here, but a reader of the layout can still ask what it declared."

	| setsBuf info |
	setsBuf := self class setLayoutsOutsideObjectMemory: setLayouts.
	handle := [
	          info := self class
		                  createInfoForSetLayouts: setsBuf
		                  count: setLayouts size
		                  pushConstantRange: pushConstantRange.
	          [ self class handleForCreateInfo: info on: device ] ensure: [
		          info getHandle free ] ] ensure: [ setsBuf free ]
]

{ #category : 'lifecycle' }
VkPipelineLayout >> destroy [

	handle ifNotNil: [
			Vk
				destroyPipelineLayout: device handle
				pipelineLayout: handle
				allocator: ExternalAddress null.
			handle invalidate.
			handle := nil ].
	pushConstantRange ifNotNil: [
			pushConstantRange getHandle free.
			pushConstantRange := nil ]
]

{ #category : 'accessing' }
VkPipelineLayout >> handle [
    ^ handle
]

{ #category : 'accessing' }
VkPipelineLayout >> hasPushConstantRange [
	"Whether this layout declares a push constant range, which is what a pipeline created
	 against it asks before it records a push."

	^ pushConstantRange notNil
]

{ #category : 'initialization' }
VkPipelineLayout >> initializeOn: aDevice setLayouts: layouts [
	"A layout declaring no push constant range, which is what every compute path and the
	 triangle ask for."

	^ self initializeOn: aDevice setLayouts: layouts pushConstantRange: nil
]

{ #category : 'initialization' }
VkPipelineLayout >> initializeOn: aDevice setLayouts: layouts pushConstantRange: aRangeOrNil [
	"The range, where there is one, becomes the layout's: it is freed with the layout rather
	 than by the caller, so a reader can still ask the layout what it declared."

	device := aDevice.
	setLayouts := layouts.
	pushConstantRange := aRangeOrNil.
	self create
]
