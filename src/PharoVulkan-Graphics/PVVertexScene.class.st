"
The device plumbing every scene of this project draws a vertex buffer through, and nothing of what it draws or where it is presented. A scene owns a context, a render pass, a command pool and its one buffer, two shader modules, a graphics pipeline and a vertex buffer; initializeCtx:renderPass: builds all of them in that order, destroy gives them back in the reverse one, and lifecycleReport says which are live, which the inspector view shows.
What is drawn is a PVDrawing of the class the class side drawingClass names, made on first use by drawing. The class side shaders and vertexDataSize are the drawing's, and the hooks buildVertexShader, buildFragmentShader and buildVertexData answer the drawing's bytes, which a scene with a module built some other way overrides. Where the picture ends up is a subclass's: PVWindowScene presents to a window, PVOffscreenScene renders into an image. The caller builds the render pass, because a window needs the swapchain's format and an offscreen target needs the copy-out layout.
"
Class {
	#name : 'PVVertexScene',
	#superclass : 'Object',
	#instVars : [
		'ctx',
		'renderPass',
		'commandPool',
		'commandBuffer',
		'vertexShaderModule',
		'fragmentShaderModule',
		'pipeline',
		'vertexBuffer',
		'drawing',
		'descriptors'
	],
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Scenes'
}

{ #category : 'constants' }
PVVertexScene class >> bytesPerFloat [
	"The width of one float of the vertex data, as the pipeline's vertex input declares it.
	 Kept on the scene because the examples and the tests read the layout through a scene."

	^ VkGraphicsPipeline bytesPerFloat
]

{ #category : 'constants' }
PVVertexScene class >> clearedChannelCeiling [
	"A cleared pixel of a black clear colour reads exactly zero on this driver. The ceiling
	 leaves room for a clear colour that rounds up by a unit, without letting a pixel that
	 carries any visible colour pass as cleared."

	^ 8
]

{ #category : 'hooks' }
PVVertexScene class >> drawingClass [
	"The class of what this scene draws. The scene presents it; the drawing answers its shaders,
	 its vertex bytes, its vertex count and what it pushes."

	^ self subclassResponsibility
]

{ #category : 'constants' }
PVVertexScene class >> exampleExtent [
	"The extent each concrete scene's example renders at. A window scene wants a size a person
	 can see; an offscreen scene wants one a test can read every pixel of, so there is no
	 sensible value here."

	^ self subclassResponsibility
]

{ #category : 'constants' }
PVVertexScene class >> fullChannel [
	"What an 8-bit unsigned normalised channel reads at 1.0."

	^ 255
]

{ #category : 'testing' }
PVVertexScene class >> isCleared: aPixel [
	"True when the pixel carries no colour, so nothing was drawn over the clear."

	^ (aPixel first: 3) allSatisfy: [ :channel |
		  channel <= self clearedChannelCeiling ]
]

{ #category : 'testing' }
PVVertexScene class >> isOpaque: aPixel [
	^ (aPixel at: 4) = self opaqueAlpha
]

{ #category : 'constants' }
PVVertexScene class >> liveLabel [
	^ 'live'
]

{ #category : 'hooks' }
PVVertexScene class >> newWatcher [
	"The handler the window of a run delivers its events to. A scene the mouse steers answers one
	 that hears the mouse as well."

	^ PVWindowCloseWatcher new
]

{ #category : 'constants' }
PVVertexScene class >> opaqueAlpha [
	^ self fullChannel
]

{ #category : 'window' }
PVVertexScene class >> openWindowTitled: aString extent: aPoint during: aBlock [
	"Install the Vulkan driver, open a window of that title and extent, build a graphics
	 context for the extensions this window needs, and evaluate the block with the context,
	 the backend window and the watcher the window delivers its events to. Answer whatever the
	 block answered, once the teardown has run. The watcher is what lets a frame loop stop on
	 the OS close button: it records the request instead of destroying the window under the
	 surface. Every acquired resource is released by its own ensure: in reverse order of
	 creation: context, then window, then the driver, after whatever the block itself
	 released. A raise or a user interrupt inside the block must not leave a live VkInstance,
	 an SDL window still registered with the driver, or the driver itself swapped out — with
	 the validation layers off, that state resurfaces as a segfault on the next run."

	| attributes |
	attributes := PVWindowAttributes newVulkan.
	attributes
		title: aString;
		extent: aPoint;
		windowCentered: true.
	^ PVVulkanDriver installDuring: [
		  | watcher window |
		  watcher := self newWatcher.
		  window := OSWindow
			            createWithAttributes: attributes
			            eventHandler: watcher.
		  [
		  | backendWindow context |
		  backendWindow := window backendWindow.
		  context := VkContext graphicsContextForExtensions:
			             backendWindow requiredInstanceExtensions.
		  [ aBlock value: context value: backendWindow value: watcher ]
			  ensure: [ context destroy ] ] ensure: [ window destroy ] ]
]

{ #category : 'constants' }
PVVertexScene class >> releasedLabel [
	^ 'released'
]

{ #category : 'window' }
PVVertexScene class >> renderFramesOf: aScene atMost: aCount until: aWatcher [
	"The close request is read before each frame rather than after, so a close that arrived
	 while the previous frame was in flight ends the run without drawing another one."

	1 to: aCount do: [ :frame |
		aWatcher isCloseRequested ifTrue: [ ^ aScene ].
		aScene renderFrame ].
	^ aScene
]

{ #category : 'window' }
PVVertexScene class >> renderFramesOf: aScene until: aWatcher [
	"No bound: the OS close button is the only stop, read before each frame for the same
	 reason as in renderFramesOf:atMost:until:."

	[ aWatcher isCloseRequested ] whileFalse: [ aScene renderFrame ].
	^ aScene
]

{ #category : 'window' }
PVVertexScene class >> runWindowTitled: aString extent: aPoint preparing: aBlock [
	"Open a window in a process of its own, build the scene aBlock answers from the context,
	 the backend window and the watcher, and draw it until the OS close button is pressed; the same process
	 then releases scene, context, window and driver. Answer the live scene as soon as it is
	 built, so the caller gets it back while it turns. The semaphore is signalled again if the
	 run fails before the scene exists, so the caller is never left waiting on a process that
	 stopped in a debugger; it then answers nil."

	| ready scene |
	scene := nil.
	ready := Semaphore new.
	[
	[
	self openWindowTitled: aString extent: aPoint during: [ :context :backendWindow :watcher |
		scene := aBlock value: context value: backendWindow value: watcher.
		ready signal.
		[ self renderFramesOf: scene until: watcher ] ensure: [ scene destroy ] ] ]
		on: Error
		do: [ :error |
			ready signal.
			error pass ] ]
		forkAt: self windowRunPriority
		named: aString.
	ready wait.
	^ scene
]

{ #category : 'hooks' }
PVVertexScene class >> shaders [
	"The shader pair the pipeline reads its vertex layout and its pushed byte count from: the
	 drawing's."

	^ self drawingClass shaders
]

{ #category : 'constants' }
PVVertexScene class >> unownedSlotNames [
	"Slots the scene reads but does not destroy. The context outlives the scene: the caller
	 that created it destroys it, and destroy only waits on its queue. The drawing is geometry
	 and holds nothing the device gave out."

	^ #( #ctx #drawing )
]

{ #category : 'hooks' }
PVVertexScene class >> vertexDataSize [
	^ self drawingClass vertexDataSize
]

{ #category : 'window' }
PVVertexScene class >> windowRunPriority [
	"Below the user interface, so the image stays usable while a window turns, and below the
	 SDL2 event loop, so the close button is heard between frames."

	^ Processor userBackgroundPriority
]

{ #category : 'hooks' }
PVVertexScene >> buildFragmentShader [
	"The fragment module's SPIR-V bytes: the drawing's. A scene whose module is built some
	 other way overrides this."

	^ self drawing fragmentShaderBytes
]

{ #category : 'hooks' }
PVVertexScene >> buildVertexData [
	"The bytes the vertex buffer is filled with: the drawing's."

	^ self drawing vertexBytes
]

{ #category : 'hooks' }
PVVertexScene >> buildVertexShader [
	"The vertex module's SPIR-V bytes: the drawing's. A scene whose module is built some
	 other way overrides this."

	^ self drawing vertexShaderBytes
]

{ #category : 'accessing' }
PVVertexScene >> commandPool [ ^ commandPool
]

{ #category : 'releasing' }
PVVertexScene >> destroy [
	"Release every owned object in reverse creation order, nilling each slot so the method is
	 safe to run twice: it is reached from ensure: blocks that may already have run once on the
	 same scene. The context is not owned here, only waited on. A subclass releases whatever it
	 owns in front of these through destroyPresentation."

	self waitForIdleGpu.
	self destroyPresentation.
	vertexBuffer ifNotNil: [
		vertexBuffer destroy.
		vertexBuffer := nil ].
	pipeline ifNotNil: [
		pipeline destroy.
		pipeline := nil ].
	descriptors ifNotNil: [
		descriptors destroy.
		descriptors := nil ].
	fragmentShaderModule ifNotNil: [
		fragmentShaderModule destroy.
		fragmentShaderModule := nil ].
	vertexShaderModule ifNotNil: [
		vertexShaderModule destroy.
		vertexShaderModule := nil ].
	commandBuffer := nil.
	"The pool frees its buffers, so there is nothing to destroy for the command buffer, but the
	 slot has to be cleared with the pool or the scene keeps a handle to freed memory and
	 lifecycleReport reports it live."
	commandPool ifNotNil: [
		commandPool destroy.
		commandPool := nil ].
	renderPass ifNotNil: [
		renderPass destroy.
		renderPass := nil ]
]

{ #category : 'releasing' }
PVVertexScene >> destroyPresentation [
	"Hook for whatever a subclass owns in front of the drawing objects. A scene that renders
	 offscreen presents nothing, so the default releases nothing."

	^ self
]

{ #category : 'accessing' }
PVVertexScene >> drawing [
	"Made on first use rather than at instance creation, so a scene nobody has prepared still
	 holds nothing at all and its lifecycle report says so."

	^ drawing ifNil: [ drawing := self class drawingClass new ]
]

{ #category : 'testing' }
PVVertexScene >> hasMipChain [
	"Whether the drawing samples every level its texture has; true for one that samples none."

	^ descriptors hasMipChain
]

{ #category : 'initialization' }
PVVertexScene >> initializeCtx: aVkContext renderPass: aRenderPass [
	"The half of initialisation that does not care where the picture ends up: the command pool
	 and buffer, the two shader modules, the descriptor sets the drawing reads, the pipeline
	 and the vertex buffer. The sets come before the pipeline, whose layout names theirs. The
	 caller has already built the render pass, because a window needs the swapchain's format and an
	 offscreen target needs the copy-out layout. No extent is needed: the viewport and the
	 scissor are dynamic, so they are set while recording."

	ctx := aVkContext.
	renderPass := aRenderPass.
	commandPool := VkCommandPool
		               on: ctx device
		               queueFamilyIndex: ctx computeQueueFamily.
	commandBuffer := commandPool allocateBuffer.
	vertexShaderModule := VkShaderModule
		                      fromBytes: self buildVertexShader
		                      device: ctx device.
	fragmentShaderModule := VkShaderModule
		                        fromBytes: self buildFragmentShader
		                        device: ctx device.
	descriptors := self drawing descriptorsOn: ctx.
	pipeline := VkGraphicsPipeline
		            createDevice: ctx device
		            renderPass: renderPass
		            modules: {
				            vertexShaderModule.
				            fragmentShaderModule }
		            shaders: self class shaders
		            setLayouts: descriptors setLayouts.
	vertexBuffer := VkBuffer
		                on: ctx device
		                size: self class vertexDataSize
		                usage: VkBufferUsage vertexBufferBit.
	vertexBuffer copyFromByteArray: self buildVertexData
]

{ #category : 'inspecting' }
PVVertexScene >> inspectorLifecycle: aBuilder [
	"Show which owned objects the scene is still holding. Reads the live slots through
	 lifecycleReport, so it cannot drift from what destroy actually releases: after a
	 complete teardown every row reads released except the slots the scene never owned."

	<inspectorPresentationOrder: 30 title: 'Lifecycle'>
	^ aBuilder newTable
		  addColumn: (SpStringTableColumn
				   title: 'Slot'
				   evaluated: [ :each | each key asString ]);
		  addColumn: (SpStringTableColumn
				   title: 'State'
				   evaluated: [ :each | each value ]);
		  addColumn: (SpStringTableColumn
				   title: 'Owned'
				   evaluated: [ :each |
					   (self class unownedSlotNames includes: each key)
						   ifTrue: [ 'no' ]
						   ifFalse: [ 'yes' ] ]);
		  items: self lifecycleReport;
		  yourself
]

{ #category : 'inspecting' }
PVVertexScene >> inspectorTexture: aBuilder [
	"What the drawing samples through its descriptor set, read from the live descriptors."

	<inspectorPresentationOrder: 35 title: 'Texture'>
	^ PVFactRow
		  tableOf: self textureRows
		  nameColumn: 'Fact'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'inspecting' }
PVVertexScene >> lifecycleReport [
	"Each slot paired with whether the scene is still holding something in it.
	 Reflects over the class own slots instead of naming them, so an owned object
	 added later cannot be left out of the report."

	^ self class allInstVarNames collect: [ :each |
		  each -> ((self instVarNamed: each)
			   ifNil: [ self class releasedLabel ]
			   ifNotNil: [ self class liveLabel ]) ]
]

{ #category : 'accessing' }
PVVertexScene >> pipeline [
	^ pipeline
]

{ #category : 'accessing' }
PVVertexScene >> renderPass [ ^ renderPass
]

{ #category : 'inspecting' }
PVVertexScene >> textureRows [
	"What the drawing samples: how many set layouts the pipeline was given, whether every level
	 of the texture is sampled, and what the descriptors still hold. A scene not yet built or
	 already released holds no descriptors at all."

	descriptors ifNil: [
		^ { (PVFactRow name: 'Descriptors' value: self class releasedLabel) } ].
	^ {
		  (PVFactRow
			   name: 'Set layouts'
			   value: descriptors setLayouts size printString).
		  (PVFactRow name: 'Mip chain' value: self hasMipChain printString) }
	  , (descriptors lifecycleReport collect: [ :each |
			   PVFactRow name: each key value: each value ])
]

{ #category : 'initialization' }
PVVertexScene >> waitForIdleGpu [
	"Block until the device has finished every submitted command. destroy is reached
	 from an ensure: block, so the render loop may have been aborted with work still in
	 flight; destroying a resource the GPU is still reading is undefined behaviour and
	 shows up as a segfault once the validation layers are off. The context is not owned
	 here, so a context already destroyed or never prepared is simply skipped."

	ctx ifNil: [ ^ self ].
	(ctx device notNil and: [ ctx computeQueue notNil ]) ifFalse: [ ^ self ].
	ctx computeQueue waitIdle
]

{ #category : 'rendering' }
PVVertexScene >> writeFrameData [
	"Hook for a scene whose shaders read buffers the host rewrites each frame. It runs before the
	 frame is recorded and once the frame before is done, so the device never reads a buffer half
	 written. Most scenes push what moves, and write nothing."
]
