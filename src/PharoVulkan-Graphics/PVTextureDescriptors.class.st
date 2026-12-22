"
The checkerboard of the textured letter F as the device holds it, and the one descriptor set its fragment half reads it through: an image of every level the device can build by linear blits, uploaded from a PVCheckerTexture through a staging buffer and filled down its chain on the GPU, a VkSampler over those levels, the set layout the pipeline is created against, the pool and the set. on:texture: builds all of it; setLayouts answers what the pipeline needs, recordBindInto:layout: binds the set before a draw, hasMipChain says whether every level of the texture is held, so a probe of a small level can skip where it is not, and destroy releases everything in reverse order. lifecycleReport and inspectorLifecycle: show what is still held.
"
Class {
	#name : 'PVTextureDescriptors',
	#superclass : 'Object',
	#instVars : [
		'device',
		'texture',
		'image',
		'sampler',
		'setLayout',
		'pool',
		'set'
	],
	#category : 'PharoVulkan-Graphics-Textures',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Textures'
}

{ #category : 'instance creation' }
PVTextureDescriptors class >> on: aVkContext texture: aCheckerTexture [
	^ self new initializeOn: aVkContext texture: aCheckerTexture
]

{ #category : 'constants' }
PVTextureDescriptors class >> setsPerDrawing [
	"A drawing that samples is bound through one descriptor set, so its pool gives out one."

	^ 1
]

{ #category : 'constants' }
PVTextureDescriptors class >> texturesPerSet [
	"The set holds the checkerboard alone: one combined image sampler."

	^ 1
]

{ #category : 'releasing' }
PVTextureDescriptors >> destroy [
	"Reverse creation order, each slot nilled so a second call is safe. The pool frees its set,
	 so the set is only let go of. The texture is Pharo bytes and holds nothing the device gave."

	set := nil.
	pool ifNotNil: [
		pool destroy.
		pool := nil ].
	setLayout ifNotNil: [
		setLayout destroy.
		setLayout := nil ].
	sampler ifNotNil: [
		sampler destroy.
		sampler := nil ].
	image ifNotNil: [
		image destroy.
		image := nil ]
]

{ #category : 'testing' }
PVTextureDescriptors >> hasMipChain [
	"A device that cannot blit this format linearly is given one level, and a probe that reads
	 a small level would then read the first one instead."

	^ image levelCount = texture class levelCount
]

{ #category : 'initialization' }
PVTextureDescriptors >> initializeOn: aVkContext texture: aCheckerTexture [
	device := aVkContext device.
	texture := aCheckerTexture.
	self uploadImageOn: aVkContext.
	sampler := VkSampler on: device levels: image levelCount.
	setLayout := VkDescriptorSetLayout on: device.
	setLayout
		addCombinedImageSamplerBinding: PVTexturedFShaders checkerBinding
		stageFlags: VkShaderStage fragmentBit.
	setLayout create.
	pool := VkDescriptorPool
		        on: device
		        maxSets: self class setsPerDrawing
		        descriptorCount: self class texturesPerSet
		        type: VkDescriptorType combinedImageSampler.
	set := pool allocateSet: setLayout.
	set
		updateCombinedImageSampler: sampler
		view: image view
		atBinding: PVTexturedFShaders checkerBinding
]

{ #category : 'inspector' }
PVTextureDescriptors >> inspectorLifecycle: aBuilder [
	"What the descriptors still hold of what the device gave out. Only reads."

	<inspectorPresentationOrder: 10 title: 'Lifecycle'>
	^ PVFactRow
		  tableOf: (self lifecycleReport collect: [ :each |
				   PVFactRow name: each key value: each value ])
		  nameColumn: 'Slot'
		  valueColumn: 'Held'
		  in: aBuilder
]

{ #category : 'accessing' }
PVTextureDescriptors >> levelCount [
	^ image levelCount
]

{ #category : 'reporting' }
PVTextureDescriptors >> lifecycleReport [
	"Each slot the device filled, paired with whether it is still held, read from the class's
	 own slots so one added later cannot be left out. The device and the texture are not owned."

	^ (self class allInstVarNames copyWithoutAll: #( #device #texture )) collect: [ :each |
		  each -> ((self instVarNamed: each)
			   ifNil: [ PVVertexScene releasedLabel ]
			   ifNotNil: [ PVVertexScene liveLabel ]) ]
]

{ #category : 'recording' }
PVTextureDescriptors >> recordBindInto: aCommandBuffer layout: aPipelineLayout [
	aCommandBuffer bindGraphicsDescriptorSets: { set } pipelineLayout: aPipelineLayout
]

{ #category : 'accessing' }
PVTextureDescriptors >> setLayouts [
	^ { setLayout }
]

{ #category : 'private' }
PVTextureDescriptors >> uploadImageOn: aVkContext [
	"The first level is copied in from a staging buffer, and the levels below it are filled
	 from it by the blits of the mip chain, which leave every level in shaderReadOnly. The
	 staging buffer, the region and the one-off pool are needed only until the queue is idle."

	| staging region commandPool |
	image := VkImage
		         on: device
		         format: texture class format
		         extent: texture class extent
		         usage: VkImageUsage transferSrcBit | VkImageUsage transferDstBit
			         | VkImageUsage sampledBit
		         levels: (VkImage
				          levelsToSample: texture class extent
				          format: texture class format
				          on: aVkContext physicalDevice).
	staging := VkBuffer
		           on: device
		           size: texture bytes size
		           usage: VkBufferUsage transferSrcBit.
	region := VkCommandBuffer regionForExtent: texture class extent.
	commandPool := device createCommandPool: aVkContext computeQueueFamily.
	[
	| buffer |
	staging copyFromByteArray: texture bytes.
	buffer := commandPool allocateBuffer.
	buffer begin.
	image transitionTo: VkImageLayout transferDstOptimal in: buffer.
	buffer
		recordCopyOfBuffer: staging
		toImage: image
		layout: VkImageLayout transferDstOptimal
		region: region.
	image recordMipChainIn: buffer.
	buffer end.
	aVkContext computeQueue submit: buffer andWait: true ] ensure: [
		commandPool destroy.
		region getHandle free.
		staging destroy ].
	image createView
]
