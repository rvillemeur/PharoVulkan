"
I draw the solid letter F in a window and turn it about the y axis, one revolution every `exampleFrameCount` frames, which is what makes the extruded sides and the depth test visible: a still picture of the F seen square on shows neither.

I own what only a window needs — the surface, the swapchain, one depth image every framebuffer shares, a framebuffer over each swapchain view, and the semaphores and fence of the frame cycle — and leave the drawing objects to `PVVertexScene`, my superclass. One depth image is enough because the fence lets only one frame be in flight at a time.

`renderFrame` draws one frame and answers the swapchain index it drew into. It pushes the matrix of the turn the frame stands at: `framesDrawn` counts the frames, `turn` asks `turnForFrame:ofCount:` where that puts the letter, and `PVLetterF class >> matrixForTurn:` builds the matrix the offscreen scene renders with, so the window shows the picture the suite asserts.

`turnTheF` is the open-ended run: it opens a window and turns the F in a process of its own until the OS close button is pressed, answering the live scene at once; that process then releases everything in reverse order of creation. `turnTheFWith:` is the bounded run, `exampleFrameCount` frames or fewer if the window is closed first, with a hook evaluated on the live scene before the teardown, which is how an example hands back one object of the chain. The one-click example is `PVSceneExamples class >> openTurningColouredF`.
"
Class {
	#name : 'PVWindowColouredFScene',
	#superclass : 'PVVertexScene',
	#instVars : [
		'surface',
		'swapchain',
		'framebuffers',
		'depthImage',
		'imageAvailable',
		'renderFinished',
		'inFlightFence',
		'letterF',
		'framesDrawn'
	],
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Scenes'
}

{ #category : 'constants' }
PVWindowColouredFScene class >> exampleExtent [
	"The size of the window the example opens. The same as the triangle's, so the two examples
	 put a window of one size on the screen."

	^ 800 @ 600
]

{ #category : 'constants' }
PVWindowColouredFScene class >> exampleFrameCount [
	"How many frames the example draws. The turn is spread over all of them, so this is also
	 how finely the revolution is cut."

	^ 300
]

{ #category : 'instance creation' }
PVWindowColouredFScene class >> prepare: aVkContext backendWindow: aBackendWindow [
	"Answer a prepared scene, or nothing at all. A raise part-way through initialisation would
	 otherwise strand the Vulkan objects already created on an instance no caller ever
	 receives, so there would be no way left to destroy them. destroy tolerates nil slots, so
	 it is safe on a half-initialised scene."

	| scene |
	scene := self new.
	[ scene initializeCtx: aVkContext backendWindow: aBackendWindow ]
		ifCurtailed: [ scene destroy ].
	^ scene
]

{ #category : 'hooks' }
PVWindowColouredFScene class >> shaders [
	"The shader pair every scene of the letter F is built from."

	^ PVLetterFShaders
]

{ #category : 'geometry' }
PVWindowColouredFScene class >> turnForFrame: anInteger ofCount: aCount [
	"How far round the y axis the F stands on one frame of a run of aCount frames. The first
	 frame shows it square on and the frame after the last would be back there, so the run is
	 one revolution however many frames it is cut into."

	^ Float twoPi * (anInteger - 1) / aCount
]

{ #category : 'running' }
PVWindowColouredFScene class >> turnTheF [
	"Open a window and turn the F in a process of its own until the OS close button is
	 pressed, answering the live scene at once: a reader inspects it while it turns, and the
	 same object shows the released state once the window is closed. The one-click example is
	 PVSceneExamples class >> openTurningColouredF, and it sends this."

	^ self
		  runWindowTitled: self windowTitle
		  extent: self exampleExtent
		  preparing: [ :context :backendWindow |
		  self prepare: context backendWindow: backendWindow ]
]

{ #category : 'presenting' }
PVWindowColouredFScene class >> turnTheFWith: aBlock [
	"Open a window, draw exampleFrameCount frames of one revolution, or fewer if the OS close
	 button is pressed first, evaluate the block with the live scene before anything is
	 released, and answer whatever it answered once the teardown has run. The window, the
	 context and the driver are the superclass's to open and release; the scene is this
	 method's, and its own ensure: releases it first."

	^ self
		  openWindowTitled: self windowTitle
		  extent: self exampleExtent
		  during: [ :context :backendWindow :watcher |
			  | scene |
			  scene := self prepare: context backendWindow: backendWindow.
			  [
			  self
				  renderFramesOf: scene
				  atMost: self exampleFrameCount
				  until: watcher.
			  aBlock value: scene ] ensure: [ scene destroy ] ]
]

{ #category : 'constants' }
PVWindowColouredFScene class >> unownedSlotNames [
	"Slots this scene reads but does not clear when it is destroyed. The letter is geometry and
	 the frame counter a number; neither holds anything the device gave out, and the counter is
	 what a reader asks a destroyed scene how far it turned."

	^ super unownedSlotNames , #( #letterF #framesDrawn )
]

{ #category : 'hooks' }
PVWindowColouredFScene class >> vertexDataSize [
	"The bytes the vertex buffer holds, read from the letter itself."

	^ PVLetterF vertexByteCount
]

{ #category : 'constants' }
PVWindowColouredFScene class >> windowTitle [
	^ 'Turning F'
]

{ #category : 'initialization' }
PVWindowColouredFScene >> buildDepthImageOfExtent: aPoint [
	"The depth attachment the window path draws against, in a format the device accepts as a
	 depth-stencil attachment."

	| image |
	image := VkImage
		         on: ctx device
		         format: ctx physicalDevice depthAttachmentFormat
		         extent: aPoint
		         usage: VkImageUsage depthStencilAttachmentBit.
	image createView.
	^ image
]

{ #category : 'hooks' }
PVWindowColouredFScene >> buildVertexData [
	"The vertex buffer's contents: the solid's faces as four-byte floats."

	^ letterF vertexBytes
]

{ #category : 'accessing' }
PVWindowColouredFScene >> depthImage [
	"The one depth attachment every framebuffer of this scene draws against."

	^ depthImage
]

{ #category : 'releasing' }
PVWindowColouredFScene >> destroyFrameSynchronisation [
	"The fence and the two semaphores of the frame cycle, in reverse creation order. Each slot
	 is nilled so a second destroy is safe, which matters because destroy is reached from
	 ensure: blocks that may already have run."

	inFlightFence ifNotNil: [
		inFlightFence destroy.
		inFlightFence := nil ].
	renderFinished ifNotNil: [
		renderFinished destroy.
		renderFinished := nil ].
	imageAvailable ifNotNil: [
		imageAvailable destroy.
		imageAvailable := nil ]
]

{ #category : 'releasing' }
PVWindowColouredFScene >> destroyPresentation [
	"The presentation objects, in reverse creation order: the frame synchronisation first,
	 then the chain of objects the swapchain stands at the head of."

	self destroyFrameSynchronisation.
	self destroySwapchainChain
]

{ #category : 'releasing' }
PVWindowColouredFScene >> destroySwapchainChain [
	"The framebuffers, the depth image, the swapchain and the surface, in reverse creation
	 order. A framebuffer is destroyed before the image views it references, which is the safe
	 direction."

	framebuffers ifNotNil: [
		framebuffers do: [ :each | each destroy ].
		framebuffers := nil ].
	depthImage ifNotNil: [
		depthImage destroy.
		depthImage := nil ].
	swapchain ifNotNil: [
		swapchain destroy.
		swapchain := nil ].
	surface ifNotNil: [
		surface destroy.
		surface := nil ]
]

{ #category : 'accessing' }
PVWindowColouredFScene >> framesDrawn [
	"How many frames this scene has drawn, which is what decides where the F stands."

	^ framesDrawn
]

{ #category : 'initialization' }
PVWindowColouredFScene >> initializeCtx: aVkContext backendWindow: aBackendWindow [
	"Builds what only a window needs — surface, swapchain, the one depth image every
	 framebuffer shares, framebuffers over the swapchain views, and the frame synchronisation —
	 and leaves the drawing objects to the superclass. One depth image is enough because the
	 frames are drawn one at a time, which the fence enforces."

	| extent |
	ctx := aVkContext.
	letterF := PVLetterF new.
	framesDrawn := 0.
	surface := VkSurface
		           fromWindow: aBackendWindow
		           instance: ctx instance
		           physicalDevice: ctx physicalDevice.
	extent := aBackendWindow vulkanDrawableExtent.
	swapchain := VkSwapchain on: ctx device surface: surface extent: extent.
	depthImage := self buildDepthImageOfExtent: extent.
	self
		initializeCtx: ctx
		renderPass: (VkRenderPass
				 createColorAndDepthPassDevice: ctx device
				 format: swapchain format
				 depthFormat: depthImage format).
	framebuffers := swapchain imageViews collect: [ :view |
		                VkFramebuffer
			                on: ctx device
			                renderPass: renderPass
			                imageViews: {
					                view.
					                depthImage view }
			                extent: extent ].
	imageAvailable := VkSemaphoreWrapper createDevice: ctx device.
	renderFinished := VkSemaphoreWrapper createDevice: ctx device.
	inFlightFence := VkFenceWrapper createSignaledDevice: ctx device
]

{ #category : 'inspector' }
PVWindowColouredFScene >> inspectorTurn: aBuilder [
	"Where in the revolution the scene stands, read through turnReport, so the view cannot
	 drift from the turn renderFrame pushes. It reads slots only: opening it submits nothing
	 and draws no frame."

	<inspectorPresentationOrder: 10 title: 'Turn'>
	^ PVFactRow
		  tableOf: (self turnReport collect: [ :each |
				   PVFactRow name: each key value: each value ])
		  nameColumn: 'Property'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'geometry' }
PVWindowColouredFScene >> matrix [
	"The matrix the next frame pushes: the letter turned as far as this frame stands round the
	 revolution."

	^ PVLetterF matrixForTurn: self turn
]

{ #category : 'rendering' }
PVWindowColouredFScene >> renderFrame [
	"Draw one frame of the revolution and answer the swapchain index it was drawn into, so a
	 caller can see the cycle advance. The fence wait blocks until the previous frame's work is
	 done, which is what Vk noTimeout says, and the frame counter is what turns the F: the
	 matrix is pushed after the pass has begun and before the draw. The pass is closed before
	 the buffer is: left open, the driver skips the store and the move to presentSrcKHR, and the
	 edges of earlier frames stay on screen as vertical stripes."

	| imageIndex extent |
	inFlightFence waitTimeout: Vk noTimeout.
	inFlightFence reset.
	imageIndex := swapchain
		              acquireNextImage: imageAvailable handle
		              fence: ExternalAddress null.
	extent := swapchain extent.
	commandPool reset.
	commandBuffer do: [ :c |
		c
			beginRenderPass: renderPass
			framebuffer: (framebuffers at: imageIndex + 1)
			extent: extent
			clearColor: VkRenderConfig clearColorBlackOpaque
			clearDepth: PVOffscreenTarget farthestDepth.
		c bindGraphicsPipeline: pipeline.
		c setViewport: extent.
		c setScissor: extent.
		c pushConstants: self matrix pushConstantBytes layout: pipeline layout.
		c bindVertexBuffer: vertexBuffer.
		c draw: letterF vertexCount.
		c endRenderPass ].
	framesDrawn := framesDrawn + 1.
	ctx computeQueue
		submitGraphics: commandBuffer
		waitSemaphore: imageAvailable
		signalSemaphore: renderFinished
		fence: inFlightFence.
	swapchain
		present: imageIndex
		queue: ctx computeQueue
		waitSemaphore: renderFinished handle.
	^ imageIndex
]

{ #category : 'accessing' }
PVWindowColouredFScene >> surface [
	^ surface
]

{ #category : 'accessing' }
PVWindowColouredFScene >> swapchain [
	^ swapchain
]

{ #category : 'geometry' }
PVWindowColouredFScene >> turn [
	"How far round the y axis the next frame draws the F. The frames drawn so far decide it,
	 so every exampleFrameCount frames make one revolution, however long the window stays open."

	^ self class
		  turnForFrame: framesDrawn + 1
		  ofCount: self class exampleFrameCount
]

{ #category : 'reporting' }
PVWindowColouredFScene >> turnReport [
	"Name and value pairs for where in the revolution the scene stands: the frames already
	 drawn, the turn the next frame pushes, in degrees, and the frames one revolution takes.
	 Read from the slots and from the same class-side function renderFrame asks, so the report
	 cannot name a turn the next frame would not use."

	^ {
		  ('frames drawn' -> framesDrawn printString).
		  ('turn in degrees' -> (self turn radiansToDegrees roundTo: 0.01) printString).
		  ('frames in a revolution' -> self class exampleFrameCount printString) }
]
