"
Examples of the offscreen graphics path run end to end on this machine: the cleared render target, and the triangle rendered into one.

Each builds a context, renders, reads the pixels back and destroys everything it created before answering, so what it hands back is the result rather than live driver objects. They need a Vulkan driver but no window. The scene classes keep renderTriangle themselves, because doc/glsl-api-tutorial.md shows a user's own scene inheriting it.

The four examples named open... do open a window and drive the GPU: openRenderTriangle and openGlslRenderTriangle, one per scene class, and openWindowSurface and openWindowSwapchain, which hand back one object of the chain the window run built. The two triangle examples, like openTurningColouredF, draw in a process of their own until the OS close button is pressed and answer the live scene at once. openWindowSurface and openWindowSwapchain go through PVHelloTriangleScene class >> renderTriangleWith:, a bounded run that a close only shortens, and answer their object after the teardown, because the Surface tab queries the driver and must not race a process that may release the surface. No example holds a second copy of either lifecycle. Run those four alone, against a committed checkout.
"
Class {
	#name : 'PVSceneExamples',
	#superclass : 'Object',
	#category : 'PharoVulkan-Examples-Graphics',
	#package : 'PharoVulkan-Examples',
	#tag : 'Graphics'
}

{ #category : 'examples' }
PVSceneExamples class >> clearedTargetOnThisMachine [
	"One click: a 32 by 32 target cleared on whatever device this machine offers, with its
	 Vulkan objects released before it is handed back. The readback bytes stay in the instance,
	 so the Pixels tab still shows the colour the GPU wrote."

	<sampleInstance>
	| context queue pool target |
	context := VkContext offscreenGraphicsContext.
	^ [
	  queue := context computeQueue.
	  pool := context device createCommandPool: context computeQueueFamily.
	  [
	  target := PVOffscreenTarget on: context device extent: PVOffscreenTarget exampleExtent.
	  target clearColor: PVOffscreenTarget exampleClearColor.
	  target renderWith: [ :c |  ] on: queue pool: pool.
	  target destroy.
	  target ] ensure: [ pool destroy ] ] ensure: [ context destroy ]
]

{ #category : 'examples' }
PVSceneExamples class >> openGlslRenderTriangle [
	"One click: the same triangle with both shaders compiled from Pharo source by
	 PVKernelCompiler instead of the hand-written SPIR-V, drawn until you close the window.
	 Inherits the lifecycle from PVHelloTriangleScene. It opens a window and drives the GPU,
	 so run it alone."

	<sampleInstance>
	^ PVGlslTriangleScene renderTriangle
]

{ #category : 'examples' }
PVSceneExamples class >> openLetterCircle [
	"One click: five lit letters on a circle in a window, the camera going round them until you
	 close it. The inspector opens on the live scene while it runs and shows the released scene
	 once the window is closed. It opens a window and drives the GPU, so run it alone."

	<sampleInstance>
	^ PVWindowLetterCircleScene showTheCircle
]

{ #category : 'examples' }
PVSceneExamples class >> openRenderTriangle [
	"One click: the hand-written SPIR-V triangle in a window of its own, drawn until you close
	 it; the inspector opens on the live scene. The scene class keeps renderTriangle because
	 doc/glsl-api-tutorial.md shows a user's own scene inheriting it, so this example sends it
	 rather than holding a second copy of the lifecycle. It opens a window and drives the GPU,
	 so run it alone."

	<sampleInstance>
	^ PVHelloTriangleScene renderTriangle
]

{ #category : 'examples' }
PVSceneExamples class >> openSteeredLetterCircle [
	"One click: five lit letters on a circle in a window, seen from where you put the camera. Drag
	 with the left button to go round and up or down, turn the wheel to come nearer. The
	 inspector opens on the live scene while it runs and shows the released scene once the window
	 is closed. It opens a window and drives the GPU, so run it alone."

	<sampleInstance>
	^ PVWindowSteeredLetterCircleScene showTheCircle
]

{ #category : 'examples' }
PVSceneExamples class >> openTurningColouredF [
	"One click: the solid letter F turning in a window of its own until you close it, which is
	 what makes the extruded sides and the depth test visible. The inspector opens on the live
	 scene while it turns and shows the released scene once the window is closed. The scene
	 class keeps turnTheF so a scene of the reader's own inherits it, and this example sends it
	 rather than holding a second copy. It opens a window and drives the GPU, so run it alone."

	<sampleInstance>
	^ PVWindowColouredFScene turnTheF
]

{ #category : 'examples' }
PVSceneExamples class >> openTurningLetterCircle [
	"One click: five lit letters on a circle in a window, each turning on its own spot while the
	 camera goes round them, until you close it. The inspector opens on the live scene while it
	 runs and shows the released scene once the window is closed. It opens a window and drives
	 the GPU, so run it alone."

	<sampleInstance>
	^ PVWindowTurningLetterCircleScene showTheCircle
]

{ #category : 'examples' }
PVSceneExamples class >> openTurningLitF [
	"One click: the letter F turning in a window under one light until you close it. The light
	 stands beside the viewer, to the left, so a face is brightest a little before or after it
	 is seen square on. The inspector opens on the live scene while it turns and shows the
	 released scene once the window is closed. It opens a window and drives the GPU, so run it
	 alone."

	<sampleInstance>
	^ PVWindowLitFScene turnTheLitF
]

{ #category : 'textured F' }
PVSceneExamples class >> openTurningTexturedF [
	"One click: the letter F turning in a window with the checkerboard on every face until you
	 close it. The squares shrink and blur as a face turns edge on, which is the mip chain at
	 work. The inspector opens on the live scene while it turns and shows the released scene
	 once the window is closed. It opens a window and drives the GPU, so run it alone."

	<sampleInstance>
	^ PVWindowTexturedFScene turnTheTexturedF
]

{ #category : 'examples' }
PVSceneExamples class >> openWindowSurface [
	"One click: the presentation surface of a real window, handed back once the window run has
	 released it. destroy nils the handle, so the Surface tab then shows the destroyed state and
	 the format this project renders in and asks the driver nothing — which is the state a reader
	 of this object is in after any window run. The rows that query the driver need a live
	 surface, and PVGraphicsTest reads them inside the run. It opens a window and drives the GPU,
	 so run it alone."

	<sampleInstance>
	^ PVHelloTriangleScene renderTriangleWith: [ :scene | scene surface ]
]

{ #category : 'examples' }
PVSceneExamples class >> openWindowSwapchain [
	"One click: the swapchain of a real window, handed back once the window run has released it.
	 destroy keeps the format, the extent and the image count the driver gave and drops the
	 handle and the image views, so the Swapchain tab shows what this machine presented in and
	 the destroyed state. It opens a window and drives the GPU, so run it alone."

	<sampleInstance>
	^ PVHelloTriangleScene renderTriangleWith: [ :scene | scene swapchain ]
]

{ #category : 'examples' }
PVSceneExamples class >> pixelRuleOfAClearedCorner [
	"One click: one rule of the kind an offscreen scene answers from pixelRules — the corner of
	 the picture must stay cleared. Its view names the point, the sentence and the method the
	 predicate was written in, which for this one is this example. Pure object memory: no
	 device, no render."

	<sampleInstance>
	^ PVPixelRule
		  at: 0 @ 0
		  saying: 'cleared'
		  satisfiedBy: [ :pixel |
			  PVOffscreenTriangleScene isCleared: pixel ]
]

{ #category : 'examples' }
PVSceneExamples class >> renderedColouredFOnThisMachine [
	"One click: the solid letter F, a colour per face, drawn once into an image of its own on
	 whatever device this machine offers, with every Vulkan object released before the scene is
	 handed back. The pixels the GPU wrote stay in the instance, so the Expected versus
	 measured tab works on the result."

	<sampleInstance>
	| context scene |
	context := VkContext offscreenGraphicsContext.
	^ [
	  scene := PVOffscreenColouredFScene
		           on: context
		           extent: PVOffscreenColouredFScene exampleExtent.
	  scene renderOnce.
	  scene destroy.
	  scene ] ensure: [ context destroy ]
]

{ #category : 'examples' }
PVSceneExamples class >> renderedLetterCircleOnThisMachine [
	"One click: five lit letters on a circle, drawn once into an image of its own on whatever
	 device this machine offers, every Vulkan object released before the scene is handed back.
	 The Expected versus measured tab holds the letters to their places, their light and the
	 order in which they hide one another."

	<sampleInstance>
	| context scene |
	context := VkContext offscreenGraphicsContext.
	^ [
	  scene := PVOffscreenLetterCircleScene
		           on: context
		           extent: PVOffscreenLetterCircleScene exampleExtent.
	  scene renderOnce.
	  scene destroy.
	  scene ] ensure: [ context destroy ]
]

{ #category : 'examples' }
PVSceneExamples class >> renderedLitFOnThisMachine [
	"One click: the letter F under one light, drawn once into an image of its own on whatever
	 device this machine offers, every Vulkan object released before the scene is handed back.
	 The Expected versus measured tab holds each face it shows to the brightness its normal
	 predicts: the front nearly full, the side beside it at the ambient floor."

	<sampleInstance>
	| context scene |
	context := VkContext offscreenGraphicsContext.
	^ [
	  scene := PVOffscreenLitFScene on: context extent: PVOffscreenLitFScene exampleExtent.
	  scene renderOnce.
	  scene destroy.
	  scene ] ensure: [ context destroy ]
]

{ #category : 'textured F' }
PVSceneExamples class >> renderedSteepTexturedFOnThisMachine [
	"One click: the textured letter F turned nearly edge on, so the front of its column shows
	 the mean of the checkerboard where the GPU built the chain."

	<sampleInstance>
	| context scene |
	context := VkContext offscreenGraphicsContext.
	^ [
	  scene := PVOffscreenSteepTexturedFScene
		           on: context
		           extent: PVOffscreenSteepTexturedFScene exampleExtent.
	  scene renderOnce.
	  scene destroy.
	  scene ] ensure: [ context destroy ]
]

{ #category : 'textured F' }
PVSceneExamples class >> renderedTexturedFOnThisMachine [
	"One click: the letter F with the checkerboard on every face, drawn once at 512 pixels
	 square on whatever device this machine offers, every Vulkan object released before the
	 scene is handed back. The Expected versus measured tab holds the pixels to the squares the
	 geometry predicts."

	<sampleInstance>
	| context scene |
	context := VkContext offscreenGraphicsContext.
	^ [
	  scene := PVOffscreenTexturedFScene
		           on: context
		           extent: PVOffscreenTexturedFScene exampleExtent.
	  scene renderOnce.
	  scene destroy.
	  scene ] ensure: [ context destroy ]
]

{ #category : 'examples' }
PVSceneExamples class >> renderedTriangleOnThisMachine [
	"One click: the hello triangle drawn once on whatever device this machine offers, with
	 every Vulkan object released before the scene is handed back. The pixels the GPU wrote
	 stay in the instance, so the Expected versus measured tab works on the result."

	<sampleInstance>
	| context scene |
	context := VkContext offscreenGraphicsContext.
	^ [
	  scene := PVOffscreenTriangleScene on: context extent: PVOffscreenTriangleScene exampleExtent.
	  scene renderOnce.
	  scene destroy.
	  scene ] ensure: [ context destroy ]
]
