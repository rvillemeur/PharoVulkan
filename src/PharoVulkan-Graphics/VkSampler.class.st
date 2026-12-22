"
A sampler: how the fragment half of the textured letter F reads its checkerboard. createInfoForLevels: is the one shape this project uses, linear in magnification, minification and between mip levels, clamped at the edges, across every level the texture holds; on:levels: creates one, and destroy releases it. Key methods: handle, levelCount, samplerRows, which inspectorSampler: shows.
"
Class {
	#name : 'VkSampler',
	#superclass : 'Object',
	#instVars : [
		'device',
		'handle',
		'levelCount'
	],
	#category : 'PharoVulkan-Graphics-Textures',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Textures'
}

{ #category : 'request' }
VkSampler class >> createInfoForLevels: aLevelCount [
	"Linear in all three modes, so a probe in the middle of a square reads that square and a
	 probe at a steep angle reads the mean the smaller levels hold, and clamped at the edges,
	 since a face shows the texture once and repeating it would blend the far edge into the
	 near one. The level of detail may reach the last level the image holds. The caller owns
	 the block and frees its handle."

	^ VkSamplerCreateInfo externalInstance
		  magFilter: VkFilter linear;
		  minFilter: VkFilter linear;
		  mipmapMode: VkSamplerMipmapMode linear;
		  addressModeU: VkSamplerAddressMode clampToEdge;
		  addressModeV: VkSamplerAddressMode clampToEdge;
		  addressModeW: VkSamplerAddressMode clampToEdge;
		  minLod: 0.0;
		  maxLod: aLevelCount asFloat;
		  yourself
]

{ #category : 'instance creation' }
VkSampler class >> on: aVkDevice levels: aLevelCount [
	^ self new initializeOn: aVkDevice levels: aLevelCount
]

{ #category : 'releasing' }
VkSampler >> destroy [
	"Safe to send twice: the slot is cleared, so a second teardown finds nothing to release."

	handle ifNotNil: [
		Vk
			destroySampler: device handle
			sampler: handle
			allocator: ExternalAddress null.
		handle invalidate.
		handle := nil ]
]

{ #category : 'accessing' }
VkSampler >> handle [
	^ handle
]

{ #category : 'private' }
VkSampler >> handleForCreateInfo: aCreateInfo [
	"The driver writes the new sampler handle into an out parameter, which is read before the
	 block holding it is freed."

	| out |
	out := ExternalAddress allocate: VkContext pointerSize.
	^ [
	  Vk checkResult: (Vk
			   createSampler: device handle
			   createInfo: aCreateInfo getHandle
			   allocator: ExternalAddress null
			   pSampler: out).
	  VkSampler_H fromHandle: (out pointerAt: 1) ] ensure: [ out free ]
]

{ #category : 'initialization' }
VkSampler >> initializeOn: aVkDevice levels: aLevelCount [
	"The create info is freed once the driver has read it: a sampler keeps no reference to the
	 request it was described by."

	| info |
	device := aVkDevice.
	levelCount := aLevelCount.
	info := self class createInfoForLevels: aLevelCount.
	handle := [ self handleForCreateInfo: info ] ensure: [ info getHandle free ]
]

{ #category : 'inspector' }
VkSampler >> inspectorSampler: aBuilder [
	"How this sampler reads a texture, from the request it is built with. Only reads."

	<inspectorPresentationOrder: 10 title: 'Sampler'>
	^ PVFactRow
		  tableOf: self samplerRows
		  nameColumn: 'Fact'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'accessing' }
VkSampler >> levelCount [
	^ levelCount
]

{ #category : 'private' }
VkSampler >> nameOf: aValue in: aConstantClass [
	"The selector of aConstantClass that answers aValue, so a row names the mode as the
	 binding does rather than as a number."

	^ (aConstantClass class selectors
		   detect: [ :each |
			   (aConstantClass class >> each) numArgs = 0 and: [
				   each ~= #constantProtocol and: [
					   (aConstantClass perform: each) = aValue ] ] ]
		   ifNone: [ ^ aValue printString ]) asString
]

{ #category : 'reporting' }
VkSampler >> samplerRows [
	"What the sampler was asked for, read from the very request it was built with, and whether
	 the handle is still held."

	| info |
	info := self class createInfoForLevels: (levelCount ifNil: [ 1 ]).
	^ [
	  {
		  (PVFactRow name: 'Magnification' value: (self nameOf: info magFilter in: VkFilter)).
		  (PVFactRow name: 'Minification' value: (self nameOf: info minFilter in: VkFilter)).
		  (PVFactRow
			   name: 'Between levels'
			   value: (self nameOf: info mipmapMode in: VkSamplerMipmapMode)).
		  (PVFactRow
			   name: 'At the edges'
			   value: (self nameOf: info addressModeU in: VkSamplerAddressMode)).
		  (PVFactRow name: 'Levels' value: levelCount printString).
		  (PVFactRow name: 'Handle' value: (handle ifNil: [ 'released' ] ifNotNil: [ 'live' ])) } ]
		  ensure: [ info getHandle free ]
]
