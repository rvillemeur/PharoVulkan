"
Vulkan render pass with a colour attachment and, where a scene tests depth, a depth attachment after it. The colour attachment is cleared on load, kept on store, and left in the layout the variant asks for — presentSrcKHR for the window path, transferSrcOptimal for the offscreen path, which is why a copy out of an offscreen image needs no barrier in front of it. The depth attachment is cleared on load and discarded on store, since nothing outside the pass reads it, and it stays in the layout a subpass reads it in. Build one with createColorPassDevice:format: or createOffscreenColorPassDevice:format: for colour alone, and with createColorAndDepthPassDevice:format:depthFormat: or createOffscreenColorAndDepthPassDevice:format:depthFormat: for a pass that tests depth; hasDepthAttachment is what a pipeline created against the pass asks, rather than being told a second time. The structures the driver reads are declared rather than counted out in bytes: attachmentRunForFormat:finalLayout:depthFormat: sizes the attachment run and describeColourAttachment:format:finalLayout: and describeDepthAttachment:format: fill its elements, colorAttachmentReference and depthAttachmentReference name them by index, subpassDescriptionReading:depth: is the one subpass and createInfoForAttachments:subpass: the request, with handleForCreateInfo:on: the only caller of vkCreateRenderPass.
"
Class {
	#name : 'VkRenderPass',
	#superclass : 'Object',
	#instVars : [
		'handle',
		'device',
		'depthFormat'
	],
	#category : 'PharoVulkan-Graphics-Pipeline',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Pipeline'
}

{ #category : 'instance creation' }
VkRenderPass class >> attachmentDescriptionForFormat: aFormat finalLayout: aLayout [
	"One colour attachment on its own, outside any run. The fields are written by the same
	 method that fills the colour element of a run, so a single description and the first
	 element of a run cannot describe the attachment differently. The caller frees getHandle."

	^ self
		  describeColourAttachment: VkAttachmentDescription externalInstance
		  format: aFormat
		  finalLayout: aLayout
]

{ #category : 'instance creation' }
VkRenderPass class >> attachmentRunForFormat: aColourFormat finalLayout: aLayout depthFormat: aDepthFormatOrNil [
	"One contiguous run of attachment descriptions, which is how the driver reads the array the
	 request points at. The colour attachment is always the first, because the colour reference
	 names it by index; a depth format adds the second, and nil means a pass that tests no
	 depth. The caller frees the run through its first element's store."

	| run |
	run := VkAttachmentDescription externalArrayOf:
		       (self attachmentsForDepthFormat: aDepthFormatOrNil).
	self
		describeColourAttachment: run first
		format: aColourFormat
		finalLayout: aLayout.
	aDepthFormatOrNil ifNotNil: [ :depthFormat |
		self describeDepthAttachment: run second format: depthFormat ].
	^ run
]

{ #category : 'constants' }
VkRenderPass class >> attachmentsForDepthFormat: aDepthFormatOrNil [
	"How many attachments a pass declares: the colour one on its own, or the colour one and a
	 depth one after it."

	^ aDepthFormatOrNil
		  ifNil: [ self attachmentsOfAColourOnlyPass ]
		  ifNotNil: [ self attachmentsOfAColourOnlyPass + 1 ]
]

{ #category : 'constants' }
VkRenderPass class >> attachmentsOfAColourOnlyPass [
	"One attachment: a pass that tests no depth renders into a single colour image. A pass that
	 tests depth declares the depth attachment after it, which is what attachmentsForDepthFormat:
	 counts."

	^ 1
]

{ #category : 'instance creation' }
VkRenderPass class >> colorAttachmentReference [
	"Which attachment the subpass reads, and in which layout. The attachment index is zero,
	 which a fresh block already holds, and it is written anyway so the reference says which
	 attachment it means rather than relying on the block. The caller frees getHandle."

	| reference |
	reference := VkAttachmentReference externalInstance.
	reference
		attachment: self firstAttachmentIndex;
		layout: VkImageLayout colorAttachmentOptimal.
	^ reference
]

{ #category : 'constants' }
VkRenderPass class >> colorAttachmentsPerSubpass [
	"The one attachment of the pass is the one colour attachment of its subpass."

	^ 1
]

{ #category : 'instance creation' }
VkRenderPass class >> createColorAndDepthPassDevice: aVkDevice format: colorFormat depthFormat: aDepthFormat [
	"The window variant of a pass that tests depth: the colour attachment ends up ready to
	 present, and the depth attachment is cleared on load and discarded on store. A nil depth format leaves the depth attachment
	 out, which is how a flat window scene asks for its pass."

	^ self new
		  initializeDevice: aVkDevice
		  format: colorFormat
		  finalLayout: VkImageLayout presentSrcKHR
		  depthFormat: aDepthFormat
]

{ #category : 'instance creation' }
VkRenderPass class >> createColorPassDevice: aVkDevice format: colorFormat [
    ^ self new initializeDevice: aVkDevice format: colorFormat
]

{ #category : 'instance creation' }
VkRenderPass class >> createInfoForAttachment: anAttachmentDescription subpass: aSubpassDescription [
	"A request for a pass with one attachment, which is every pass of the triangle path."

	^ self
		  createInfoForAttachments: { anAttachmentDescription }
		  subpass: aSubpassDescription
]

{ #category : 'instance creation' }
VkRenderPass class >> createInfoForAttachments: aCollectionOfDescriptions subpass: aSubpassDescription [
	"The request every render pass here is created from. The descriptions and the subpass stay
	 the caller's to free; this request only points at them, and the count comes from the
	 collection rather than from a constant, so a pass with a depth attachment declares two
	 without anything else to keep in step. The descriptions must lie in one run, which is what
	 attachmentRunForFormat:finalLayout:depthFormat: answers. The flags, the dependency count
	 and the dependency pointer are what a fresh block holds: a pass with one subpass has
	 nothing for a dependency to order. The caller frees getHandle."

	| info |
	info := VkRenderPassCreateInfo externalInstance.
	info
		attachmentCount: aCollectionOfDescriptions size;
		pAttachments: aCollectionOfDescriptions first;
		subpassCount: self subpassesPerPass;
		pSubpasses: aSubpassDescription.
	^ info
]

{ #category : 'instance creation' }
VkRenderPass class >> createOffscreenColorAndDepthPassDevice: aVkDevice format: colorFormat depthFormat: aDepthFormat [
	"The offscreen variant of a pass that tests depth: the colour attachment ends up ready to
	 be copied out, and the depth attachment is cleared on load and discarded on store, since
	 nothing reads it once the frame is drawn."

	^ self new
		  initializeDevice: aVkDevice
		  format: colorFormat
		  finalLayout: VkImageLayout transferSrcOptimal
		  depthFormat: aDepthFormat
]

{ #category : 'instance creation' }
VkRenderPass class >> createOffscreenColorPassDevice: aVkDevice format: colorFormat [
	"The offscreen variant: the attachment ends up ready to be copied out, which is why the
	 readback path needs no image barrier of its own."

	^ self new
		  initializeDevice: aVkDevice
		  format: colorFormat
		  finalLayout: VkImageLayout transferSrcOptimal
]

{ #category : 'constants' }
VkRenderPass class >> depthAttachmentIndex [
	"A reference names an attachment by its index in the request's attachment run, and the
	 depth attachment is written after the colour one."

	^ self firstAttachmentIndex + 1
]

{ #category : 'instance creation' }
VkRenderPass class >> depthAttachmentReference [
	"Which attachment the subpass tests depth against, and in which layout. The depth
	 attachment is the second of the run, after the colour one."

	| reference |
	reference := VkAttachmentReference externalInstance.
	reference
		attachment: self depthAttachmentIndex;
		layout: VkImageLayout depthStencilAttachmentOptimal.
	^ reference
]

{ #category : 'instance creation' }
VkRenderPass class >> describeColourAttachment: aDescription format: aFormat finalLayout: aLayout [
	"The colour attachment of every pass here: cleared on load, kept on store, its stencil
	 halves unused, entering the pass undefined and leaving it in the layout the caller names.
	 That layout is the only thing the two pass variants differ in. The flags are the zeros a
	 fresh block holds."

	aDescription
		format: aFormat;
		samples: VkRenderConfig sampleCount1Bit;
		loadOp: VkAttachmentLoadOp clear;
		storeOp: VkAttachmentStoreOp store;
		stencilLoadOp: VkAttachmentLoadOp dontCare;
		stencilStoreOp: VkAttachmentStoreOp dontCare;
		initialLayout: VkImageLayout undefined;
		finalLayout: aLayout.
	^ aDescription
]

{ #category : 'instance creation' }
VkRenderPass class >> describeDepthAttachment: aDescription format: aFormat [
	"The depth attachment of a pass that tests depth: cleared on load, discarded on store,
	 since nothing outside the pass reads the depth image, and left in the layout a subpass
	 reads it in. The stencil halves are unused: no format here carries a stencil."

	aDescription
		format: aFormat;
		samples: VkRenderConfig sampleCount1Bit;
		loadOp: VkAttachmentLoadOp clear;
		storeOp: VkAttachmentStoreOp dontCare;
		stencilLoadOp: VkAttachmentLoadOp dontCare;
		stencilStoreOp: VkAttachmentStoreOp dontCare;
		initialLayout: VkImageLayout undefined;
		finalLayout: VkImageLayout depthStencilAttachmentOptimal.
	^ aDescription
]

{ #category : 'constants' }
VkRenderPass class >> firstAttachmentIndex [
	"A reference names an attachment by its index in the request's attachment run, and the
	 only attachment of these passes is the first. Zero, so a zeroed reference already names
	 it, but it is named here because the value is an index rather than an absence."

	^ 0
]

{ #category : 'instance creation' }
VkRenderPass class >> handleForCreateInfo: aCreateInfo on: aDevice [
	"The one call to vkCreateRenderPass in the project. The out parameter is freed whichever
	 way the call goes, and the result is checked before the handle is read: reading it after
	 a failed call would dereference whatever the out parameter held."

	| out result |
	out := ExternalAddress allocate: ExternalAddress wordSize.
	^ [ result := Vk
		           createRenderPass: aDevice handle
		           createInfo: aCreateInfo getHandle
		           allocator: ExternalAddress null
		           pRenderPass: out.
	  Vk checkResult: result.
	  VkRenderPass_H fromHandle: (out pointerAt: 1) ] ensure: [ out free ]
]

{ #category : 'instance creation' }
VkRenderPass class >> subpassDescriptionReading: anAttachmentReference [
	"A subpass that tests no depth, which is every pass of the triangle path."

	^ self subpassDescriptionReading: anAttachmentReference depth: nil
]

{ #category : 'instance creation' }
VkRenderPass class >> subpassDescriptionReading: anAttachmentReference depth: aDepthReferenceOrNil [
	"The one subpass of every pass here: it binds the graphics slot, reads the reference as its
	 only colour attachment and tests depth against the second reference when one is given. The
	 bind point is zero, so the zeroed block already asks for graphics and nothing is written
	 for it. The input, resolve and preserved attachments stay the null pointers and zero counts
	 of the fresh block. The references stay the caller's to free; this description only points
	 at them. The caller frees getHandle."

	| description |
	description := VkSubpassDescription externalInstance.
	description
		pipelineBindPoint: VkPipelineBindPoint graphics;
		colorAttachmentCount: self colorAttachmentsPerSubpass;
		pColorAttachments: anAttachmentReference.
	aDepthReferenceOrNil ifNotNil: [ :depthReference |
		description pDepthStencilAttachment: depthReference ].
	^ description
]

{ #category : 'constants' }
VkRenderPass class >> subpassesPerPass [
	"One subpass, which is why no pass here needs a dependency: there is nothing for a
	 dependency to order."

	^ 1
]

{ #category : 'lifecycle' }
VkRenderPass >> destroy [

	handle ifNotNil: [
			Vk
				destroyRenderPass: device handle
				renderPass: handle
				allocator: ExternalAddress null.
			handle invalidate.
			handle := nil ]
]

{ #category : 'accessing' }
VkRenderPass >> handle [
    ^ handle
]

{ #category : 'initialization' }
VkRenderPass >> handleForAttachmentRun: aRun [
	"The pass built around one attachment run. Each structure the driver reads is allocated by
	 the step that needs it and given back by that same step, innermost first: each one is
	 pointed at by the one built after it, so none may go before the call returns. This step
	 owns the colour reference."

	| colourReference |
	colourReference := self class colorAttachmentReference.
	^ [ self handleForAttachmentRun: aRun colour: colourReference ] ensure: [
		  colourReference getHandle free ]
]

{ #category : 'initialization' }
VkRenderPass >> handleForAttachmentRun: aRun colour: aColourReference [
	"The depth reference exists only where the pass has a depth attachment, and is given back
	 here whichever way the creation goes."

	| depthReference |
	depthReference := self hasDepthAttachment
		                  ifTrue: [ self class depthAttachmentReference ]
		                  ifFalse: [ nil ].
	^ [
	  self
		  handleForAttachmentRun: aRun
		  colour: aColourReference
		  depth: depthReference ] ensure: [
		  depthReference ifNotNil: [ :each | each getHandle free ] ]
]

{ #category : 'initialization' }
VkRenderPass >> handleForAttachmentRun: aRun colour: aColourReference depth: aDepthReferenceOrNil [
	"The one subpass of the pass, reading the colour attachment and, where there is one, the
	 depth attachment. The subpass is given back once the pass is created."

	| subpass |
	subpass := self class
		           subpassDescriptionReading: aColourReference
		           depth: aDepthReferenceOrNil.
	^ [ self handleForAttachmentRun: aRun subpass: subpass ] ensure: [
		  subpass getHandle free ]
]

{ #category : 'initialization' }
VkRenderPass >> handleForAttachmentRun: aRun subpass: aSubpass [
	"The request the driver reads, given back once the pass is created."

	| info |
	info := self class createInfoForAttachments: aRun subpass: aSubpass.
	^ [ self class handleForCreateInfo: info on: device ] ensure: [
		  info getHandle free ]
]

{ #category : 'accessing' }
VkRenderPass >> hasDepthAttachment [
	"Whether this pass declares a depth attachment beside its colour one. The pipeline created
	 against the pass asks this rather than being told a second time, so the two cannot
	 disagree: a pipeline with a depth-stencil state and a pass without the attachment is
	 refused by the driver."

	^ depthFormat notNil
]

{ #category : 'initialization' }
VkRenderPass >> initializeDevice: aVkDevice format: colorFormat [
	"The window variant: the attachment ends up ready to present."

	^ self
		  initializeDevice: aVkDevice
		  format: colorFormat
		  finalLayout: VkImageLayout presentSrcKHR
]

{ #category : 'initialization' }
VkRenderPass >> initializeDevice: aVkDevice format: colorFormat finalLayout: aFinalLayout [
	"A pass with colour alone, which is every pass of the triangle path."

	^ self
		  initializeDevice: aVkDevice
		  format: colorFormat
		  finalLayout: aFinalLayout
		  depthFormat: nil
]

{ #category : 'initialization' }
VkRenderPass >> initializeDevice: aVkDevice format: colorFormat finalLayout: aFinalLayout depthFormat: aDepthFormatOrNil [
	"finalLayout is where the render pass leaves the colour attachment when the subpass ends.
	 The window path asks for presentSrcKHR, the offscreen path for transferSrcOptimal; because
	 the render pass performs that transition itself, a copy out of the image needs no image
	 barrier in front of it. A depth format adds a second attachment the subpass tests against,
	 and nil leaves the pass with colour alone.
	 The attachment run is freed whichever way the creation goes, and after the structures that
	 point at it: the driver reads all of them during the call and none of them afterwards."

	| run |
	device := aVkDevice.
	depthFormat := aDepthFormatOrNil.
	run := self class
		       attachmentRunForFormat: colorFormat
		       finalLayout: aFinalLayout
		       depthFormat: aDepthFormatOrNil.
	handle := [ self handleForAttachmentRun: run ] ensure: [
		          run first getHandle free ]
]
