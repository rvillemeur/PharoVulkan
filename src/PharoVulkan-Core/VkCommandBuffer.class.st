"
Wrapper around a VkCommandBuffer_H. Records Vulkan commands inside a do: block. Key methods: do:, begin, end, dispatch:y:z:, bindComputePipeline:, bindDescriptorSets:pipelineLayout:, draw:.
"
Class {
	#name : 'VkCommandBuffer',
	#superclass : 'Object',
	#instVars : [
		'handle',
		'pool',
		'level'
	],
	#category : 'PharoVulkan-Core-Commands',
	#package : 'PharoVulkan-Core',
	#tag : 'Commands'
}

{ #category : 'constants' }
VkCommandBuffer class >> barriersPerDependency [
	"One dependency carries one memory barrier here: every barrier this project records is a
	 single global one, never a list and never a per-buffer or per-image barrier."

	^ 1
]

{ #category : 'structures' }
VkCommandBuffer class >> blitRegionFromLevel: aLevel ofExtent: aPoint [
	"One step of a mip chain: the whole of a level of this extent, read into the level below at
	 half the extent, a side never falling below one texel. Each box runs from the origin to its
	 far corner, one texel deep. The caller owns the block and must free its handle."

	| region below |
	below := aPoint // 2 max: 1 @ 1.
	region := VkImageBlit externalInstance.
	region srcSubresource
		aspectMask: VkImageAspect colorBit;
		mipLevel: aLevel;
		layerCount: self layersPerCopy.
	region dstSubresource
		aspectMask: VkImageAspect colorBit;
		mipLevel: aLevel + 1;
		layerCount: self layersPerCopy.
	region srcOffsetSecond x: aPoint x; y: aPoint y; z: self copyDepth.
	region dstOffsetSecond x: below x; y: below y; z: self copyDepth.
	^ region
]

{ #category : 'constants' }
VkCommandBuffer class >> clearComponentByteCount [
	"Delegates so the value has one home: the stride belongs to the request that declares the
	 pointer the colours are written through."

	^ VkRenderPassBeginInfo clearComponentByteCount
]

{ #category : 'constants' }
VkCommandBuffer class >> clearComponentCount [
	"Delegates so the value has one home: the stride belongs to the request that declares the
	 pointer the colours are written through."

	^ VkRenderPassBeginInfo clearComponentCount
]

{ #category : 'constants' }
VkCommandBuffer class >> clearValuesOfAColourAndDepthPass [
	"How many clear values a pass with a colour attachment and a depth attachment loads with:
	 one each, in the order the attachments are declared."

	^ 2
]

{ #category : 'recording' }
VkCommandBuffer class >> clearValuesOutsideObjectMemory: anArray [
	"The clear values a pass loads with, as r, g, b, a floats in nought to one. A clear value is
	 a union, which no structure here declares, so this is a block with no
	 field specification and the stride is the named one. The caller owns the block and must
	 free it. The components are numbers rather than a Color, so this layer stays independent of
	 the image format's channel order."

	| values |
	values := ExternalAddress allocate:
		          self clearValuesPerPass * self clearComponentCount
		          * self clearComponentByteCount.
	1 to: self clearComponentCount do: [ :index |
		values
			floatAt: index - 1 * self clearComponentByteCount + 1
			put: (anArray at: index) asFloat ].
	^ values
]

{ #category : 'private' }
VkCommandBuffer class >> clearValuesOutsideObjectMemoryForColour: anArray depth: aNumber [
	"The clear values a pass with a colour and a depth attachment loads with, in the order the
	 attachments are declared. A clear value is a union, which no structure here
	 declares, so this is a block with no field specification and the stride is the named
	 one; the depth value is the first float of the second block, where VkClearDepthStencilValue
	 puts it, and the stencil word after it stays nought, which is what a pass with no stencil
	 attachment reads. The caller owns the block and must free it."

	| values depthOffset |
	values := ExternalAddress allocate:
		          self clearValuesOfAColourAndDepthPass * self clearComponentCount
		          * self clearComponentByteCount.
	1 to: self clearComponentCount do: [ :index |
		values
			floatAt: index - 1 * self clearComponentByteCount + 1
			put: (anArray at: index) asFloat ].
	depthOffset := self clearComponentCount * self clearComponentByteCount.
	values floatAt: depthOffset + 1 put: aNumber asFloat.
	^ values
]

{ #category : 'constants' }
VkCommandBuffer class >> clearValuesPerPass [
	"One clear value per pass: every render pass in this project has a single colour attachment
	 and no depth attachment, so the load operation reads one value."

	^ 1
]

{ #category : 'constants' }
VkCommandBuffer class >> copyDepth [
	"A two dimensional image is one texel deep, and Vulkan rejects a copy extent with a zero
	 depth, so the depth is written where the width and the height come from the caller."

	^ 1
]

{ #category : 'recording' }
VkCommandBuffer class >> dependencyForBarrier: aMemoryBarrier [
	"The dependency info that carries one memory barrier and nothing else. The caller owns the
	 block and must free its handle; the barrier must outlive the recording call, because the
	 driver reads it through the pointer written here."

	| info |
	info := VkDependencyInfo externalInstance.
	^ info
		  memoryBarrierCount: self barriersPerDependency;
		  pMemoryBarriers: aMemoryBarrier getHandle;
		  yourself
]

{ #category : 'structures' }
VkCommandBuffer class >> dependencyForImageBarrier: anImageBarrier [
	"The dependency info that carries one image barrier and nothing else. The caller owns the
	 block and must free its handle; the barrier must outlive the recording call, because the
	 driver reads it through the pointer written here."

	| info |
	info := VkDependencyInfo externalInstance.
	^ info
		  imageMemoryBarrierCount: self barriersPerDependency;
		  pImageMemoryBarriers: anImageBarrier getHandle;
		  yourself
]

{ #category : 'constants' }
VkCommandBuffer class >> firstScissorIndex [
	"The scissor slot the one rectangle is bound to."

	^ 0
]

{ #category : 'constants' }
VkCommandBuffer class >> firstViewportIndex [
	"The viewport slot the one viewport is bound to."

	^ 0
]

{ #category : 'recording' }
VkCommandBuffer class >> hostReadBarrier [
	"The barrier a recording needs before the host reads what the device wrote: everything a
	 transfer stage has written becomes visible to a host read. The caller owns the block and
	 must free its handle. Answering the structure rather than writing it in place is what lets
	 the Barrier tab show the masks the recorder really uses."

	| barrier |
	barrier := VkMemoryBarrier2 externalInstance.
	^ barrier
		  srcStageMask: VkPipelineStage2 allTransferBit;
		  srcAccessMask: VkAccess2 transferWriteBit;
		  dstStageMask: VkPipelineStage2 hostBit;
		  dstAccessMask: VkAccess2 hostReadBit;
		  yourself
]

{ #category : 'structures' }
VkCommandBuffer class >> imageBarrierFrom: oldLayout to: newLayout image: anImage [
	"The barrier that moves the whole of one image, every level it has, from one layout to
	 another. The caller owns the block and must free its handle."

	^ self
		  imageBarrierFrom: oldLayout
		  to: newLayout
		  image: anImage
		  levels: (0 to: anImage levelCount - 1)
]

{ #category : 'structures' }
VkCommandBuffer class >> imageBarrierFrom: oldLayout to: newLayout image: anImage levels: anInterval [
	"The barrier that moves a run of mip levels of one image from one layout to another, over
	 its colour aspect. Each side waits on, or holds back, the work its layout is there for. The
	 caller owns the block and must free its handle."

	| barrier before after |
	before := self stageAndAccessOfLayout: oldLayout.
	after := self stageAndAccessOfLayout: newLayout.
	barrier := VkImageMemoryBarrier2 externalInstance.
	barrier
		srcStageMask: before key;
		srcAccessMask: before value;
		dstStageMask: after key;
		dstAccessMask: after value;
		oldLayout: oldLayout;
		newLayout: newLayout;
		srcQueueFamilyIndex: self queueFamilyIgnored;
		dstQueueFamilyIndex: self queueFamilyIgnored;
		image: anImage handle.
	barrier subresourceRange
		aspectMask: VkImageAspect colorBit;
		baseMipLevel: anInterval first;
		levelCount: anInterval size;
		layerCount: self layersPerCopy.
	^ barrier
]

{ #category : 'constants' }
VkCommandBuffer class >> layersPerCopy [
	"One array layer per readback: every image this project copies back is a single layer."

	^ 1
]

{ #category : 'factory' }
VkCommandBuffer class >> on: aHandle pool: aPool level: aLevel [
	^ self new initializeWith: aHandle pool: aPool level: aLevel
]

{ #category : 'constants' }
VkCommandBuffer class >> pushConstantOffset [
	"Where in the push constant block this project writes: at its start, which is the offset
	 VkPipelineLayout declares its one range at."

	^ VkPipelineLayout pushConstantOffset
]

{ #category : 'constants' }
VkCommandBuffer class >> pushConstantStages [
	"The stages that read what this project pushes: the vertex stage alone, which is where the
	 matrix a frame pushes is read."

	^ VkShaderStage vertexBit
]

{ #category : 'constants' }
VkCommandBuffer class >> queueFamilyIgnored [
	"VK_QUEUE_FAMILY_IGNORED — a barrier that moves no ownership between queue families names
	 this on both sides."

	^ 16rFFFFFFFF
]

{ #category : 'constants' }
VkCommandBuffer class >> recordingFlags [
	"Every recording here is submitted once and then re-recorded, so the driver is told to keep
	 nothing for a resubmission."

	^ VkCommandBufferUsageFlag oneTimeSubmitBit
]

{ #category : 'recording' }
VkCommandBuffer class >> regionForExtent: aPoint [
	"The region a whole-image readback copies: the colour aspect of the first mip level, one
	 layer, and the extent the caller gives at a depth of one. The caller owns the block and
	 must free its handle. Everything not written here — the buffer offset, the row packing, the
	 mip level, the array layer and the image offset — is the zero a fresh block already holds,
	 and a zero row length and image height are what ask the driver for tightly packed rows of
	 exactly the width, which is what the host side indexes by."

	| region |
	region := VkBufferImageCopy externalInstance.
	region imageSubresource
		aspectMask: VkImageAspect colorBit;
		layerCount: self layersPerCopy.
	region imageExtent
		width: aPoint x;
		height: aPoint y;
		depth: self copyDepth.
	^ region
]

{ #category : 'constants' }
VkCommandBuffer class >> regionsPerCopy [
	"One region per readback: the whole image is copied in one go, never in tiles."

	^ 1
]

{ #category : 'private' }
VkCommandBuffer class >> renderPassBeginInfoFor: aRenderPassHandle framebuffer: aFramebufferHandle extent: aPoint clearValues: aClearValueBlock [
	"The begin info of a pass with a colour attachment alone, which loads one clear value."

	^ self
		  renderPassBeginInfoFor: aRenderPassHandle
		  framebuffer: aFramebufferHandle
		  extent: aPoint
		  clearValues: aClearValueBlock
		  count: self clearValuesPerPass
]

{ #category : 'private' }
VkCommandBuffer class >> renderPassBeginInfoFor: aRenderPassHandle framebuffer: aFramebufferHandle extent: aPoint clearValues: aClearValueBlock count: anInteger [
	"The begin info a pass opens with: which pass runs over which framebuffer, the whole extent
	 of the attachments starting at their corner, and the clear values the load operation
	 reads, one for each attachment. The caller owns the block and must free its handle; the
	 clear values must outlive the recording call, because the driver reads them through the
	 pointer written here. The render area's offset is the zero a fresh block already holds."

	| info |
	info := VkRenderPassBeginInfo externalInstance.
	info
		renderPass: aRenderPassHandle;
		framebuffer: aFramebufferHandle;
		clearValueCount: anInteger;
		pClearValues: aClearValueBlock.
	info renderArea extent
		width: aPoint x;
		height: aPoint y.
	^ info
]

{ #category : 'structures' }
VkCommandBuffer class >> scissorForExtent: aPoint [
	"A scissor rectangle covering the whole of a target of this extent, so nothing is clipped.
	 The offset is the zero a fresh block holds. The caller owns the structure and frees its
	 handle."

	| scissor |
	scissor := VkRect2D externalInstance.
	scissor extent
		width: aPoint x;
		height: aPoint y.
	^ scissor
]

{ #category : 'constants' }
VkCommandBuffer class >> scissorsPerCommand [
	"One scissor rectangle, matching the one viewport."

	^ 1
]

{ #category : 'structures' }
VkCommandBuffer class >> stageAndAccessOfLayout: aLayout [
	"Stage -> access of the work an image in this layout is there for: a barrier waits on it for
	 the layout an image leaves and holds it back for the layout the image enters. A copy writes
	 into transferDst, a blit reads out of transferSrc and a fragment shader reads a
	 shaderReadOnly image. An undefined image holds nothing to wait for; it is given the
	 transfer write every barrier named before mip chains existed, which is what its first
	 barrier has always waited on. Any other layout is refused rather than guessed: a barrier
	 for it needs its own stage and access, and a wrong one is a hazard no test sees."

	aLayout = VkImageLayout transferSrcOptimal ifTrue: [
		^ VkPipelineStage2 allTransferBit -> VkAccess2 transferReadBit ].
	aLayout = VkImageLayout shaderReadOnlyOptimal ifTrue: [
		^ VkPipelineStage2 fragmentShaderBit -> VkAccess2 shaderReadBit ].
	(aLayout = VkImageLayout transferDstOptimal or: [
		 aLayout = VkImageLayout undefined ]) ifTrue: [
		^ VkPipelineStage2 allTransferBit -> VkAccess2 transferWriteBit ].
	^ self error: 'No barrier stage is declared for the image layout '
		  , (VkImageLayout nameForValue: aLayout)
]

{ #category : 'constants' }
VkCommandBuffer class >> subpassContents [
	"Delegates so the value has one home: the choice of inline subpasses is render configuration."

	^ VkRenderConfig subpassContents
]

{ #category : 'structures' }
VkCommandBuffer class >> viewportForExtent: aPoint [
	"A viewport covering the whole of a target of this extent at the full depth range. The
	 origin and the near plane are the zeros a fresh block holds. The caller owns the structure
	 and frees its handle."

	| viewport |
	viewport := VkViewport externalInstance.
	^ viewport
		  width: aPoint x;
		  height: aPoint y;
		  maxDepth: self viewportMaxDepth;
		  yourself
]

{ #category : 'constants' }
VkCommandBuffer class >> viewportMaxDepth [
	"The far plane of the depth range every viewport this project records maps z into. The near
	 plane is the zero a fresh viewport already holds."

	^ 1.0
]

{ #category : 'constants' }
VkCommandBuffer class >> viewportsPerCommand [
	"One viewport covering the whole target; a multiple viewport pipeline would need a device
	 feature this project does not ask for."

	^ 1
]

{ #category : 'constants' }
VkCommandBuffer class >> wholeBufferOffset [
	"The offset a command that writes a whole buffer starts at."

	^ 0
]

{ #category : 'recording' }
VkCommandBuffer >> barrierForHostRead [
	"Records the transfer to host barrier. It is needed because submit:andWait: waits with
	 vkQueueWaitIdle rather than with a fence, which orders the work but makes nothing visible
	 to a host read on its own."

	| barrier |
	barrier := self class hostReadBarrier.
	[ self recordBarrier: barrier ] ensure: [ barrier getHandle free ]
]

{ #category : 'accessing' }
VkCommandBuffer >> barrierRows [
	"What the host read barrier really says, sampled off the structures the recorder builds
	 rather than restated here: the four masks with the names of their bits, and the counts of
	 the dependency that carries them. The structures are built and freed on every call, so
	 reading the rows records nothing and changes nothing."

	| barrier info |
	barrier := self class hostReadBarrier.
	^ [
	  info := self class dependencyForBarrier: barrier.
	  [
	  Dictionary newFrom: {
			  (#srcStageMask -> barrier srcStageMask).
			  (#srcStageNames
			   -> (VkPipelineStage2 nameForFlags: barrier srcStageMask)).
			  (#srcAccessMask -> barrier srcAccessMask).
			  (#srcAccessNames
			   -> (VkAccess2 nameForFlags: barrier srcAccessMask)).
			  (#dstStageMask -> barrier dstStageMask).
			  (#dstStageNames
			   -> (VkPipelineStage2 nameForFlags: barrier dstStageMask)).
			  (#dstAccessMask -> barrier dstAccessMask).
			  (#dstAccessNames
			   -> (VkAccess2 nameForFlags: barrier dstAccessMask)).
			  (#dependencyFlags -> info dependencyFlags).
			  (#memoryBarrierCount -> info memoryBarrierCount).
			  (#bufferMemoryBarrierCount -> info bufferMemoryBarrierCount).
			  (#imageMemoryBarrierCount -> info imageMemoryBarrierCount) } ]
		  ensure: [ info getHandle free ] ] ensure: [ barrier getHandle free ]
]

{ #category : 'recording' }
VkCommandBuffer >> begin [
	"Opens the recording. The request is freed whichever way the call goes, and the call itself
	 is a separate method so the one sender of vkBeginCommandBuffer is a method of its own."

	| info |
	info := VkCommandBufferBeginInfo externalInstance.
	[
	info flags: self class recordingFlags.
	self beginRecordingWith: info ] ensure: [ info getHandle free ]
]

{ #category : 'recording' }
VkCommandBuffer >> beginRecordingWith: aBeginInfo [
	Vk checkResult:
		(Vk beginCommandBuffer: handle beginInfo: aBeginInfo getHandle)
]

{ #category : 'recording' }
VkCommandBuffer >> beginRenderPass: aRenderPass framebuffer: aFramebuffer extent: aPoint [
	"Kept so the window path reads unchanged: it never asked for a clear colour."

	^ self
		  beginRenderPass: aRenderPass
		  framebuffer: aFramebuffer
		  extent: aPoint
		  clearColor: VkRenderConfig clearColorBlackOpaque
]

{ #category : 'recording' }
VkCommandBuffer >> beginRenderPass: aRenderPass framebuffer: aFramebuffer extent: aPoint clearColor: anArray [
	"Opens the pass. The clear values live outside the begin info, so they are allocated first
	 and freed last: the driver follows the pointer to them while the pass is being recorded."

	| values |
	values := self class clearValuesOutsideObjectMemory: anArray.
	[
	| info |
	info := self class
		        renderPassBeginInfoFor: aRenderPass handle
		        framebuffer: aFramebuffer handle
		        extent: aPoint
		        clearValues: values.
	[ self recordRenderPassBeginWith: info ] ensure: [ info getHandle free ] ]
		ensure: [ values free ]
]

{ #category : 'recording' }
VkCommandBuffer >> beginRenderPass: aRenderPass framebuffer: aFramebuffer extent: aPoint clearColor: anArray clearDepth: aNumber [
	"Opens a pass that has a depth attachment after its colour one. The clear values live
	 outside the begin info, so they are allocated first and freed last: the driver follows the
	 pointer to them while the pass is being recorded."

	| values |
	values := self class
		          clearValuesOutsideObjectMemoryForColour: anArray
		          depth: aNumber.
	[
	| info |
	info := self class
		        renderPassBeginInfoFor: aRenderPass handle
		        framebuffer: aFramebuffer handle
		        extent: aPoint
		        clearValues: values
		        count: self class clearValuesOfAColourAndDepthPass.
	[ self recordRenderPassBeginWith: info ] ensure: [ info getHandle free ] ]
		ensure: [ values free ]
]

{ #category : 'recording' }
VkCommandBuffer >> bindComputePipeline: aPipeline [

	Vk
		cmdBindPipeline: handle
		pipelineBindPoint: VkPipelineBindPoint compute
		pipeline: aPipeline handle
]

{ #category : 'binding' }
VkCommandBuffer >> bindDescriptorSets: setsArray pipelineLayout: aLayout [
	"The compute kernels' binding, which is where the sets were first bound and why this
	 selector names no bind point."

	self
		bindDescriptorSets: setsArray
		pipelineLayout: aLayout
		at: VkPipelineBindPoint compute
]

{ #category : 'binding' }
VkCommandBuffer >> bindDescriptorSets: setsArray pipelineLayout: aLayout at: aBindPoint [
	"The set handles are laid out in a run outside object memory, which the driver reads during
	 this call, so the run is freed as soon as the call returns."

	| setsBuf |
	setsBuf := ExternalAddress allocate: setsArray size * VkContext pointerSize.
	[
	setsArray doWithIndex: [ :set :i |
		setsBuf
			pointerAt: i - 1 * VkContext pointerSize + 1
			put: set handle getHandle ].
	Vk
		cmdBindDescriptorSets: handle
		pipelineBindPoint: aBindPoint
		layout: aLayout handle
		firstSet: 0
		descriptorSetCount: setsArray size
		descriptorSets: setsBuf
		dynamicOffsetCount: 0
		dynamicOffsets: ExternalAddress null ] ensure: [ setsBuf free ]
]

{ #category : 'binding' }
VkCommandBuffer >> bindGraphicsDescriptorSets: setsArray pipelineLayout: aLayout [
	self
		bindDescriptorSets: setsArray
		pipelineLayout: aLayout
		at: VkPipelineBindPoint graphics
]

{ #category : 'binding' }
VkCommandBuffer >> bindGraphicsPipeline: aPipeline [

	Vk
		cmdBindPipeline: handle
		pipelineBindPoint: VkPipelineBindPoint graphics
		pipeline: aPipeline handle
]

{ #category : 'binding' }
VkCommandBuffer >> bindVertexBuffer: aVkBuffer [
	"The buffer the vertices are read from, which is the first binding."

	self bindVertexBuffer: aVkBuffer atBinding: 0
]

{ #category : 'binding' }
VkCommandBuffer >> bindVertexBuffer: aVkBuffer atBinding: aBindingIndex [
	"One buffer, read from its start. The two one-element runs are outside object memory because
	 the driver reads them through pointers, and are freed once it has."

	| pBufs pOffsets |
	pBufs := ExternalAddress allocate: 8.
	[
	pOffsets := ExternalAddress allocate: 8.
	[
	pBufs pointerAt: 1 put: aVkBuffer handle getHandle.
	pOffsets unsignedLongLongAt: 1 put: 0.
	Vk
		cmdBindVertexBuffers: handle
		firstBinding: aBindingIndex
		bindingCount: 1
		buffers: pBufs
		offsets: pOffsets ] ensure: [ pOffsets free ] ] ensure: [ pBufs free ]
]

{ #category : 'accessing' }
VkCommandBuffer >> bufferRows [
	"What the buffer was allocated with and what it records under: the level and its name, the
	 queue family the pool it came from serves, the recording flags every recording in this
	 project asks for with their names, and whether the handle is still usable. A buffer is
	 freed with the pool it was cut from and the driver leaves the handle reading as non-null,
	 so liveness asks the pool as well, and a buffer that was never allocated has no pool to
	 ask. The rows are built fresh on every call, so reading them cannot change the buffer."

	^ Dictionary newFrom: {
			  (#level -> level).
			  (#levelName -> (VkCommandBufferLevel nameForValue: level)).
			  (#queueFamilyIndex
			   -> (pool ifNotNil: [ :each | each poolRows at: #queueFamilyIndex ])).
			  (#recordingFlags -> self class recordingFlags).
			  (#recordingFlagNames
			   -> (VkCommandBufferUsageFlag nameForFlags: self class recordingFlags)).
			  (#live -> (handle isNotNil and: [
				    handle isNull not and: [
					    pool isNotNil and: [ pool poolRows at: #live ] ] ])) }
]

{ #category : 'recording' }
VkCommandBuffer >> copyImage: anImage layout: layout toBuffer: aBuffer extent: aPoint [
	"Records the whole-image readback. The region is built by the class, so the Copy tab and
	 this recording are shown the same structure."

	| region |
	region := self class regionForExtent: aPoint.
	[
	self
		recordCopyOf: anImage
		layout: layout
		toBuffer: aBuffer
		region: region ] ensure: [ region getHandle free ]
]

{ #category : 'recording' }
VkCommandBuffer >> dispatch: x y: y z: z [
    Vk cmdDispatch: handle groupCountX: x groupCountY: y groupCountZ: z
]

{ #category : 'recording' }
VkCommandBuffer >> do: aBlock [
    self begin.
    aBlock value: self.
    self end
]

{ #category : 'drawing' }
VkCommandBuffer >> draw: vertexCount [
	self draw: vertexCount instances: 1
]

{ #category : 'drawing' }
VkCommandBuffer >> draw: vertexCount instances: instanceCount [
	"The same vertices drawn once for each instance; a buffer bound at the instance rate moves on
	 between one and the next."

	Vk
		cmdDraw: handle
		vertexCount: vertexCount
		instanceCount: instanceCount
		firstVertex: 0
		firstInstance: 0
]

{ #category : 'recording' }
VkCommandBuffer >> end [
    Vk checkResult: (Vk endCommandBuffer: handle)
]

{ #category : 'rendering' }
VkCommandBuffer >> endRenderPass [
    Vk cmdEndRenderPass: handle
]

{ #category : 'accessing' }
VkCommandBuffer >> handle [
    ^ handle
]

{ #category : 'initialization' }
VkCommandBuffer >> initialize [
	"A buffer that was never allocated still answers its rows, so the level reads as the one
	 the allocate info would have asked for rather than as nil."

	super initialize.
	level := VkCommandPool allocationLevel
]

{ #category : 'initialization' }
VkCommandBuffer >> initializeWith: aHandle pool: aPool level: aLevel [
	"The level is kept because the driver answers it back no more than it answers the pool's
	 queue family: it is only ever what the allocate info asked for."

	handle := aHandle.
	pool := aPool.
	level := aLevel
]

{ #category : 'inspector' }
VkCommandBuffer >> inspectorBarrier: aBuilder [
	"The barrier this buffer records before a host read, read off the structures the recorder
	 builds: what it waits on, what it makes visible, and how many barriers of each kind the
	 dependency carries. The structures are built and freed while the rows are gathered, so
	 opening the tab records nothing into the buffer."

	<inspectorPresentationOrder: 40 title: 'Barrier'>
	| rows |
	rows := self barrierRows.
	^ PVFactRow
		  tableOf: {
				  (PVFactRow
					   name: 'Waits on stage'
					   value: (rows at: #srcStageNames)).
				  (PVFactRow
					   name: 'Waits on access'
					   value: (rows at: #srcAccessNames)).
				  (PVFactRow
					   name: 'Visible to stage'
					   value: (rows at: #dstStageNames)).
				  (PVFactRow
					   name: 'Visible to access'
					   value: (rows at: #dstAccessNames)).
				  (PVFactRow
					   name: 'Memory barriers'
					   value: (rows at: #memoryBarrierCount)).
				  (PVFactRow
					   name: 'Buffer barriers'
					   value: (rows at: #bufferMemoryBarrierCount)).
				  (PVFactRow
					   name: 'Image barriers'
					   value: (rows at: #imageMemoryBarrierCount)) }
		  nameColumn: 'Property'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'inspector' }
VkCommandBuffer >> inspectorBuffer: aBuilder [
	"What the buffer was allocated with and what it records under: the level, named by the
	 constants class that owns the values, the queue family of the pool it came from, the
	 recording flags named by the class that owns the bits, and whether it is still usable. The
	 rows are built fresh, so opening the tab cannot change the buffer."

	<inspectorPresentationOrder: 30 title: 'Buffer'>
	| rows |
	rows := self bufferRows.
	^ PVFactRow
		  tableOf: {
				  (PVFactRow name: 'Level' value: (rows at: #levelName)).
				  (PVFactRow
					   name: 'Queue family'
					   value: (rows at: #queueFamilyIndex)).
				  (PVFactRow
					   name: 'Recording flags'
					   value: (rows at: #recordingFlagNames)).
				  (PVFactRow name: 'Usable' value: (rows at: #live)) }
		  nameColumn: 'Property'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'recording' }
VkCommandBuffer >> pushConstants: aByteArray layout: aPipelineLayout [
	"Records the bytes a frame pushes to the vertex stage: the whole run, at the offset the
	 layout declared its range at. The bytes are copied into a block outside object memory,
	 because the driver reads them while the command is recorded and the garbage collector may
	 move a ByteArray; the block is freed once the command is in the buffer, which is what the
	 specification allows."

	| bytes |
	bytes := ExternalAddress allocate: aByteArray size.
	[
	1 to: aByteArray size do: [ :index |
		bytes unsignedByteAt: index put: (aByteArray at: index) ].
	Vk
		cmdPushConstants: handle
		layout: aPipelineLayout handle
		stageFlags: self class pushConstantStages
		offset: self class pushConstantOffset
		size: aByteArray size
		values: bytes ] ensure: [ bytes free ]
]

{ #category : 'recording' }
VkCommandBuffer >> recordBarrier: aMemoryBarrier [
	"A memory barrier recorded on its own, through the dependency that carries one."

	self recordDependency: (self class dependencyForBarrier: aMemoryBarrier)
]

{ #category : 'recording' }
VkCommandBuffer >> recordBlitWithin: anImage region: aBlit filter: aFilter [
	"The one place a blit is recorded: from one level of an image into another level of the
	 same image, which is all a mip chain asks. The source level must be in transferSrc and the
	 destination in transferDst already. The driver reads the region during this call, so it is
	 freed by whoever built it."

	Vk
		cmdBlitImage: handle
		srcImage: anImage handle
		srcImageLayout: VkImageLayout transferSrcOptimal
		dstImage: anImage handle
		dstImageLayout: VkImageLayout transferDstOptimal
		regionCount: self class regionsPerCopy
		regions: aBlit getHandle
		filter: aFilter
]

{ #category : 'recording' }
VkCommandBuffer >> recordCopyOf: anImage layout: layout toBuffer: aBuffer region: aRegion [
	"The one place an image to buffer copy is recorded. The driver reads the region during this
	 call, so it must still be alive here and is freed by whoever built it."

	Vk
		cmdCopyImageToBuffer: handle
		srcImage: anImage handle
		srcImageLayout: layout
		dstBuffer: aBuffer handle
		regionCount: self class regionsPerCopy
		regions: aRegion getHandle
]

{ #category : 'recording' }
VkCommandBuffer >> recordCopyOfBuffer: aBuffer toImage: anImage layout: layout region: aRegion [
	"The one place a buffer to image copy is recorded. The driver reads the region during this
	 call, so it must still be alive here and is freed by whoever built it. The image has to be
	 in the layout named here already, which is what the barrier before this call is for."

	Vk
		cmdCopyBufferToImage: handle
		srcBuffer: aBuffer handle
		dstImage: anImage handle
		dstImageLayout: layout
		regionCount: self class regionsPerCopy
		regions: aRegion getHandle
]

{ #category : 'recording' }
VkCommandBuffer >> recordDependency: aDependencyInfo [
	"The one place a pipeline barrier is recorded. The driver reads the dependency info and the
	 barriers it points at during this call, so both must still be alive here; the dependency is
	 freed once the call has returned and the barriers are freed by whoever built them."

	[ Vk cmdPipelineBarrier2: handle dependencyInfo: aDependencyInfo getHandle ] ensure: [
		aDependencyInfo getHandle free ]
]

{ #category : 'recording' }
VkCommandBuffer >> recordFillOfBuffer: aBuffer with: aWord [
	"Every word of that buffer set to that word, recorded and not submitted. It is a transfer
	 command and not a mapped write, so it reaches memory the host never sees and a caller that
	 clears a device buffer pays no copy for it."

	Vk
		cmdFillBuffer: handle
		dstBuffer: aBuffer handle
		dstOffset: self class wholeBufferOffset
		size: aBuffer size
		data: aWord
]

{ #category : 'recording' }
VkCommandBuffer >> recordImageBarrier: anImageBarrier [
	"An image barrier recorded on its own, through the dependency that carries one. The
	 barrier must outlive this call and is freed by whoever built it."

	self recordDependency: (self class dependencyForImageBarrier: anImageBarrier)
]

{ #category : 'recording' }
VkCommandBuffer >> recordRenderPassBeginWith: aBeginInfo [
	"The one place a render pass is opened. The driver reads the begin info and the clear values
	 it points at during this call, so both must still be alive here."

	Vk
		cmdBeginRenderPass: handle
		renderPassBegin: aBeginInfo getHandle
		contents: self class subpassContents
]

{ #category : 'recording' }
VkCommandBuffer >> recordScissor: aRect [
	"The one sender of vkCmdSetScissor in the project. The driver reads the rectangle as it
	 records, so the structure must outlive this call and the caller frees it."

	Vk
		cmdSetScissor: handle
		firstScissor: self class firstScissorIndex
		scissorCount: self class scissorsPerCommand
		scissors: aRect getHandle
]

{ #category : 'recording' }
VkCommandBuffer >> recordViewport: aViewport [
	"The one sender of vkCmdSetViewport in the project. The driver reads the viewport as it
	 records, so the structure must outlive this call and the caller frees it."

	Vk
		cmdSetViewport: handle
		firstViewport: self class firstViewportIndex
		viewportCount: self class viewportsPerCommand
		viewports: aViewport getHandle
]

{ #category : 'recording' }
VkCommandBuffer >> setScissor: aPoint [
	"Bind one scissor rectangle covering a target of this extent, which clips nothing."

	| scissor |
	scissor := self class scissorForExtent: aPoint.
	[ self recordScissor: scissor ] ensure: [ scissor getHandle free ]
]

{ #category : 'recording' }
VkCommandBuffer >> setViewport: aPoint [
	"Bind one viewport covering a target of this extent."

	| viewport |
	viewport := self class viewportForExtent: aPoint.
	[ self recordViewport: viewport ] ensure: [ viewport getHandle free ]
]
