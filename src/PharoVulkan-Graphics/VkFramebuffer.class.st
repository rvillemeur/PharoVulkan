"
Vulkan framebuffer. Wraps a VkFramebuffer_H binding image views to a render pass for one extent, one framebuffer per swapchain image on the window path and one for an offscreen target. The views are given in the order the pass declares its attachments: the colour view alone where the pass tests no depth, and the colour view then the depth view where it does, which is what the letter F renders into. Build one with on:renderPass:imageView:extent: for a single view and with on:renderPass:imageViews:extent: for several; the request is written by createInfoForRenderPass:attachments:count:extent: over the run of handles attachmentsOutsideObjectMemory: lays out, and handleForCreateInfo:on: is the only caller of vkCreateFramebuffer.
"
Class {
	#name : 'VkFramebuffer',
	#superclass : 'Object',
	#instVars : [
		'handle',
		'device'
	],
	#category : 'PharoVulkan-Graphics-Targets',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Targets'
}

{ #category : 'constants' }
VkFramebuffer class >> attachmentByteCount [
	"Delegates so the stride has one home: the run is laid out for the create info structure
	 that points at it, and that structure names the width of an entry."

	^ VkFramebufferCreateInfo attachmentByteCount
]

{ #category : 'instance creation' }
VkFramebuffer class >> attachmentsOutsideObjectMemory: aCollectionOfViews [
	"The attachment views as the run of handles the request points at, outside object memory
	 so the garbage collector cannot move them while the driver reads them. The caller owns
	 the block and must free it."

	| run |
	run := ExternalAddress allocate:
		       aCollectionOfViews size * self attachmentByteCount.
	aCollectionOfViews doWithIndex: [ :each :index |
		run
			pointerAt: index - 1 * self attachmentByteCount + 1
			put: each getHandle ].
	^ run
]

{ #category : 'constants' }
VkFramebuffer class >> attachmentsPerFramebuffer [
	"One colour attachment: a framebuffer of the triangle path or of the offscreen target
	 renders into a single image and tests no depth. A framebuffer that tests depth binds a
	 depth view after the colour one, and its count is read from the views it is given rather
	 than from here."

	^ 1
]

{ #category : 'instance creation' }
VkFramebuffer class >> createInfoForRenderPass: aRenderPassHandle attachments: anAttachmentRun count: anInteger extent: aPoint [
	"The request every framebuffer here is created from. The attachment run is written by
	 attachmentsOutsideObjectMemory: and stays the caller's to free; this request only points
	 at it, and the count says how many handles of it the driver reads. The flags are the
	 zeros a fresh block holds. The caller frees getHandle."

	| info |
	info := VkFramebufferCreateInfo externalInstance.
	info
		renderPass: aRenderPassHandle;
		attachmentCount: anInteger;
		pAttachments: anAttachmentRun;
		width: aPoint x;
		height: aPoint y;
		layers: self layersPerFramebuffer.
	^ info
]

{ #category : 'instance creation' }
VkFramebuffer class >> createInfoForRenderPass: aRenderPassHandle attachments: anAttachmentRun extent: aPoint [
	"The request for a framebuffer binding the colour attachment alone, which is what the
	 triangle path and the offscreen target ask for."

	^ self
		  createInfoForRenderPass: aRenderPassHandle
		  attachments: anAttachmentRun
		  count: self attachmentsPerFramebuffer
		  extent: aPoint
]

{ #category : 'instance creation' }
VkFramebuffer class >> handleForCreateInfo: aCreateInfo on: aDevice [
	"The one call to vkCreateFramebuffer in the project. The out parameter is freed whichever
	 way the call goes, and the result is checked before the handle is read: reading it after
	 a failed call would dereference whatever the out parameter held."

	| out result |
	out := ExternalAddress allocate: ExternalAddress wordSize.
	^ [ result := Vk
		           createFramebuffer: aDevice handle
		           createInfo: aCreateInfo getHandle
		           allocator: ExternalAddress null
		           pFramebuffer: out.
	  Vk checkResult: result.
	  VkFramebuffer_H fromHandle: (out pointerAt: 1) ] ensure: [ out free ]
]

{ #category : 'constants' }
VkFramebuffer class >> layersPerFramebuffer [
	"One layer: neither the window path nor the offscreen target renders into a layered
	 image."

	^ 1
]

{ #category : 'instance creation' }
VkFramebuffer class >> on: aVkDevice renderPass: aRenderPass imageView: anImageView extent: aPoint [
	"The extent is one point rather than a width and a height: the request takes a point, and
	 both callers had one to begin with."

	^ self new
		  initializeDevice: aVkDevice
		  renderPass: aRenderPass
		  imageView: anImageView
		  extent: aPoint
]

{ #category : 'instance creation' }
VkFramebuffer class >> on: aVkDevice renderPass: aRenderPass imageViews: aCollectionOfViews extent: aPoint [
	"A framebuffer over several views, in the order the pass declares its attachments. The
	 extent is one point rather than a width and a height: the request takes a point, and
	 every caller has one to begin with."

	^ self new
		  initializeDevice: aVkDevice
		  renderPass: aRenderPass
		  imageViews: aCollectionOfViews
		  extent: aPoint
]

{ #category : 'lifecycle' }
VkFramebuffer >> destroy [

	handle ifNotNil: [
			Vk
				destroyFramebuffer: device handle
				framebuffer: handle
				allocator: ExternalAddress null.
			handle invalidate.
			handle := nil ]
]

{ #category : 'accessing' }
VkFramebuffer >> handle [
    ^ handle
]

{ #category : 'initialization' }
VkFramebuffer >> initializeDevice: aVkDevice renderPass: aRenderPass imageView: anImageView extent: aPoint [
	"A framebuffer binding the colour view alone."

	^ self
		  initializeDevice: aVkDevice
		  renderPass: aRenderPass
		  imageViews: { anImageView }
		  extent: aPoint
]

{ #category : 'initialization' }
VkFramebuffer >> initializeDevice: aVkDevice renderPass: aRenderPass imageViews: aCollectionOfViews extent: aPoint [
	"One framebuffer binding a run of views to a render pass, in the order the pass declares
	 its attachments: the colour view first and, where the pass tests depth, the depth view
	 after it. The attachment run and the request are both freed whichever way the creation
	 goes, innermost first: the driver reads both during the call and neither afterwards."

	| run |
	device := aVkDevice.
	run := self class attachmentsOutsideObjectMemory: aCollectionOfViews.
	handle := [ | info |
	          info := self class
		                  createInfoForRenderPass: aRenderPass handle
		                  attachments: run
		                  count: aCollectionOfViews size
		                  extent: aPoint.
	          [ self class handleForCreateInfo: info on: device ] ensure: [
		          info getHandle free ] ] ensure: [ run free ]
]
