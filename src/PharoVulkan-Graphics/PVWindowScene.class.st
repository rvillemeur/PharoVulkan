"
The plumbing every scene presenting to a window shares: the surface, the swapchain, a framebuffer over each swapchain view, the semaphores and fence of the frame cycle, and the count of frames drawn. initializeCtx:backendWindow: builds them, renderFrame draws one frame of the drawing and presents it, destroyPresentation releases them in reverse order, and swapchainReport, shown by the Swapchain inspector tab, says what the driver gave.
A scene whose drawing needs depth overrides buildDepthImageOfExtent:, depthImage and destroyDepthImage and holds the image in a slot of its own; the defaults build none, so a flat scene carries no slot it would never fill. turn answers how far round the drawing stands on the next frame, square on by default.
On the class side, run opens a window and draws until the OS close button is pressed, answering the live scene at once. The bounded runs stay on the concrete scenes, each handing its own loop to renderFramesOf:atMost:until:. A subclass answers its drawingClass and its windowTitle.
"
Class {
	#name : 'PVWindowScene',
	#superclass : 'PVVertexScene',
	#instVars : [
		'surface',
		'swapchain',
		'framebuffers',
		'imageAvailable',
		'renderFinished',
		'inFlightFence',
		'framesDrawn'
	],
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Scenes'
}

{ #category : 'reporting' }
PVWindowScene class >> attachmentSeparator [

	^ ', '
]

{ #category : 'testing' }
PVWindowScene class >> displayAvailable [

	^ self displayAvailableIn: OSPlatform current environment
]

{ #category : 'testing' }
PVWindowScene class >> displayAvailableIn: anEnvironment [
	"A variable that is present but empty is what a stripped environment leaves behind, and
	 SDL2 cannot connect to it, so emptiness counts as absence."

	^ self displayEnvironmentVariableNames anySatisfy: [ :variableName |
		  (anEnvironment at: variableName ifAbsent: [ '' ]) isEmptyOrNil not ]
]

{ #category : 'testing' }
PVWindowScene class >> displayEnvironmentVariableNames [
	"The variables a display server sets. SDL2 needs one of them to open a window at all, so
	 they decide whether the window path can be exercised here."

	^ #( 'WAYLAND_DISPLAY' 'DISPLAY' )
]

{ #category : 'testing' }
PVWindowScene class >> displayUnavailableReason [

	^ self displayUnavailableReasonIn: OSPlatform current environment
]

{ #category : 'testing' }
PVWindowScene class >> displayUnavailableReasonIn: anEnvironment [
	"Answer nil when a window can be opened, and otherwise a sentence naming the variables
	 that were looked at, so a skipped test reports what the skip cost instead of staying
	 silent."

	(self displayAvailableIn: anEnvironment) ifTrue: [ ^ nil ].
	^ 'no display server: none of '
	  ,
	  (', ' join: self displayEnvironmentVariableNames)
	  , ' is set, so the window path cannot be exercised here'
]

{ #category : 'constants' }
PVWindowScene class >> exampleExtent [
	"The size of the window the example opens. The same as the triangle's, so the two examples
	 put a window of one size on the screen."

	^ 800 @ 600
]

{ #category : 'constants' }
PVWindowScene class >> exampleFrameCount [
	"How many frames the example draws. The turn is spread over all of them, so this is also
	 how finely the revolution is cut."

	^ 300
]

{ #category : 'reporting' }
PVWindowScene class >> framebufferLabel [

	^ 'framebuffer'
]

{ #category : 'reporting' }
PVWindowScene class >> imageRowPrefix [
	"Prefix of the per image rows of swapchainReport, so a reader of the report can pick the
	 image rows out of the swapchain's own rows without matching a bare string."

	^ 'image '
]

{ #category : 'reporting' }
PVWindowScene class >> missingLabelFor: aLabel [
	"How swapchainReport says that one of the per image objects was never built. A view and a
	 framebuffer are built in separate steps, so the report has to be able to deny either one."

	^ 'no ' , aLabel
]

{ #category : 'instance creation' }
PVWindowScene class >> prepare: aVkContext backendWindow: aBackendWindow [
	"Answer a prepared scene, or nothing at all. A raise part-way through
	 initialisation would otherwise strand the Vulkan objects already created on an
	 instance no caller ever receives, so there would be no way left to destroy them.
	 destroy tolerates nil slots, so it is safe on a half-initialised scene."

	| scene |
	scene := self new.
	[ scene initializeCtx: aVkContext backendWindow: aBackendWindow ]
		ifCurtailed: [ scene destroy ].
	^ scene
]

{ #category : 'instance creation' }
PVWindowScene class >> prepare: aVkContext backendWindow: aBackendWindow watcher: aWatcher [
	"The scene of a run, which also learns who hears the events of its window."

	^ (self prepare: aVkContext backendWindow: aBackendWindow)
		  followWatcher: aWatcher;
		  yourself
]

{ #category : 'running' }
PVWindowScene class >> run [
	"Open a window and draw in a process of its own until the OS close button is pressed,
	 answering the live scene at once: a reader inspects it while it is on screen, and the same
	 object shows the released state once the window is closed."

	^ self
		  runWindowTitled: self windowTitle
		  extent: self exampleExtent
		  preparing: [ :context :backendWindow :watcher |
		  self prepare: context backendWindow: backendWindow watcher: watcher ]
]

{ #category : 'running' }
PVWindowScene class >> runBoundedWith: aBlock [
	"The bounded run every window scene shares: at most exampleFrameCount frames, fewer if the
	 OS close button is pressed first, the block evaluated on the live scene before the
	 teardown. Written once, so every bounded run reads the watcher before each frame."

	^ self
		  openWindowTitled: self windowTitle
		  extent: self exampleExtent
		  during: [ :context :backendWindow :watcher |
			  | scene |
			  scene := self prepare: context backendWindow: backendWindow watcher: watcher.
			  [
			  self
				  renderFramesOf: scene
				  atMost: self exampleFrameCount
				  until: watcher.
			  aBlock value: scene ] ensure: [ scene destroy ] ]
]

{ #category : 'constants' }
PVWindowScene class >> unownedSlotNames [
	"Slots this scene reads but does not clear when it is destroyed. The letter is geometry and
	 the frame counter a number; neither holds anything the device gave out, and the counter is
	 what a reader asks a destroyed scene how far it turned."

	^ super unownedSlotNames , #( #framesDrawn )
]

{ #category : 'reporting' }
PVWindowScene class >> viewLabel [

	^ 'view'
]

{ #category : 'constants' }
PVWindowScene class >> windowTitle [
	^ self subclassResponsibility
]

{ #category : 'rendering' }
PVWindowScene >> beginPassInto: aCommandBuffer framebuffer: aFramebuffer extent: aPoint [
	"Begin the pass, clearing the depth attachment as well when the scene has one."

	self depthImage ifNil: [
		^ aCommandBuffer
			  beginRenderPass: renderPass
			  framebuffer: aFramebuffer
			  extent: aPoint ].
	aCommandBuffer
		beginRenderPass: renderPass
		framebuffer: aFramebuffer
		extent: aPoint
		clearColor: VkRenderConfig clearColorBlackOpaque
		clearDepth: PVOffscreenTarget farthestDepth
]

{ #category : 'depth' }
PVWindowScene >> buildDepthImageOfExtent: aPoint [
	"The depth attachment every framebuffer of this scene draws against, or nil for a scene
	 whose drawing is flat. A scene with depth holds the image in a slot of its own, so a flat
	 scene carries no slot it would never fill."

	^ nil
]

{ #category : 'depth' }
PVWindowScene >> depthImage [
	^ nil
]

{ #category : 'depth' }
PVWindowScene >> destroyDepthImage [
	"Nothing to release: a flat scene has no depth image."
]

{ #category : 'releasing' }
PVWindowScene >> destroyFrameSynchronisation [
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
PVWindowScene >> destroyPresentation [
	"The presentation objects, in reverse creation order: the frame synchronisation first,
	 then the chain of objects the swapchain stands at the head of."

	self destroyFrameSynchronisation.
	self destroySwapchainChain
]

{ #category : 'releasing' }
PVWindowScene >> destroySwapchainChain [
	"The framebuffers, the depth image if there is one, the swapchain and the surface, in
	 reverse creation order. A framebuffer is destroyed before the image views it references,
	 which is the safe direction."

	framebuffers ifNotNil: [
		framebuffers do: [ :each | each destroy ].
		framebuffers := nil ].
	self destroyDepthImage.
	swapchain ifNotNil: [
		swapchain destroy.
		swapchain := nil ].
	surface ifNotNil: [
		surface destroy.
		surface := nil ]
]

{ #category : 'initialization' }
PVWindowScene >> followWatcher: aWatcher [
	"Hook for a scene the events of its window steer. Most scenes hear only the close button,
	 which the frame loop reads for them."
]

{ #category : 'accessing' }
PVWindowScene >> framesDrawn [
	"How many frames this scene has drawn, which is what decides where a turning drawing stands."

	^ framesDrawn
]

{ #category : 'reporting' }
PVWindowScene >> imageAttachmentDescriptionAt: anIndex [
	"Whether the one-based swapchain image at anIndex has a view and a framebuffer. The two are
	 built in separate steps, so an image can have the first and not the second, and the report
	 has to be able to say so."

	| parts |
	parts := { 
		          (swapchain imageViews at: anIndex ifAbsent: [ nil ]) -> self class viewLabel.
		          ((framebuffers ifNil: [ #(  ) ]) at: anIndex ifAbsent: [ nil ])
		          -> self class framebufferLabel }.
	^ self class attachmentSeparator
		  join: (parts collect: [ :each |
				   each key
					   ifNil: [ self class missingLabelFor: each value ]
					   ifNotNil: [ each value ] ])
]

{ #category : 'initialization' }
PVWindowScene >> initializeCtx: aVkContext backendWindow: aBackendWindow [
	"Builds what only a window needs — surface, swapchain, the depth image if the scene has one,
	 framebuffers over the swapchain views, and the frame synchronisation — and leaves the
	 drawing objects to the superclass. One depth image is enough because the frames are drawn
	 one at a time, which the fence enforces."

	| extent depth |
	ctx := aVkContext.
	framesDrawn := 0.
	surface := VkSurface
		           fromWindow: aBackendWindow
		           instance: ctx instance
		           physicalDevice: ctx physicalDevice.
	extent := aBackendWindow vulkanDrawableExtent.
	swapchain := VkSwapchain on: ctx device surface: surface extent: extent.
	depth := self buildDepthImageOfExtent: extent.
	self
		initializeCtx: ctx
		renderPass: (self renderPassOver: swapchain depth: depth).
	framebuffers := swapchain imageViews collect: [ :view |
		                VkFramebuffer
			                on: ctx device
			                renderPass: renderPass
			                imageViews: { view } , (depth
					                 ifNil: [ #(  ) ]
					                 ifNotNil: [ { depth view } ])
			                extent: extent ].
	imageAvailable := VkSemaphoreWrapper createDevice: ctx device.
	renderFinished := VkSemaphoreWrapper createDevice: ctx device.
	inFlightFence := VkFenceWrapper createSignaledDevice: ctx device
]

{ #category : 'inspector' }
PVWindowScene >> inspectorSwapchain: aBuilder [
	"What the window path actually got from the driver: image count, extent, surface format by
	 name, present mode by name, then one row per swapchain image with its view and framebuffer.
	 Reads swapchainReport, so the view cannot drift from the slots the scene holds, and it
	 mutates nothing it shows."

	<inspectorPresentationOrder: 20 title: 'Swapchain'>
	^ PVFactRow
		  tableOf: (self swapchainReport collect: [ :each |
				   PVFactRow name: each key value: each value ])
		  nameColumn: 'Property'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'rendering' }
PVWindowScene >> renderFrame [
	"Draw one frame and answer the swapchain index it was drawn into, so a caller can see the
	 cycle advance. The fence wait blocks until the previous frame's work is done, which is what
	 Vk noTimeout says, and the frame counter is what turns a turning drawing. The pass is closed
	 before the buffer is: left open, the driver skips the store and the move to
	 presentSrcKHR, and the edges of earlier frames stay on screen as vertical stripes."

	| imageIndex extent |
	inFlightFence waitTimeout: Vk noTimeout.
	inFlightFence reset.
	self writeFrameData.
	imageIndex := swapchain
		              acquireNextImage: imageAvailable handle
		              fence: ExternalAddress null.
	extent := swapchain extent.
	commandPool reset.
	commandBuffer do: [ :c |
		self
			beginPassInto: c
			framebuffer: (framebuffers at: imageIndex + 1)
			extent: extent.
		c bindGraphicsPipeline: pipeline.
		c setViewport: extent.
		c setScissor: extent.
		c bindVertexBuffer: vertexBuffer.
		descriptors recordBindInto: c layout: pipeline layout.
		self drawing recordDrawInto: c layout: pipeline layout turn: self turn.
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

{ #category : 'initialization' }
PVWindowScene >> renderPassOver: aSwapchain depth: aDepthImageOrNil [
	"The pass every frame of this window is drawn in. A flat scene has no depth image, and a nil
	 depth format asks VkRenderPass for the colour attachment alone, so one constructor serves
	 both kinds of scene."

	^ VkRenderPass
		  createColorAndDepthPassDevice: ctx device
		  format: aSwapchain format
		  depthFormat: (aDepthImageOrNil ifNotNil: [ :depth | depth format ])
]

{ #category : 'accessing' }
PVWindowScene >> surface [
	^ surface
]

{ #category : 'accessing' }
PVWindowScene >> swapchain [
	^ swapchain
]

{ #category : 'reporting' }
PVWindowScene >> swapchainFormatName [
	"The surface format by name, asked of the swapchain, which is the object that holds the
	 format and the fallback to the number for a format this binding's enumeration does not
	 cover. Kept here because swapchainReport names this row, and delegating means the scene's
	 report and the swapchain's own tab cannot name one format two ways."

	^ swapchain formatName
]

{ #category : 'reporting' }
PVWindowScene >> swapchainReport [
	"Name and value pairs for what the driver gave us for this window: the swapchain's own
	 numbers first, then one row per swapchain image saying whether a view and a framebuffer
	 exist for it. Everything is read out of the live slots and out of the swapchain itself, so
	 a torn-down scene reports released rather than claiming a swapchain it no longer holds."

	| rows |
	swapchain ifNil: [ ^ { 'swapchain' -> self class releasedLabel } ].
	rows := OrderedCollection new
		        add: 'images' -> swapchain imageCount printString;
		        add: 'extent' -> swapchain extent printString;
		        add: 'format' -> self swapchainFormatName;
		        add: 'present mode' -> swapchain presentModeName;
		        yourself.
	1 to: swapchain imageCount do: [ :index |
		rows add: self class imageRowPrefix , (index - 1) printString
				-> (self imageAttachmentDescriptionAt: index) ].
	^ rows asArray
]

{ #category : 'geometry' }
PVWindowScene >> turn [
	"How far round the y axis the next frame draws. A still drawing stands square on."

	^ 0
]
