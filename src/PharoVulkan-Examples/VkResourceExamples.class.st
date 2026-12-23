"
Examples of the resources a kernel is dispatched through, each created on the device of this machine: a storage buffer of four floats, a command pool on the compute queue and a buffer allocated from it, a descriptor pool and the set layout of a two-buffer kernel, and a colour attachment image.

These own driver objects. Each example creates what it answers and destroys everything it created but the object it hands back, so the inspector has something live to open and the rest is given back before the click ends.
"
Class {
	#name : 'VkResourceExamples',
	#superclass : 'Object',
	#category : 'PharoVulkan-Examples-Compute',
	#package : 'PharoVulkan-Examples',
	#tag : 'Compute'
}

{ #category : 'examples' }
VkResourceExamples class >> borrowedImageMovedToTransferDestinationOnThisMachine [
	"One click: an image of someone else''s, moved to the layout a copy into it writes to. The
	 handle comes from an image created here, which stands in for the swapchain image a frame
	 that ends on the device draws into; the borrowed image records the transition, the queue
	 runs it, and the lender is destroyed before the borrowed image is handed back. The Image
	 tab then shows a layout of transferDstOptimal over a handle it reports as dead, and says
	 the handle was never its own to destroy."

	<sampleInstance>
	| context lender borrowed pool |
	context := VkContext offscreenGraphicsContext.
	^ [ lender := VkImage
		              on: context device
		              format: VkFormat b8g8r8a8Unorm
		              extent: VkImage exampleExtent
		              usage: VkImageUsage transferDstBit.
	  borrowed := VkBorrowedImage
		              on: context device
		              handle: lender handle
		              format: VkFormat b8g8r8a8Unorm
		              extent: VkImage exampleExtent
		              usage: VkImageUsage transferDstBit.
	  pool := context device createCommandPool: context computeQueueFamily.
	  [ | buffer |
	  buffer := pool allocateBuffer.
	  buffer begin.
	  borrowed transitionTo: VkImageLayout transferDstOptimal in: buffer.
	  buffer end.
	  context computeQueue submit: buffer andWait: true ] ensure: [ pool destroy ].
	  borrowed destroy.
	  lender destroy.
	  borrowed ] ensure: [ context destroy ]
]

{ #category : 'examples' }
VkResourceExamples class >> bufferFromTheComputePoolOnThisMachine [
	"One click: the primary command buffer a compute dispatch here records into, cut from a
	 pool on this machine's compute queue family. The pool is destroyed with its context, which
	 frees the buffer with it, so the Buffer tab shows the level and the family it was
	 allocated with over a handle it reports as dead. Where no device is available it answers
	 an unallocated buffer, which is what the inspector should show on such a machine."

	<sampleInstance>
	| context |
	context := [ VkContext computeContext ]
		           on: VkError
		           do: [ :error | nil ].
	context ifNil: [ ^ VkCommandBuffer new ].
	^ [
	  | pool |
	  pool := context device createCommandPool: context computeQueueFamily.
	  [ pool allocateBuffer ] ensure: [ pool destroy ] ] ensure: [
		  context destroy ]
]

{ #category : 'examples' }
VkResourceExamples class >> cameraDescriptorsOfTheLetterCircle [
	"One click: the uniform buffer, the layout, the pool and the set a camera's matrix reaches the
	 vertex half through, built on whatever device this machine offers, given one camera and
	 released with their context, which is what the Lifecycle tab shows."

	<sampleInstance>
	| context descriptors |
	context := [ VkContext offscreenGraphicsContext ]
		           on: VkError
		           do: [ :error | nil ].
	context ifNil: [ ^ PVCameraDescriptors new ].
	^ [
	  descriptors := PVCameraDescriptors on: context.
	  descriptors writeCamera: PVGeometryExamples cameraAnEighthRoundItsCircle.
	  descriptors destroy.
	  descriptors ] ensure: [ context destroy ]
]

{ #category : 'textures' }
VkResourceExamples class >> checkerDescriptorsOnThisMachine [
	"One click: the checkerboard uploaded, its chain blitted on the GPU, a sampler and a set
	 bound to it, then every one of them released, so the Lifecycle tab shows each slot
	 released. Inspect it before the destroy to see them held."

	<sampleInstance>
	| context descriptors |
	context := VkContext offscreenGraphicsContext.
	^ [
	  descriptors := PVTexturedFDrawing new descriptorsOn: context.
	  descriptors destroy.
	  descriptors ] ensure: [ context destroy ]
]

{ #category : 'examples' }
VkResourceExamples class >> colorAttachmentOnThisMachine [
	"One click: the colour attachment an offscreen render would draw into on whatever device
	 this image finds, with its view created, then destroyed before it is handed back. Format,
	 extent, usage and the memory size the driver asked for live in the instance, so the
	 object still answers them after its handles and its context have gone."

	<sampleInstance>
	| context image |
	context := VkContext offscreenGraphicsContext.
	^ [
	  image := VkImage
		           on: context device
		           format: VkFormat b8g8r8a8Unorm
		           extent: VkImage exampleExtent
		           usage:
		           (VkImageUsage colorAttachmentBit bitOr: VkImageUsage transferSrcBit).
	  image createView.
	  image destroy.
	  image ] ensure: [ context destroy ]
]

{ #category : 'examples' }
VkResourceExamples class >> layoutForATwoBufferKernelOnThisMachine [
	"One click: the layout a kernel reading one buffer and writing another is created from,
	 built on this machine's device and then destroyed with its context. The bindings live in
	 the instance, so the Bindings tab still answers after the handle and the device have
	 gone."

	<sampleInstance>
	| context |
	context := [ VkContext computeContext ]
		           on: VkError
		           do: [ :error | nil ].
	context ifNil: [ ^ VkDescriptorSetLayout new ].
	^ [
	  | kernelLayout |
	  kernelLayout := VkDescriptorSetLayout on: context device.
	  0 to: 1 do: [ :binding |
		  kernelLayout
			  addStorageBufferBinding: binding
			  stageFlags: VkShaderStage computeBit ].
	  kernelLayout create.
	  kernelLayout destroy.
	  kernelLayout ] ensure: [ context destroy ]
]

{ #category : 'examples' }
VkResourceExamples class >> mipmappedImageOnThisMachine [
	"One click: an image with as many mip levels as this device can build by linear blits for a
	 256 by 256 texture, its levels filled from the first by the chain and left ready to be
	 sampled, then destroyed before it is handed back. The Image tab shows the levels it was made
	 with beside the length of a full chain, which differ on a device whose format cannot be
	 filtered linearly, and a layout of shaderReadOnlyOptimal."

	<sampleInstance>
	| context image pool |
	context := VkContext offscreenGraphicsContext.
	^ [
	  | extent |
	  extent := VkImage exampleExtent.
	  image := VkImage
		           on: context device
		           format: VkFormat r8g8b8a8Unorm
		           extent: extent
		           usage: VkImageUsage transferSrcBit | VkImageUsage transferDstBit
			           | VkImageUsage sampledBit
		           levels: (VkImage
				            levelsToSample: extent
				            format: VkFormat r8g8b8a8Unorm
				            on: context physicalDevice).
	  pool := context device createCommandPool: context computeQueueFamily.
	  [
	  | buffer |
	  buffer := pool allocateBuffer.
	  buffer begin.
	  image transitionTo: VkImageLayout transferDstOptimal in: buffer.
	  image recordMipChainIn: buffer.
	  buffer end.
	  context computeQueue submit: buffer andWait: true ] ensure: [ pool destroy ].
	  image destroy.
	  image ] ensure: [ context destroy ]
]

{ #category : 'examples' }
VkResourceExamples class >> poolForTheComputeQueueOnThisMachine [
	"One click: the pool every compute dispatch here allocates its command buffer from, created
	 for this machine's compute queue family and then destroyed with its context. The family
	 and the flags live in the instance, so the Pool tab still answers afterwards. Where no
	 device is available it answers an unmade pool, which is what the inspector should show on
	 such a machine."

	<sampleInstance>
	| context |
	context := [ VkContext computeContext ]
		           on: VkError
		           do: [ :error | nil ].
	context ifNil: [ ^ VkCommandPool new ].
	^ [
	  | pool |
	  pool := context device createCommandPool: context computeQueueFamily.
	  pool destroy.
	  pool ] ensure: [ context destroy ]
]

{ #category : 'textures' }
VkResourceExamples class >> samplerOnThisMachine [
	"One click: the sampler the textured letter F reads its checkerboard through, created over
	 every level of the texture on whatever device this machine offers and released before it
	 is handed back. The Sampler tab reads its modes from the request it was built with."

	<sampleInstance>
	| context sampler |
	context := VkContext offscreenGraphicsContext.
	^ [
	  sampler := VkSampler on: context device levels: PVCheckerTexture levelCount.
	  sampler destroy.
	  sampler ] ensure: [ context destroy ]
]

{ #category : 'examples' }
VkResourceExamples class >> storageBufferOfFourFloats [
	"One click: a buffer whose capacity rule can be read in the inspector. The size lives in
	 the instance, so the object still answers after its handle and its context have gone."

	<sampleInstance>
	| context buffer |
	context := VkContext computeContext.
	^ [
	  buffer := VkBuffer
		            on: context device
		            size: VkBuffer exampleByteSize
		            usage: VkBuffer storageBufferUsage.
	  buffer destroy.
	  buffer ] ensure: [ context destroy ]
]

{ #category : 'examples' }
VkResourceExamples class >> storageBufferPoolForThreeBuffers [
	"One click: the pool a three-buffer compute kernel allocates, with one set allocated out
	 of it, then released with its context. The two counts and the allocation count live in
	 the instance, so the pool still answers after its handle and its device have gone, which
	 is what the Pool tab shows."
	<sampleInstance>
	| context |
	context := [ VkContext computeContext ]
		           on: VkError
		           do: [ :error | nil ].
	context ifNil: [ ^ VkDescriptorPool new ].
	^ [
	  | pool setLayout set |
	  setLayout := VkDescriptorSetLayout on: context device.
	  0 to: VkDescriptorPool exampleDescriptorCount - 1 do: [ :binding |
		  setLayout
			  addStorageBufferBinding: binding
			  stageFlags: VkShaderStage computeBit ].
	  setLayout create.
	  pool := VkDescriptorPool
		          on: context device
		          maxSets: VkDescriptorPool exampleMaxSets
		          descriptorCount: VkDescriptorPool exampleDescriptorCount.
	  set := pool allocateSet: setLayout.
	  set handle invalidate.
	  pool destroy.
	  setLayout destroy.
	  pool ] ensure: [ context destroy ]
]
