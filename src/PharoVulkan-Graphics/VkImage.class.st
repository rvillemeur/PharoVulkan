"
A colour attachment this project creates, allocates, views and destroys itself.

A swapchain owns its images: it creates them from the surface, and VkSwapchain only reads them back. Rendering with no surface therefore has nothing to render into, so this class supplies the image instead. Key methods: create, which pairs createInfoForFormat:extent:usage: with handleForCreateInfo:on: — the only caller of vkCreateImage — allocate (device-local memory for the size the driver asks for, kept in memorySize), createView (the VkImageView_H that VkFramebuffer takes) and destroy, which releases view, image and memory in that order and is safe to run twice.

Both structures the driver reads here are declared rather than counted out in bytes: VkImageCreateInfo and VkImageViewCreateInfo, each with one writer on this class side. mipLevelCount and arrayLayerCount serve both — the view covers every level and layer the image was created with — and imageDepth is one, because every image here is flat.

The tiling is VkImageTiling optimal, so the host cannot read this memory by mapping it; a readback has to copy the image into a buffer.
"
Class {
	#name : 'VkImage',
	#superclass : 'Object',
	#instVars : [
		'device',
		'format',
		'extent',
		'usage',
		'handle',
		'memory',
		'view',
		'memorySize',
		'layout',
		'levelCount'
	],
	#category : 'PharoVulkan-Graphics-Targets',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Targets'
}

{ #category : 'constants' }
VkImage class >> arrayLayerCount [
	"One layer: no path here renders into a layered image. The view covers every layer the
	 image has, so this is the count the image is created with and the count the view reads."

	^ 1
]

{ #category : 'instance creation' }
VkImage class >> aspectOfFormat: aFormat [
	"Which aspect of an image of this format a view covers. The driver refuses a view that
	 names the wrong one, and the answer follows from the format alone, so it is derived here
	 rather than asked of the caller."

	^ (self depthFormats includes: aFormat)
		  ifTrue: [ VkImageAspect depthBit ]
		  ifFalse: [ VkImageAspect colorBit ]
]

{ #category : 'mip levels' }
VkImage class >> chainFeatures [
	"What a format must offer for its chain to be built by linear blits: to be read and written
	 by a blit, and to be filtered linearly."

	^ VkFormatFeature blitSrcBit | VkFormatFeature blitDstBit
	  | VkFormatFeature sampledImageFilterLinearBit
]

{ #category : 'instance creation' }
VkImage class >> createInfoForFormat: aFormat extent: aPoint usage: usageFlags [
	^ self
		  createInfoForFormat: aFormat
		  extent: aPoint
		  usage: usageFlags
		  levels: self mipLevelCount
]

{ #category : 'instance creation' }
VkImage class >> createInfoForFormat: aFormat extent: aPoint usage: usageFlags levels: aLevelCount [
	"The request every image here is created from. The flags, the tiling, the sharing mode,
	 the initial layout and both queue family fields are the zeros a fresh block holds:
	 VkImageTiling optimal, VkRenderConfig sharingModeExclusive and VkImageLayout undefined
	 are all zero, and no image here is shared between queue families. The caller frees
	 getHandle."

	| info |
	info := VkImageCreateInfo externalInstance.
	info
		imageType: VkImageType type2D;
		format: aFormat;
		mipLevels: aLevelCount;
		arrayLayers: self arrayLayerCount;
		samples: VkRenderConfig sampleCount1Bit;
		usage: usageFlags.
	info extent
		width: aPoint x;
		height: aPoint y;
		depth: self imageDepth.
	^ info
]

{ #category : 'constants' }
VkImage class >> depthFormats [
	"The depth formats this project renders with: the wider one every desktop driver offers and
	 the one the specification guarantees. A format outside this list is a colour format as far
	 as a view is concerned."

	^ {
		  VkFormat d32Sfloat.
		  VkFormat d16Unorm }
]

{ #category : 'constants' }
VkImage class >> exampleExtent [
	"Small enough that a readback can be checked by eye, and a multiple of 64 so a driver
	 that pads rows still pads by whole tiles."

	^ 64 @ 64
]

{ #category : 'mip levels' }
VkImage class >> extent: aPoint atLevel: aLevel [
	"The extent of one level of a chain whose first level has this extent: each side halved
	 once a level, rounding down and never falling below one texel."

	^ (aPoint x >> aLevel max: 1) @ (aPoint y >> aLevel max: 1)
]

{ #category : 'instance creation' }
VkImage class >> handleForCreateInfo: aCreateInfo on: aDevice [
	"The one call to vkCreateImage in the project. The out parameter is freed whichever way
	 the call goes, and the result is checked before the handle is read: reading it after a
	 failed call would hand a null image to vkGetImageMemoryRequirements, which is undefined
	 behaviour and killed the image once."

	| out result |
	out := ExternalAddress allocate: ExternalAddress wordSize.
	^ [ result := Vk
		           createImage: aDevice handle
		           createInfo: aCreateInfo getHandle
		           allocator: ExternalAddress null
		           pImage: out.
	  Vk checkResult: result.
	  VkImage_H fromHandle: (out pointerAt: 1) ] ensure: [ out free ]
]

{ #category : 'instance creation' }
VkImage class >> handleForViewRequest: aCreateInfo on: aDevice [
	"The one call to vkCreateImageView in the project. The out parameter is freed whichever
	 way the call goes; the result is checked before the handle is read, because reading it
	 after a failed call would dereference whatever the out parameter held."

	| out result |
	out := ExternalAddress allocate: ExternalAddress wordSize.
	^ [ result := Vk
		           createImageView: aDevice handle
		           createInfo: aCreateInfo getHandle
		           allocator: ExternalAddress null
		           pView: out.
	  Vk checkResult: result.
	  VkImageView_H fromHandle: (out pointerAt: 1) ] ensure: [ out free ]
]

{ #category : 'constants' }
VkImage class >> imageDepth [
	"One texel deep: every image this project creates is a flat colour target, which is also
	 why its dimensionality is type2D. The depth is written rather than left at zero, because
	 a two dimensional image must still be one deep — a zero depth is refused by the driver."

	^ 1
]

{ #category : 'mip levels' }
VkImage class >> levelsToSample: aPoint format: aFormat on: aPhysicalDevice [
	^ self
		  levelsToSample: aPoint
		  withFeatures: (aPhysicalDevice optimalTilingFeaturesOf: aFormat)
]

{ #category : 'mip levels' }
VkImage class >> levelsToSample: aPoint withFeatures: aFeatureMask [
	"A full chain when a format offering these features can be blitted and filtered linearly,
	 and one level otherwise, which is the fallback of decision 4 of TEXTURED-F-PLAN.md."

	^ (aFeatureMask bitAnd: self chainFeatures) = self chainFeatures
		  ifTrue: [ self mipLevelsForExtent: aPoint ]
		  ifFalse: [ self mipLevelCount ]
]

{ #category : 'constants' }
VkImage class >> mipLevelCount [
	"The level count of an image made without one: a render target, a depth image or a
	 swapchain image, none of which is sampled through a mip chain."

	^ 1
]

{ #category : 'mip levels' }
VkImage class >> mipLevelsForExtent: aPoint [
	"The length of a full mip chain: one level per halving of the larger side down to one
	 texel, which is the bit length of that side."

	^ (aPoint x max: aPoint y) highBit
]

{ #category : 'instance creation' }
VkImage class >> on: aDevice format: aFormat extent: anExtent usage: usageFlags [
	^ self
		  on: aDevice
		  format: aFormat
		  extent: anExtent
		  usage: usageFlags
		  levels: self mipLevelCount
]

{ #category : 'instance creation' }
VkImage class >> on: aDevice format: aFormat extent: anExtent usage: usageFlags levels: aLevelCount [
	^ self new
		  initializeDevice: aDevice
		  format: aFormat
		  extent: anExtent
		  usage: usageFlags
		  levels: aLevelCount
]

{ #category : 'instance creation' }
VkImage class >> viewOn: aDevice image: anImageHandle format: aFormat [
	^ self viewOn: aDevice image: anImageHandle format: aFormat levels: self mipLevelCount
]

{ #category : 'instance creation' }
VkImage class >> viewOn: aDevice image: anImageHandle format: aFormat levels: aLevelCount [
	"A view over every level of one image, from the request every view here shares. The request
	 is freed whichever way the creation goes."

	| info |
	info := self viewRequestFor: anImageHandle format: aFormat levels: aLevelCount.
	^ [ self handleForViewRequest: info on: aDevice ] ensure: [
		  info getHandle free ]
]

{ #category : 'instance creation' }
VkImage class >> viewRequestFor: anImageHandle format: aFormat [
	^ self viewRequestFor: anImageHandle format: aFormat levels: self mipLevelCount
]

{ #category : 'instance creation' }
VkImage class >> viewRequestFor: anImageHandle format: aFormat levels: aLevelCount [
	"The request every view path is created from: a two dimensional view over the whole of one
	 image. The aspect follows from the format, so a depth image gets a depth view and a colour
	 image a colour view with nothing to pair wrongly. The level and layer counts are the
	 image's own, because the view covers every level and layer the image was created with. The
	 base level, the base layer and the swizzle are the zeros a fresh block holds, and a zero
	 swizzle is the identity swizzle. The caller frees getHandle."

	| info |
	info := VkImageViewCreateInfo externalInstance.
	info
		image: anImageHandle;
		viewType: VkRenderConfig imageViewType2D;
		format: aFormat.
	info subresourceRange
		aspectMask: (self aspectOfFormat: aFormat);
		levelCount: aLevelCount;
		layerCount: self arrayLayerCount.
	^ info
]

{ #category : 'initialization' }
VkImage >> allocate [
	"Back the image with device-local memory and bind it. The size kept is the driver's, not
	 width * height * 4: optimal tiling pads rows and may add a header, so binding the
	 arithmetic size would bind too little."

	| requirements |
	requirements := self memoryRequirements.
	memorySize := requirements size.
	memory := device
		          allocateMemoryFor: requirements
		          properties: VkMemoryProperty deviceLocalBit.
	Vk checkResult: (Vk
			 bindImageMemory: device handle
			 image: handle
			 memory: memory
			 memoryOffset: 0)
]

{ #category : 'accessing' }
VkImage >> attributeRows [
	"Name -> value for what the inspector shows. The format, usage and layout names come from
	 the constant classes by reflection, so this list cannot name a format the image does not
	 carry or hide a usage bit the driver was asked for. Reads slots only."

	^ {
		  ('Format' -> ((VkFormat nameForValue: format)
			    ifNil: [ format printString ]
			    ifNotNil: [ :name | name , ' (' , format printString , ')' ])).
		  ('Extent' -> extent printString).
		  ('Mip levels' -> levelCount printString).
		  ('Mip levels of a full chain'
		   -> (self class mipLevelsForExtent: extent) printString).
		  ('Usage' -> (VkImageUsage nameForFlags: usage)).
		  ('Layout' -> ((VkImageLayout nameForValue: layout)
			    ifNil: [ layout printString ]
			    ifNotNil: [ :name | name , ' (' , layout printString , ')' ])).
		  ('Owns handle' -> self ownsHandle printString).
		  ('Memory size asked by driver' -> memorySize printString).
		  ('Memory size as width * height * 4'
		   -> (extent x * extent y * 4) printString).
		  ('View created' -> view notNil printString).
		  ('Live' -> handle notNil printString) }
]

{ #category : 'lifecycle' }
VkImage >> create [
	"The request is freed whichever way the creation goes: the driver reads it during the
	 call and never afterwards."

	| info |
	info := self class
		        createInfoForFormat: format
		        extent: extent
		        usage: usage
		        levels: levelCount.
	handle := [ self class handleForCreateInfo: info on: device ] ensure: [
		          info getHandle free ]
]

{ #category : 'initialization' }
VkImage >> createView [
	"The view VkFramebuffer takes, or a sampler reads through, over every level. The request and
	 the call both live on the class side, shared with the swapchain's images, so this method
	 only keeps what it is given."

	view := self class viewOn: device image: handle format: format levels: levelCount.
	^ view
]

{ #category : 'recording' }
VkImage >> declareLayout: aLayout [
	"Say which layout this image is in, for a move no barrier of mine recorded. A render pass
	 moves its attachments to the layouts its description ends in, so the frame that recorded
	 the pass is the one that knows. The layout is what the recorded commands say, and this
	 states it without recording anything."

	layout := aLayout
]

{ #category : 'recording' }
VkImage >> declareLayoutUndefined [
	"Say that nothing in this image is worth keeping. A swapchain image comes back from an
	 acquire with contents the presentation engine does not guarantee, so the next frame
	 transitions it from undefined, which discards them instead of preserving them."

	self declareLayout: VkImageLayout undefined
]

{ #category : 'lifecycle' }
VkImage >> destroy [
	"Release in reverse creation order, nilling each slot so a second call is safe: this is
	 reached from ensure: blocks that may already have run once on the same image. A handle this
	 image does not own is let go of and not destroyed, because its owner destroys it."

	view ifNotNil: [
		Vk
			destroyImageView: device handle
			imageView: view
			allocator: ExternalAddress null.
		view invalidate.
		view := nil ].
	handle ifNotNil: [
		self ownsHandle ifTrue: [
			Vk
				destroyImage: device handle
				image: handle
				allocator: ExternalAddress null.
			handle invalidate ].
		handle := nil ].
	memory ifNotNil: [
		Vk
			freeMemory: device handle
			memory: memory
			allocator: ExternalAddress null.
		memory invalidate.
		memory := nil ]
]

{ #category : 'accessing' }
VkImage >> extent [
	^ extent
]

{ #category : 'accessing' }
VkImage >> format [
	^ format
]

{ #category : 'accessing' }
VkImage >> handle [
	^ handle
]

{ #category : 'initialization' }
VkImage >> initializeDevice: aDevice format: aFormat extent: anExtent usage: usageFlags levels: aLevelCount [
	device := aDevice.
	format := aFormat.
	extent := anExtent.
	usage := usageFlags.
	levelCount := aLevelCount.
	layout := VkImageLayout undefined.
	self create.
	self allocate
]

{ #category : 'inspecting' }
VkImage >> inspectorImage: aBuilder [
	"Shows both memory sizes side by side, because the gap between them is the padding
	 optimal tiling adds and the reason the driver's number is the one bound."

	<inspectorPresentationOrder: 10 title: 'Image'>
	^ PVFactRow
		  tableOf: (self attributeRows collect: [ :each |
				   PVFactRow name: each key value: each value ])
		  nameColumn: 'Attribute'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'accessing' }
VkImage >> layout [
	"The layout the driver has the image in, as far as the recorded commands say. A fresh
	 image and a swapchain image just acquired are both undefined."

	^ layout
]

{ #category : 'accessing' }
VkImage >> levelCount [
	"How many mip levels the image was created with, and so how many its view and a whole-image
	 barrier cover."

	^ levelCount
]

{ #category : 'accessing' }
VkImage >> memory [
	^ memory
]

{ #category : 'private' }
VkImage >> memoryRequirements [
	"What the driver demands to back this image. The block it writes lives outside the image
	 and is freed here, so the answer is a copy in object memory the caller can keep."

	| requirements |
	requirements := VkMemoryRequirements externalInstance.
	^ [
	  Vk
		  getImageMemoryRequirements: device handle
		  image: handle
		  memoryRequirements: requirements getHandle.
	  requirements copyIntoObjectMemory ] ensure: [
		  requirements getHandle free ]
]

{ #category : 'accessing' }
VkImage >> memorySize [
	"The byte count the driver asked for, which optimal tiling makes larger than
	 width * height * 4."

	^ memorySize
]

{ #category : 'private' }
VkImage >> moveLevel: aLevel from: oldLayout to: newLayout in: aCommandBuffer [
	| barrier |
	barrier := VkCommandBuffer
		           imageBarrierFrom: oldLayout
		           to: newLayout
		           image: self
		           levels: (aLevel to: aLevel).
	[ aCommandBuffer recordImageBarrier: barrier ] ensure: [
		barrier getHandle free ]
]

{ #category : 'testing' }
VkImage >> ownsHandle [
	"Whether teardown destroys the image. An image this class created owns its handle;
	 VkBorrowedImage answers otherwise."

	^ true
]

{ #category : 'private' }
VkImage >> recordBlitFromLevel: aLevel in: aCommandBuffer [
	| region |
	region := VkCommandBuffer
		          blitRegionFromLevel: aLevel
		          ofExtent: (self class extent: extent atLevel: aLevel).
	[
	aCommandBuffer
		recordBlitWithin: self
		region: region
		filter: VkFilter linear ] ensure: [ region getHandle free ]
]

{ #category : 'recording' }
VkImage >> recordMipChainIn: aCommandBuffer [
	"Fill every level below the first from the one above it, and leave the whole image ready to
	 be sampled. Every level must be in transferDst, where the upload of the first level left
	 it. Each level is moved to transferSrc, blitted into the one below with a linear filter,
	 then moved to shaderReadOnly; the last level has nothing below it and goes straight there.
	 The levels pass through different layouts on the way, so the one layout kept for the whole
	 image is set only when they agree again."

	layout = VkImageLayout transferDstOptimal ifFalse: [
		^ self error: 'A mip chain starts from an image whose every level is in transferDst' ].
	1 to: levelCount - 1 do: [ :below |
		| above |
		above := below - 1.
		self
			moveLevel: above
			from: VkImageLayout transferDstOptimal
			to: VkImageLayout transferSrcOptimal
			in: aCommandBuffer.
		self recordBlitFromLevel: above in: aCommandBuffer.
		self
			moveLevel: above
			from: VkImageLayout transferSrcOptimal
			to: VkImageLayout shaderReadOnlyOptimal
			in: aCommandBuffer ].
	self
		moveLevel: levelCount - 1
		from: VkImageLayout transferDstOptimal
		to: VkImageLayout shaderReadOnlyOptimal
		in: aCommandBuffer.
	layout := VkImageLayout shaderReadOnlyOptimal
]

{ #category : 'recording' }
VkImage >> transitionTo: aLayout in: aCommandBuffer [
	"Record the move from the layout this image is in to the one asked for, and remember it.
	 The layout is what the recorded commands say, not what the driver has done yet: the
	 recording is the only thing that decides it, and the submission makes it so."

	| barrier |
	barrier := VkCommandBuffer
		           imageBarrierFrom: layout
		           to: aLayout
		           image: self.
	[ aCommandBuffer recordImageBarrier: barrier ] ensure: [
		barrier getHandle free ].
	layout := aLayout
]

{ #category : 'accessing' }
VkImage >> usage [
	^ usage
]

{ #category : 'accessing' }
VkImage >> view [
	"Answers nil until createView has run; the image is usable as a transfer target
	 without one, and only a framebuffer attachment needs it."

	^ view
]
