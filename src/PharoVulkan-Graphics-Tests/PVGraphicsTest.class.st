"
SUnit test suite for the graphics path. Verifies shader SPIR-V construction (buildVertexShader, buildFragmentShader) and vertex data layout. Integration rendering is exercised via PVHelloTriangleScene.
"
Class {
	#name : 'PVGraphicsTest',
	#superclass : 'TestCase',
	#category : 'PharoVulkan-Graphics-Tests-Tests',
	#package : 'PharoVulkan-Graphics-Tests',
	#tag : 'Tests'
}

{ #category : 'coverage' }
PVGraphicsTest class >> addNew: someClasses to: aSet frontier: aQueue [
	"Add each class the set does not hold yet, and queue only those, so the walk visits every
	 class once however many methods name it."

	someClasses do: [ :each |
		(aSet includes: each) ifFalse: [
			aSet add: each.
			aQueue add: each ] ]
]

{ #category : 'coverage' }
PVGraphicsTest class >> deviceGatewaySelectors [
	"Every test that touches a real device gets there by building a VkContext, and these are the
	 four factories that build one. A test that sends none of them cannot have reached the
	 hardware, so this is the honest definition of a device-touching test method."

	^ #( #offscreenGraphicsContext #graphicsContextForExtensions:
	     #computeContextRequiring: #cooperativeMatrixContext )
]

{ #category : 'coverage' }
PVGraphicsTest class >> deviceReachableClasses [
	"The project classes a device test can reach: start at the classes the device test methods
	 name, then follow the classes those name, until nothing new arrives. The walk never leaves
	 the project package, so the answer stays a statement about this code rather than about the
	 image."

	| reached frontier |
	reached := Set new.
	frontier := OrderedCollection new.
	self deviceTestMethods do: [ :method |
		self
			addNew: (self projectClassesReferencedBy: method)
			to: reached
			frontier: frontier ].
	[ frontier isEmpty ] whileFalse: [
		self
			addNew: (self projectClassesNamedBy: frontier removeFirst)
			to: reached
			frontier: frontier ].
	^ reached
]

{ #category : 'coverage' }
PVGraphicsTest class >> deviceTestMethods [
	"Every method of the test packages that builds a device context, test and helper alike. The
	 helpers count: a test reaches the device through windowSceneDo: and its siblings."

	^ ((self testPackageNames gather: [ :each |
		    (PackageOrganizer default packageNamed: each) definedClasses ])
		   gather: [ :each | each methods , each class methods ])
		  select: [ :method |
			  self deviceGatewaySelectors anySatisfy: [ :selector |
				  method messages includes: selector ] ]
]

{ #category : 'constants' }
PVGraphicsTest class >> fenceWaitNanoseconds [
	"Two seconds, long enough for any batch this suite submits and short enough that a batch
	 the driver never runs fails the test instead of hanging the image."

	^ 2000000000
]

{ #category : 'coverage' }
PVGraphicsTest class >> graphicsClassNamesWithoutDeviceCoverage [
	"Graphics classes that no device test can reach, each paired with the reason. The list is
	 empty today, and an entry is a decision a reader can argue with rather than an omission
	 nobody notices. A name here that a device test does reach is a stale exemption, which the
	 coverage test also refuses."

	^ {  }
]

{ #category : 'coverage' }
PVGraphicsTest class >> graphicsClasses [
	"The classes of the graphics package. Before the split these were a tag inside one package;
	 they are a package of their own now, so the question is asked of the package. Asking the
	 package is also what keeps this honest: a graphics class added to that package is covered by
	 this test the moment it exists. The package manifest is left out: it carries the package
	 comment and the critic settings, so no test can put it on a device and none should."

	^ ((PackageOrganizer default packageNamed: self graphicsPackageName)
		   definedClasses reject: [ :each | each inheritsFrom: PackageManifest ]) asSet
]

{ #category : 'coverage' }
PVGraphicsTest class >> graphicsPackageName [

	^ #'PharoVulkan-Graphics'
]

{ #category : 'coverage' }
PVGraphicsTest class >> projectClasses [

	^ (self projectPackageNames gather: [ :each |
		   (PackageOrganizer default packageNamed: each) definedClasses ]) asSet
]

{ #category : 'coverage' }
PVGraphicsTest class >> projectClassesNamedBy: aClass [
	"The project classes aClass leads to: the ones its methods name, plus its superclass, which
	 nothing has to name for the subclass to depend on it."

	| named |
	named := OrderedCollection new.
	(self projectClasses includes: aClass superclass) ifTrue: [
		named add: aClass superclass ].
	(aClass methods , aClass class methods) do: [ :method |
		named addAll: (self projectClassesReferencedBy: method) ].
	^ named
]

{ #category : 'coverage' }
PVGraphicsTest class >> projectClassesReferencedBy: aCompiledMethod [
	"The project classes named in aCompiledMethod, read from its syntax tree rather than from
	 its literals, because a class named only inside a nested block does not appear among the
	 literals of the enclosing method."

	| classes |
	classes := aCompiledMethod ast allChildren
		           select: [ :node |
		           node isVariable and: [ node isGlobalVariable ] ]
		           thenCollect: [ :node |
		           Smalltalk at: node name ifAbsent: [ nil ] ].
	^ classes
		  select: [ :each |
			  each notNil and: [
				  each isBehavior and: [
					  self projectClasses includes: each instanceSide ] ] ]
		  thenCollect: [ :each | each instanceSide ]
]

{ #category : 'coverage' }
PVGraphicsTest class >> projectPackageNamePrefix [
	"What every package of this project is called first. The walks below ask the organiser by
	 prefix rather than naming the packages one at a time, so a package added to the project is
	 read the day it is created."

	^ 'PharoVulkan'
]

{ #category : 'coverage' }
PVGraphicsTest class >> projectPackageNames [
	"Every package of this project that holds code under test. The test packages are left out,
	 because the walk starts there and asks what the tests reach."

	^ (PackageOrganizer default packages select: [ :each |
		   (each name beginsWith: self projectPackageNamePrefix) and: [ 
			   (each name endsWith: self testPackageNameSuffix) not ] ])
		  collect: [ :each | each name ]
]

{ #category : 'coverage' }
PVGraphicsTest class >> testPackageNameSuffix [
	"What every test package of this project is called last. Pharo's own convention, which
	 Renraku checks, is that a package holding test classes ends in this, so asking the organiser
	 for the suffix finds the test packages and nothing else. A seventh test package is read the
	 day it is created."

	^ '-Tests'
]

{ #category : 'coverage' }
PVGraphicsTest class >> testPackageNames [
	^ (PackageOrganizer default packages select: [ :each |
		   (each name beginsWith: self projectPackageNamePrefix) and: [ 
			   each name endsWith: self testPackageNameSuffix ] ]) collect: [ :each | each name ]
]

{ #category : 'helpers - drawing' }
PVGraphicsTest >> assertCircleWindowScene: aScene draws: aCount [
	"What every window of the circle leaves behind: the frames it was asked for, and nothing of
	 the device."

	self assert: aScene framesDrawn equals: aCount.
	self assert: (aScene lifecycleReport allSatisfy: [ :each |
			 (aScene class unownedSlotNames includes: each key) or: [
				 each value = PVVertexScene releasedLabel ] ])
]

{ #category : 'helpers - drawing' }
PVGraphicsTest >> assertEveryPixelRuleOf: aScene [
	aScene pixelRules do: [ :rule |
		self
			assert: (rule holdsFor: (aScene pixelAt: rule position))
			description: rule description , ' at ' , rule position printString , ' found '
				, (aScene pixelAt: rule position) printString ]
]

{ #category : 'helpers - matrix' }
PVGraphicsTest >> assertMatrix: aMatrix maps: aPoint to: expectedPoint [
	"A rotation answers irrational floats, so the three coordinates are compared within a
	 tolerance rather than by equality, and the homogeneous coordinate must stay one."

	| mapped |
	mapped := aMatrix
		          transformX: (aPoint at: 1)
		          y: (aPoint at: 2)
		          z: (aPoint at: 3).
	1 to: 3 do: [ :each |
		self
			assert: (mapped at: each)
			closeTo: (expectedPoint at: each)
			precision: self matrixPrecision ].
	self assert: (mapped at: 4) equals: 1.0
]

{ #category : 'helpers - matrix' }
PVGraphicsTest >> assertMatrix: aMatrix seesPoint: aPoint at: expectedPoint [
	"Where the point lands once divided by the fourth coordinate, which is what the hardware
	 does between the vertex half and the picture."

	| mapped |
	mapped := aMatrix
		          transformX: aPoint first
		          y: aPoint second
		          z: aPoint third.
	(mapped first: 3) with: expectedPoint do: [ :each :expected |
		self
			assert: each / mapped fourth
			closeTo: expected
			precision: self matrixPrecision ]
]

{ #category : 'private' }
PVGraphicsTest >> assertValidSpirv: bytes description: aDescription [
	"A magic-number check only proves the first four bytes. Ask spirv-val for the verdict
	 on the whole module, and skip rather than fail when the tool is not installed."
	| validator |
	self assert: bytes class equals: ByteArray.
	self deny: bytes isEmpty.
	PVSpirvValidator isAvailable ifFalse: [ self skip ].
	validator := PVSpirvValidator on: bytes.
	self
		assert: validator isValid
		description: aDescription , ' produced invalid SPIR-V: ' , validator validationOutput
]

{ #category : 'running' }
PVGraphicsTest >> colouredFWindowSceneDo: aBlock [
	"A window scene of the turning F, on a context of its own, released before it is answered."

	^ self
		  windowScene: PVWindowColouredFScene
		  contextFrom: [ :extensions |
			  VkContext graphicsContextForExtensions: extensions ]
		  do: aBlock
]

{ #category : 'helpers - geometry' }
PVGraphicsTest >> faceStep [
	"How far from a face to probe when asking which side of it is inside. Smaller than the
	 thinnest part of the letter, which is the thirty units of the column, and large enough
	 that no float lands back on the face."

	^ 1.0
]

{ #category : 'running' }
PVGraphicsTest >> litFWindowSceneDo: aBlock [
	"A window scene of the lit F, on a context of its own, released before it is answered."

	^ self
		  windowScene: PVWindowLitFScene
		  contextFrom: [ :extensions |
			  VkContext graphicsContextForExtensions: extensions ]
		  do: aBlock
]

{ #category : 'helpers - matrix' }
PVGraphicsTest >> matrixPrecision [
	"Double-precision sines of a quarter turn are exact to far more than this; the tolerance is
	 here so a product of three matrices does not fail on its last bit."

	^ 1.0e-9
]

{ #category : 'helpers - geometry' }
PVGraphicsTest >> middleOfFace: aFace [
	"The average of the four corners, which is a point of the face itself for any quad this
	 solid is made of."

	^ (1 to: 3) collect: [ :axis |
		  (aFace corners inject: 0.0 into: [ :sum :corner |
			   sum + (corner at: axis) ]) / aFace corners size ]
]

{ #category : 'helpers - geometry' }
PVGraphicsTest >> mouseButton: aNumber event: anEventClass at: aPoint [
	^ anEventClass new
		  button: aNumber;
		  position: aPoint;
		  yourself
]

{ #category : 'private' }
PVGraphicsTest >> offscreenTargetExtent: aPoint do: aBlock [
	"A colour attachment needs a device that can draw, which the compute context does not ask
	 for, so every target test builds the offscreen context by name. The block receives the
	 target, a queue and a command pool; everything is released afterwards even if it raises."

	| context queue pool target |
	context := VkContext offscreenGraphicsContext.
	[
	queue := context computeQueue.
	pool := context device createCommandPool: context computeQueueFamily.
	target := nil.
	[
	target := PVOffscreenTarget on: context device extent: aPoint.
	aBlock
		value: target
		value: queue
		value: pool ] ensure: [
		target ifNotNil: [ target destroy ].
		pool destroy ] ] ensure: [ context destroy ]
]

{ #category : 'helpers - geometry' }
PVGraphicsTest >> point: aPoint movedAlong: aVector by: aDistance [
	^ (1 to: 3) collect: [ :axis |
		  (aPoint at: axis) + ((aVector at: axis) * aDistance) ]
]

{ #category : 'private - helpers' }
PVGraphicsTest >> pressCloseOnEveryWatchedWindow [
	"What the OS close button does, minus SDL: deliver an OSWindowCloseEvent to every live
	 window whose events a PVWindowCloseWatcher handles. The window is found by its handler
	 because a forked run hands back its scene, not its window."

	self watchedWindows do: [ :window |
		window deliverEvent: (OSWindowCloseEvent new
				 window: window;
				 yourself) ]
]

{ #category : 'helpers - geometry' }
PVGraphicsTest >> projectedLettersAtTurn: radians [
	"The circle as the camera sees it that far round, on the extent the gate renders at."

	^ PVOffscreenLetterCircleScene new
		  turn: radians;
		  projectedOn: PVOffscreenLetterCircleScene exampleExtent
]

{ #category : 'helpers - geometry' }
PVGraphicsTest >> projectedTexturedF [
	^ PVProjectedLetterF
		  letter: PVLetterF new
		  matrix: (PVLetterF matrixForTurn: Float pi / 6.0)
		  extent: 512 @ 512
]

{ #category : 'helpers - drawing' }
PVGraphicsTest >> rendered: aSceneClass on: aVkContext testingDepth: aBoolean do: aBlock [
	"Draws one scene class once into an offscreen target of its example extent and passes the
	 scene to the block; the scene is released afterwards even if the block raises. The caller
	 builds and destroys the context, so the test that names the scene class is the one that
	 reaches the device, which is what the coverage test reads."

	| scene |
	scene := nil.
	[
	scene := aSceneClass
		         on: aVkContext
		         extent: aSceneClass exampleExtent
		         testingDepth: aBoolean.
	scene renderOnce.
	aBlock value: scene ] ensure: [ scene ifNotNil: [ scene destroy ] ]
]

{ #category : 'running' }
PVGraphicsTest >> renderedColouredFTestingDepth: aBoolean do: aBlock [
	"Draws the coloured F once into an offscreen target and passes the scene to the block. The
	 boolean decides whether the target carries a depth attachment at all: with it, the pass
	 tests depth and the nearest face wins a pixel; without it, the last face recorded wins,
	 which is the control the depth tests compare against. The scene and the context are
	 released afterwards even if the block raises."

	| context scene |
	context := VkContext offscreenGraphicsContext.
	[
	scene := nil.
	[
	scene := PVOffscreenColouredFScene
		         on: context
		         extent: PVOffscreenColouredFScene exampleExtent
		         testingDepth: aBoolean.
	scene renderOnce.
	aBlock value: scene ] ensure: [ scene ifNotNil: [ scene destroy ] ] ]
		ensure: [ context destroy ]
]

{ #category : 'running' }
PVGraphicsTest >> renderedOffscreenTriangleDo: aBlock [
	"Draws the hello triangle once into an offscreen target of the example extent and passes
	 the scene to the block. The extent is square, which most of the pixel tests want: their
	 measured coordinates were taken on it."

	self
		renderedOffscreenTriangleOfExtent: PVOffscreenTriangleScene exampleExtent
		do: aBlock
]

{ #category : 'running' }
PVGraphicsTest >> renderedOffscreenTriangleOfExtent: aPoint do: aBlock [
	"Draws the hello triangle once into an offscreen target of the given extent and passes the
	 scene to the block, which can then probe pixels. Drawing needs a device that can do
	 graphics, which the plain compute context does not ask for. The scene and the context are
	 released afterwards even if the block raises."

	| context scene |
	context := VkContext offscreenGraphicsContext.
	[
	scene := nil.
	[
	scene := PVOffscreenTriangleScene on: context extent: aPoint.
	scene renderOnce.
	aBlock value: scene ] ensure: [ scene ifNotNil: [ scene destroy ] ] ]
		ensure: [ context destroy ]
]

{ #category : 'running' }
PVGraphicsTest >> renderedOffscreenTrianglePairDo: aBlock [
	"Renders the same triangle twice at the same extent, once with the hand-built SPIR-V and
	 once with the shaders the DSL compiles, and passes both scenes to the block. One context
	 and one extent serve both, so the two renders can differ only in their shaders."

	| context handBuilt fromDsl extent |
	context := VkContext offscreenGraphicsContext.
	extent := PVOffscreenTriangleScene exampleExtent.
	[
	handBuilt := nil.
	fromDsl := nil.
	[
	handBuilt := PVOffscreenTriangleScene on: context extent: extent.
	handBuilt renderOnce.
	fromDsl := PVGlslOffscreenTriangleScene on: context extent: extent.
	fromDsl renderOnce.
	aBlock value: handBuilt value: fromDsl ] ensure: [
		fromDsl ifNotNil: [ fromDsl destroy ].
		handBuilt ifNotNil: [ handBuilt destroy ] ] ] ensure: [ context destroy ]
]

{ #category : 'helpers - geometry' }
PVGraphicsTest >> solidF: aLetterF holdsPoint: aPoint [
	"Whether the point is inside the extruded letter: within its thickness along z, and inside
	 one of the three rectangles of the flat outline. The rectangles are asked for, so the
	 answer follows the geometry rather than a second copy of it."

	| flat |
	((aPoint at: 3) between: 0.0 and: PVLetterF thickness) ifFalse: [ ^ false ].
	flat := (aPoint at: 1) @ (aPoint at: 2).
	^ aLetterF class rectangles anySatisfy: [ :each | each containsPoint: flat ]
]

{ #category : 'running' }
PVGraphicsTest >> submitSignalling: aCommandBuffer semaphore: aSemaphore on: aQueue [
	"Submits one command buffer that signals a semaphore and waits for nothing, which no
	 product path needs: the window path's wait semaphore is signalled by acquiring a
	 swapchain image. The test needs a signalled semaphore to wait on, so it builds the batch
	 from the same builders the product paths use and hands it to the same recorder."

	| bufferInfo signalInfo batch |
	bufferInfo := VkQueue commandBufferSubmitInfoFor:
		              aCommandBuffer handle getHandle.
	[
	signalInfo := VkQueue semaphoreSubmitInfoFor: aSemaphore handle getHandle.
	[
	batch := VkQueue
		         submitInfoFor: bufferInfo getHandle
		         waitSemaphoreInfo: nil
		         signalSemaphoreInfo: signalInfo.
	[ aQueue submitBatch: batch fence: ExternalAddress null ] ensure: [
		batch getHandle free ] ] ensure: [ signalInfo getHandle free ] ]
		ensure: [ bufferInfo getHandle free ]
]

{ #category : 'tests' }
PVGraphicsTest >> testABoundedWindowRunDrawsEveryFrameWhenNoCloseComes [
	"With no close the bound is the only stop, and with a close already recorded before the
	 first frame nothing is drawn at all: the request is read before each frame, not after."

	| watcher open closed |
	watcher := PVWindowCloseWatcher new.
	open := PVClosingSceneStub new closeOnFrame: nil watcher: watcher.
	PVVertexScene renderFramesOf: open atMost: 5 until: watcher.
	closed := PVClosingSceneStub new closeOnFrame: nil watcher: watcher.
	watcher handleEvent: OSWindowCloseEvent new.
	PVVertexScene renderFramesOf: closed atMost: 5 until: watcher.
	self
		assert: open framesDrawn equals: 5;
		assert: closed framesDrawn equals: 0
]

{ #category : 'tests' }
PVGraphicsTest >> testABoundedWindowRunStopsAtTheFirstOSClose [
	"renderTriangleWith: and turnTheFWith: draw at most exampleFrameCount frames, but a close
	 pressed during frame three must end the run before frame four, so the window does not
	 keep drawing for seconds after the reader asked it to go."

	| watcher scene |
	watcher := PVWindowCloseWatcher new.
	scene := PVClosingSceneStub new closeOnFrame: 3 watcher: watcher.
	PVVertexScene renderFramesOf: scene atMost: PVHelloTriangleScene exampleFrameCount until: watcher.
	self assert: scene framesDrawn equals: 3
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testACameraAQuarterRoundStandsWhereAQuarterTurnSendsTheFront [
	"The camera goes round the way the letters turn, so one angle means one direction for both:
	 a quarter turn sends the front, negative z, to negative x."

	| camera |
	camera := PVCamera
		          circlingAt: Float pi / 2.0
		          radius: 500.0
		          height: 0.0
		          aspectRatio: 1.0.
	self assert: camera eye first closeTo: -500.0.
	self assert: camera eye third closeTo: 0.0
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testACameraKeepsItsDistanceAllTheWayRound [
	"The circle is one: at every angle the eye is as far from the middle, as high, and the middle
	 stays straight ahead at the same distance."

	0 to: 7 do: [ :eighth |
		| camera eye mapped |
		camera := PVCamera
			          circlingAt: Float pi / 4.0 * eighth
			          radius: 400.0
			          height: 300.0
			          aspectRatio: 1.0.
		eye := camera eye.
		self assert: (eye first squared + eye third squared) sqrt closeTo: 400.0.
		self assert: eye second closeTo: -300.0.
		mapped := camera viewProjection transformX: 0.0 y: 0.0 z: 0.0.
		self assert: mapped first closeTo: 0.0.
		self assert: mapped second closeTo: 0.0.
		self assert: mapped fourth closeTo: 500.0 ]
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testACameraOnItsCircleLooksAtTheMiddleFromTheFrontAtNoAngle [
	"At no angle the eye stands before the scene, on the side negative z points to, and as high as
	 it was told. The middle of the circle lands in the middle of the picture."

	| camera mapped |
	camera := PVCamera circlingAt: 0.0 radius: 500.0 height: 150.0 aspectRatio: 1.0.
	camera eye with: #( 0.0 -150.0 -500.0 ) do: [ :each :expected |
		self assert: each closeTo: expected ].
	self assert: camera target equals: #( 0.0 0.0 0.0 ).
	mapped := camera viewProjection transformX: 0.0 y: 0.0 z: 0.0.
	self assert: mapped first closeTo: 0.0.
	self assert: mapped second closeTo: 0.0
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testACameraReachesFromItsNearPlaneToItsFarOne [
	"A point straight ahead at the near distance has depth nought, and one at the far distance
	 depth one."

	| camera |
	camera := PVCamera circlingAt: 0.0 radius: 500.0 height: 0.0 aspectRatio: 1.0.
	self
		assertMatrix: camera viewProjection
		seesPoint: { 0.0. 0.0. PVCamera nearDistance - 500.0 }
		at: #( 0.0 0.0 0.0 ).
	self
		assertMatrix: camera viewProjection
		seesPoint: { 0.0. 0.0. PVCamera farDistance - 500.0 }
		at: #( 0.0 0.0 1.0 )
]

{ #category : 'tests - pipeline' }
PVGraphicsTest >> testACommandBufferTakesASecondVertexBufferOnThisMachine [
	"The bind of a buffer at a binding other than the first is accepted while recording. What a
	 draw makes of it is asserted on the pixels of the circle of letters."

	| context pool buffer |
	context := VkContext offscreenGraphicsContext.
	[
	pool := VkCommandPool on: context device queueFamilyIndex: context computeQueueFamily.
	buffer := VkBuffer on: context device size: 20 usage: VkBufferUsage vertexBufferBit.
	[
	pool allocateBuffer do: [ :c |
		c bindVertexBuffer: buffer.
		c bindVertexBuffer: buffer atBinding: VkGraphicsPipeline instanceBufferBinding ] ]
		ensure: [
			buffer destroy.
			pool destroy ] ] ensure: [ context destroy ]
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testADragMovesThePictureTheWayTheHandGoes [
	"Asked of the projection itself: a point in front of the middle lands further right after a
	 drag to the right, and further down after a drag down."

	| orbit pixelOf before after |
	pixelOf := [ :camera |
		           (PVProjectedLetters
			            camera: camera
			            placements: { (PVLetterPlacement at: #( 0.0 0.0 -200.0 ) turn: 0.0) }
			            extent: 800 @ 600) letters first pixelOf: #( 50.0 75.0 0.0 ) ].
	orbit := PVCameraOrbit new.
	before := pixelOf value: (orbit cameraOfAspectRatio: 4 / 3).
	orbit dragBy: 40 @ 0.
	after := pixelOf value: (orbit cameraOfAspectRatio: 4 / 3).
	self assert: after x > before x.
	orbit := PVCameraOrbit new.
	orbit dragBy: 0 @ 40.
	after := pixelOf value: (orbit cameraOfAspectRatio: 4 / 3).
	self assert: after y > before y
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testADragOfAPixelMovesTheOrbitByItsNamedSteps [
	| orbit |
	orbit := PVCameraOrbit new.
	orbit dragBy: 10 @ 20.
	orbit zoomBy: 2.
	self assert: (orbit angle closeTo: 10 * PVCameraOrbit radiansPerPixel precision: 1.0e-9).
	self
		assert: orbit height
		equals: PVLetterCircleDrawing cameraHeight + (20 * PVCameraOrbit unitsPerPixel).
	self
		assert: orbit radius
		equals: PVLetterCircleDrawing cameraRadius - (2 * PVCameraOrbit unitsPerWheelStep)
]

{ #category : 'tests - drawings' }
PVGraphicsTest >> testADrawingRecordsItsDrawAndPushesAMatrixOnlyIfItsShadersTakeOne [
	"The scene binds the pipeline and the vertex buffer; the drawing records the rest. The
	 triangle's shaders take no pushed bytes, so it records the draw alone; the F's take a
	 matrix, which is pushed for the turn the scene asks for, before the draw."

	| triangle letter turn |
	turn := 0.3.
	triangle := PVRecordingCommandBufferStub new.
	PVTriangleDrawing new recordDrawInto: triangle layout: #layout turn: turn.
	self assert: triangle recorded equals: { #draw: -> 3 }.
	letter := PVRecordingCommandBufferStub new.
	PVColouredFDrawing new recordDrawInto: letter layout: #layout turn: turn.
	self
		assert: letter recorded
		equals: {
				(#pushConstants:layout: -> {
					 (PVLetterF matrixForTurn: turn) pushConstantBytes.
					 #layout }).
				(#draw: -> PVLetterF new vertexCount) }
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testADrawingThatSamplesNothingBindsNoSetAndAsksForNoLayout [
	| descriptors |
	descriptors := PVColouredFDrawing new descriptorsOn: nil.
	self assert: descriptors setLayouts isEmpty.
	self assert: descriptors hasMipChain.
	descriptors recordBindInto: nil layout: nil.
	descriptors destroy
]

{ #category : 'tests - lit F' }
PVGraphicsTest >> testAFaceIsAsBrightAsItLooksTowardsTheLight [
	"Full brightness for a face that looks straight at the light, the ambient floor for one that
	 looks along it or away from it, and the cosine between the two. The direction is a unit
	 vector, or the first of these would not be one."

	self
		assert: (PVLitFShaders brightnessOfNormal: PVLitFShaders lightDirection)
		closeTo: 1.0.
	self assert: (PVLitFShaders brightnessOfNormal: #( 0.0 0.0 -1.0 )) closeTo: 0.84.
	self assert: (PVLitFShaders brightnessOfNormal: #( -1.0 0.0 0.0 )) closeTo: 0.68.
	self assert: (PVLitFShaders brightnessOfNormal: #( 0.0 1.0 0.0 )) closeTo: 0.2.
	self assert: (PVLitFShaders brightnessOfNormal: #( 0.0 0.0 1.0 )) closeTo: 0.2
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testAFacePointAtSomeTextureCoordinatesIsReadBackAtThem [
	"The texture coordinates of a face run along its first edge and along its last, as the
	 corner table of its vertices says, so the corners land at the corners of the unit square
	 and any point in between is read back where it was put."

	| face point |
	face := PVLetterF new sideFaces third.
	self
		assert: (face pointAtTextureCoordinates: 0 @ 0)
		equals: face corners first.
	self
		assert: (face pointAtTextureCoordinates: 1 @ 1)
		equals: face corners third.
	face corners
		with: PVLetterFFace cornerTextureCoordinates
		do: [ :corner :uv |
			self
				assert: (face textureCoordinatesOf: corner)
				equals: uv first @ uv second ].
	point := face pointAtTextureCoordinates: 0.3 @ 0.7.
	self assert: ((face textureCoordinatesOf: point) - (0.3 @ 0.7)) r < 1.0e-9
]

{ #category : 'tests - geometry' }
PVGraphicsTest >> testAFaceRefusesAnythingButFourCorners [
	"Three corners would answer a normal and five would be read as a quad, so a face says no
	 where it is built rather than drawing something that is not there."

	self
		should: [
			PVLetterFFace
				corners: {
						#( 0.0 0.0 0.0 ).
						#( 1.0 0.0 0.0 ).
						#( 1.0 1.0 0.0 ) }
				colour: PVLetterF frontColumnColour ]
		raise: Error
]

{ #category : 'tests - lit F' }
PVGraphicsTest >> testAFaceThatLooksAtTheLightShowsItsOwnColour [
	"Full brightness changes nothing: the colour the letter declares is the colour predicted."

	| drawing |
	drawing := PVLitFDrawing new.
	self
		assert: (drawing
				 litColourOf: drawing letterF faces first
				 atTurn: PVOffscreenLitFScene turnTowardsTheLight)
		equals: PVLetterF frontColumnColour
]

{ #category : 'tests - vertices' }
PVGraphicsTest >> testAFloatIsWrittenIntoTheVertexDataAsFourLittleEndianBytes [
	"The vertex buffer holds IEEE 32-bit floats in device order, which is little endian on every
	 machine this project runs on. The bytes are pinned here before the masks and the shifts are
	 replaced by the one send that names the rule, and the scene's own size constant is used for
	 the buffer, so neither the width of a float nor the count of them is written inline."

	| scene data |
	scene := PVTriangleScene basicNew.
	data := ByteArray new: PVTriangleScene bytesPerFloat.
	scene putFloat: 1.0 into: data at: 1.
	self assert: data equals: #[ 0 0 128 63 ].
	scene putFloat: -0.5 into: data at: 1.
	self assert: data equals: #[ 0 0 0 191 ].
	self deny: ((PVTriangleScene >> #putFloat:into:at:) literals includes: 16rFF).
	self assert: (scene buildVertexData size = PVTriangleScene vertexDataSize).
	self deny:
		((PVTriangleScene >> #buildVertexData) literals includes:
			 PVTriangleScene vertexDataSize)
]

{ #category : 'tests - framebuffer' }
PVGraphicsTest >> testAFramebufferOfAColourAndADepthViewBindsBothOnThisMachine [
	"The letter F renders into a framebuffer holding two views: the colour image it is copied
	 out of and the depth image it is tested against. The driver refuses a framebuffer whose
	 attachments do not match the pass, so a handle here states that the run, its count and the
	 pass agree. The request is checked beside it, because the count is now read from the views
	 given rather than from a constant."

	| context colour depth pass framebuffer |
	context := VkContext offscreenGraphicsContext.
	[
	colour := VkImage
		          on: context device
		          format: PVOffscreenTarget colorFormat
		          extent: VkImage exampleExtent
		          usage: VkImageUsage colorAttachmentBit.
	colour createView.
	depth := VkImage
		         on: context device
		         format: context physicalDevice depthAttachmentFormat
		         extent: VkImage exampleExtent
		         usage: VkImageUsage depthStencilAttachmentBit.
	depth createView.
	pass := VkRenderPass
		        createOffscreenColorAndDepthPassDevice: context device
		        format: PVOffscreenTarget colorFormat
		        depthFormat: context physicalDevice depthAttachmentFormat.
	framebuffer := VkFramebuffer
		               on: context device
		               renderPass: pass
		               imageViews: {
				               colour view.
				               depth view }
		               extent: VkImage exampleExtent.
	[ self deny: framebuffer handle getHandle isNull ] ensure: [
		framebuffer destroy.
		pass destroy.
		depth destroy.
		colour destroy ] ] ensure: [ context destroy ]
]

{ #category : 'tests - framebuffer' }
PVGraphicsTest >> testAFramebufferRequestCountsTheViewsItWasGiven [
	"The framebuffer request declares as many attachments as there are views, which is one for
	 the triangle path and two where a depth view follows the colour one. No device is needed
	 to build a request, and the run of handles is freed with it."

	#( 1 2 ) do: [ :count |
		| run info |
		run := VkFramebuffer attachmentsOutsideObjectMemory:
			       ((1 to: count) collect: [ :each | ExternalAddress null ]).
		info := VkFramebuffer
			        createInfoForRenderPass: ExternalAddress null
			        attachments: run
			        count: count
			        extent: VkImage exampleExtent.
		[
		self assert: info attachmentCount equals: count.
		self assert: info width equals: VkImage exampleExtent x ] ensure: [
			info getHandle free.
			run free ] ]
]

{ #category : 'tests - lit F' }
PVGraphicsTest >> testALitRuleAcceptsThePredictedColourAndNoOther [
	"Without a device: a rule that accepted anything would let every render through. The front of
	 the column seen square on must show 0.84 of its colour, so its rule refuses the full colour
	 and the ambient one, and the rule of a notch refuses a lit face. A scene no one turned
	 stands where every offscreen F does."

	| scene rules front notch middle |
	scene := PVOffscreenLitFScene new.
	self assert: scene turn equals: PVOffscreenLitFScene exampleTurn.
	scene turn: 0.0.
	rules := scene predictedRulesOn: PVOffscreenLitFScene exampleExtent testingDepth: true.
	front := rules first.
	notch := rules last.
	middle := scene letterF faces first pointAtTextureCoordinates: 0.5 @ 0.5.
	self assert: front position equals: ((PVProjectedLetterF
			  letter: scene letterF
			  matrix: (PVLetterF matrixForTurn: 0.0)
			  extent: PVOffscreenLitFScene exampleExtent) pixelOf: middle).
	self assert: (front holdsFor: #( 193 42 50 255 )).
	self deny: (front holdsFor: #( 230 50 60 255 )).
	self deny: (front holdsFor: #( 46 10 12 255 )).
	self assert: (notch holdsFor: #( 0 0 0 255 )).
	self deny: (notch holdsFor: #( 193 42 50 255 ))
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testALookAtMatrixPutsTheTargetStraightAheadAndKeepsUpUp [
	"From a hundred to the right of the origin, the origin lies a hundred straight ahead. What
	 the world calls up, negative y, stays up in the picture. Away along z in the world is then on
	 the right, since the eye looks to the left."

	| view |
	view := PVMat4
		        lookAtFrom: #( 100.0 0.0 0.0 )
		        to: #( 0.0 0.0 0.0 )
		        up: #( 0.0 -1.0 0.0 ).
	self assertMatrix: view maps: #( 0.0 0.0 0.0 ) to: #( 0.0 0.0 100.0 ).
	self assertMatrix: view maps: #( 0.0 -5.0 0.0 ) to: #( 0.0 -5.0 100.0 ).
	self assertMatrix: view maps: #( 0.0 0.0 7.0 ) to: #( 7.0 0.0 100.0 )
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testALookAtMatrixRefusesAViewAlongItsOwnUp [
	"Straight up or straight down, no direction of the picture is up, so there is no matrix."

	self
		should: [
			PVMat4
				lookAtFrom: #( 0.0 -100.0 0.0 )
				to: #( 0.0 0.0 0.0 )
				up: #( 0.0 -1.0 0.0 ) ]
		raise: Error
		withExceptionDo: [ :error |
		self assert: (error messageText includesSubstring: 'no direction') ]
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testALookAtMatrixSeesATargetAwayFromTheOriginFromASlantedPlace [
	"The eye goes to the origin and the target straight ahead, whichever points of the world they
	 are. Above the target stays straight above it, and no length changes."

	| view above |
	view := PVMat4
		        lookAtFrom: #( 1.0 2.0 4.0 )
		        to: #( 3.0 5.0 10.0 )
		        up: #( 0.0 -1.0 0.0 ).
	self assertMatrix: view maps: #( 1.0 2.0 4.0 ) to: #( 0.0 0.0 0.0 ).
	self assertMatrix: view maps: #( 3.0 5.0 10.0 ) to: #( 0.0 0.0 7.0 ).
	above := view transformX: 3.0 y: -5.0 z: 10.0.
	self assert: above first closeTo: 0.0 precision: self matrixPrecision.
	self assert: above second < 0.
	self
		assert: above second squared + above third squared
		closeTo: 4 + 49 + 36
		precision: self matrixPrecision
]

{ #category : 'tests - letter F' }
PVGraphicsTest >> testAMatrixAnswersItsPushConstantBytesInTheOrderItWritesThem [
	"The bytes a frame pushes are the same sixty-four the matrix writes into a block of its
	 own, so the scene has one way of spelling the push and not two."

	| matrix expected |
	matrix := PVMat4 rotationY: PVOffscreenColouredFScene exampleTurn.
	expected := ByteArray new: PVMat4 byteCount.
	matrix writeInto: expected at: 1.
	self assert: matrix pushConstantBytes equals: expected.
	self
		assert: matrix pushConstantBytes size
		equals: matrix pushConstantByteCount
]

{ #category : 'tests - matrix' }
PVGraphicsTest >> testAMatrixRefusesAnythingButSixteenElements [
	"A short element array would be read past its end by atRow:column: and would write fewer
	 than sixty-four push-constant bytes, so it is refused where it is given."

	self should: [ PVMat4 elements: #( 1.0 0.0 0.0 ) ] raise: Error.
	self
		should: [ PVMat4 elements: (Array new: 17 withAll: 0.0) ]
		raise: Error
]

{ #category : 'tests - matrix' }
PVGraphicsTest >> testAMatrixWritesSixtyFourLittleEndianBytes [
	"What vkCmdPushConstants reads: sixteen 32-bit floats, column by column, little-endian.
	 1.0 is 16r3F800000, so the fourth byte of the first element says both the width and the
	 byte order."

	| bytes |
	bytes := ByteArray new: 64.
	PVMat4 identity writeInto: bytes at: 1.
	self assert: (bytes first: 4) equals: #[ 0 0 16r80 16r3F ].
	self assert: (bytes last: 4) equals: #[ 0 0 16r80 16r3F ].
	self assert: (bytes copyFrom: 5 to: 8) equals: #[ 0 0 0 0 ].
	self
		assert: (PVMat4 identity pushConstantByteCount)
		equals: bytes size
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testANarrowerFieldOfViewReachesTheEdgeOfThePictureSooner [
	"Under sixty degrees a point reaches the edge once it is as far to the side as the tangent of
	 thirty, whatever its distance."

	| projection |
	projection := PVMat4
		              perspectiveFieldOfView: Float pi / 3.0
		              aspectRatio: 1.0
		              near: 10.0
		              far: 1000.0.
	self
		assertMatrix: projection
		seesPoint: { (10.0 / 3.0 sqrt). 0.0. 10.0 }
		at: #( 1.0 0.0 0.0 )
]

{ #category : 'tests - pipeline' }
PVGraphicsTest >> testAPairThatDeclaresInstanceAttributesReadsThemFromASecondBufferOneStepAnInstance [
	"The attributes of an instance follow those of a vertex in location, but they live in a buffer
	 of their own, so their offsets start again from nought and their stride is their own."

	| pair bindings attributes |
	pair := PVLetterFShaders newAnonymousSubclass.
	pair class compile: 'instanceComponents ^ #( 3 2 )'.
	bindings := VkGraphicsPipeline vertexBindingDescriptionsForShaders: pair.
	self
		assert: (bindings collect: [ :each | each binding ]) asArray
		equals: {
				VkGraphicsPipeline vertexBufferBinding.
				VkGraphicsPipeline instanceBufferBinding }.
	self
		assert: (bindings collect: [ :each | each inputRate ]) asArray
		equals: {
				VkVertexInputRate vertex.
				VkVertexInputRate instance }.
	self assert: (bindings collect: [ :each | each stride ]) asArray equals: #( 24 20 ).
	attributes := VkGraphicsPipeline vertexAttributeDescriptionsForShaders: pair.
	self assert: (attributes collect: [ :each | each location ]) asArray equals: #( 0 1 2 3 ).
	self assert: (attributes collect: [ :each | each binding ]) asArray equals: #( 0 0 1 1 ).
	self assert: (attributes collect: [ :each | each offset ]) asArray equals: #( 0 12 0 12 )
]

{ #category : 'tests - render pass' }
PVGraphicsTest >> testAPassWithADepthAttachmentDeclaresBothOfThemAndPointsTheSubpassAtTheDepthOne [
	"The letter F needs a depth attachment beside the colour one. This states what the builders
	 write for it, without a device: two attachment descriptions in one run, the depth one
	 cleared on load and left in the layout a subpass reads it in, a subpass that points at
	 both references, and a request that declares both attachments. The colour attachment is
	 still the first, because the colour reference names it by index."

	| run colourReference depthReference subpass info |
	run := VkRenderPass
		       attachmentRunForFormat: PVOffscreenTarget colorFormat
		       finalLayout: VkImageLayout transferSrcOptimal
		       depthFormat: VkFormat d32Sfloat.
	colourReference := VkRenderPass colorAttachmentReference.
	depthReference := VkRenderPass depthAttachmentReference.
	subpass := VkRenderPass
		           subpassDescriptionReading: colourReference
		           depth: depthReference.
	info := VkRenderPass createInfoForAttachments: run subpass: subpass.
	[
	self assert: run size equals: 2.
	self assert: run first format equals: PVOffscreenTarget colorFormat.
	self assert: run first finalLayout equals: VkImageLayout transferSrcOptimal.
	self assert: run second format equals: VkFormat d32Sfloat.
	self assert: run second loadOp equals: VkAttachmentLoadOp clear.
	self
		assert: run second finalLayout
		equals: VkImageLayout depthStencilAttachmentOptimal.
	self
		assert: depthReference layout
		equals: VkImageLayout depthStencilAttachmentOptimal.
	self deny: subpass pDepthStencilAttachment isNull.
	self assert: info attachmentCount equals: run size ] ensure: [
		info getHandle free.
		subpass getHandle free.
		depthReference getHandle free.
		colourReference getHandle free.
		run first getHandle free ]
]

{ #category : 'tests - render pass' }
PVGraphicsTest >> testAPassWithADepthAttachmentIsAcceptedOnThisMachineAndSaysItHasOne [
	"The depth variants of both pass paths on a real device, which is what would break if a
	 structure were freed before the driver read it or an attachment index named the wrong
	 attachment. The pass also answers whether it has a depth attachment, because the pipeline
	 created against it asks that rather than being told twice."

	| context plain depth |
	context := VkContext offscreenGraphicsContext.
	[
	plain := VkRenderPass
		         createOffscreenColorPassDevice: context device
		         format: PVOffscreenTarget colorFormat.
	depth := VkRenderPass
		         createOffscreenColorAndDepthPassDevice: context device
		         format: PVOffscreenTarget colorFormat
		         depthFormat: context physicalDevice depthAttachmentFormat.
	[
	self deny: depth handle getHandle isNull.
	self assert: depth hasDepthAttachment.
	self deny: plain hasDepthAttachment ] ensure: [
		depth destroy.
		plain destroy ] ] ensure: [ context destroy ]
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testAPerspectiveMatrixNarrowsTheWidthByTheAspectRatio [
	"The field of view is the vertical one. In a picture twice as wide as it is high, a point
	 must stand twice as far to the side to reach the edge, and just as far up."

	| projection |
	projection := PVMat4
		              perspectiveFieldOfView: Float pi / 2.0
		              aspectRatio: 2.0
		              near: 10.0
		              far: 1000.0.
	self assertMatrix: projection seesPoint: #( 20.0 10.0 10.0 ) at: #( 1.0 1.0 0.0 )
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testAPerspectiveMatrixPutsTheNearPlaneAtZeroAndTheFarPlaneAtOne [
	"The eye stands at the origin and looks along z, away from the viewer, which is the way depth
	 grows in every scene here. A point on the near plane lands at depth nought once its
	 coordinates are divided by the fourth, and one on the far plane at one. A quarter turn of
	 view puts a point as far to the side as it is away on the edge of the picture."

	| projection |
	projection := PVMat4
		              perspectiveFieldOfView: Float pi / 2.0
		              aspectRatio: 1.0
		              near: 10.0
		              far: 1000.0.
	self assertMatrix: projection seesPoint: #( 0.0 0.0 10.0 ) at: #( 0.0 0.0 0.0 ).
	self assertMatrix: projection seesPoint: #( 0.0 0.0 1000.0 ) at: #( 0.0 0.0 1.0 ).
	self assertMatrix: projection seesPoint: #( 10.0 -10.0 10.0 ) at: #( 1.0 -1.0 0.0 )
]

{ #category : 'tests - pipeline' }
PVGraphicsTest >> testAPipelineForTheLetterFIsAcceptedOnThisMachineAndCarriesItsPushConstantRange [
	"The whole tree the letter F is drawn through, on whatever device this machine offers: a
	 pass with a depth attachment, the pair's two modules, a vertex layout of three floats and
	 three, a layout declaring the matrix the frame pushes, and the geometry itself in a vertex
	 buffer on the device. The driver rejects a pipeline whose shaders, vertex layout and pass
	 disagree, so a handle here states that they agree, and a buffer the whole float run fits
	 states that the device takes the geometry as the faces lay it out."

	| context pass vertex fragment pipeline letterF buffer |
	context := VkContext offscreenGraphicsContext.
	[
	pass := VkRenderPass
		        createOffscreenColorAndDepthPassDevice: context device
		        format: PVOffscreenTarget colorFormat
		        depthFormat: context physicalDevice depthAttachmentFormat.
	vertex := VkShaderModule
		          fromBytes: PVLetterFShaders vertexShaderBytes
		          device: context device.
	fragment := VkShaderModule
		            fromBytes: PVLetterFShaders fragmentShaderBytes
		            device: context device.
	pipeline := VkGraphicsPipeline
		            createDevice: context device
		            renderPass: pass
		            modules: {
				            vertex.
				            fragment }
		            shaders: PVLetterFShaders.
	letterF := PVLetterF new.
	buffer := VkBuffer
		          on: context device
		          size: letterF vertexBytes size
		          usage: VkBufferUsage vertexBufferBit.
	[
	buffer copyFromByteArray: letterF vertexBytes.
	self deny: pipeline handle getHandle isNull.
	self assert: pipeline layout hasPushConstantRange.
	self
		assert: letterF vertexBytes size
		equals:
		letterF vertexCount * PVLetterF floatsPerVertex
		* PVMat4 bytesPerElement ] ensure: [
		buffer destroy.
		pipeline destroy.
		fragment destroy.
		vertex destroy.
		pass destroy ] ] ensure: [ context destroy ]
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testAPixelInANotchOfTheLetterSeesNoFace [
	| projected |
	projected := self projectedTexturedF.
	PVLetterF notchRectangles do: [ :notch |
		| pixel |
		pixel := projected pixelOf: {
				         notch center x asFloat.
				         notch center y asFloat.
				         0.0 }.
		self assert: (projected hitsAt: pixel) isEmpty.
		self assert: (projected visibleHitAt: pixel testingDepth: true) isNil ]
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testAPixelOfTheLetterSeesTheFaceItWasProjectedFromAtThatTextureCoordinate [
	"A point put on the front of the column lands on a pixel, and the pixel followed back
	 through the inverse of the matrix finds that face again, at a texture coordinate no
	 further from the point's than one pixel spans."

	| projected face uv hit |
	projected := self projectedTexturedF.
	face := PVLetterF new frontFaces first.
	uv := 5.5 / 8 @ (3.5 / 8).
	hit := projected
		       visibleHitAt:
		       (projected pixelOf: (face pointAtTextureCoordinates: uv))
		       testingDepth: true.
	self assert: hit recordingIndex equals: 1.
	self assert: hit face corners equals: face corners.
	self assert: (hit textureCoordinates - uv) r < 0.02.
	self assert: (hit depth between: 0.0 and: 1.0)
]

{ #category : 'tests - scenes' }
PVGraphicsTest >> testAPixelRuleSaysWhereItLooksWhatItExpectsAndWhetherAPixelHoldsIt [
	"A rule is a sampled point, the sentence a reader is shown and the predicate both the suite
	 and the comparison view ask of the pixel found there. It answers all three, and it asks the
	 predicate of the pixel it is given rather than of one it reads itself, so the same rule
	 serves a render that passes and a control that must fail."

	| rule |
	rule := PVPixelRule
		        at: 3 @ 4
		        saying: 'cleared'
		        satisfiedBy: [ :pixel | pixel last = 0 ].
	self assert: rule position equals: 3 @ 4.
	self assert: rule description equals: 'cleared'.
	self assert: (rule holdsFor: #( 10 20 30 0 )).
	self deny: (rule holdsFor: #( 10 20 30 255 ))
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testAPixelUnderAPerspectiveDividesByTheFourthCoordinate [
	"The pixel a point lands in and the ray sent back through that pixel must meet on the same
	 face when the matrix is a perspective, where the fourth coordinate is no longer one."

	| letter projected face |
	letter := PVLetterF new.
	face := letter frontFaces first.
	projected := PVProjectedLetterF
		             letter: letter
		             matrix: (PVMat4
				              perspectiveFieldOfView: Float pi / 3.0
				              aspectRatio: 1.0
				              near: 10.0
				              far: 1000.0)
			             * (PVMat4
					              lookAtFrom: #( 50.0 75.0 -300.0 )
					              to: #( 50.0 75.0 0.0 )
					              up: #( 0.0 -1.0 0.0 ))
		             extent: PVOffscreenLitFScene exampleExtent.
	self
		assert: (projected
				 visibleHitAt: (projected pixelOf: (face pointAtTextureCoordinates: 0.5 @ 0.5))
				 testingDepth: true) face corners
		equals: face corners
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testAPlacementTurnsALetterAboutItsMiddleAndPutsTheMiddleInItsPlace [
	"The middle of the letter lands on the place whatever the turn, and the front, which looks
	 along negative z, looks where the turn sends it."

	| placement middle ahead |
	placement := PVLetterPlacement at: #( 10.0 20.0 30.0 ) turn: Float halfPi.
	middle := placement matrix
		          transformX: PVLetterF new extent x / 2.0
		          y: PVLetterF new extent y / 2.0
		          z: PVLetterF thickness / 2.0.
	#( 10.0 20.0 30.0 ) with: (middle first: 3) do: [ :expected :found |
		self assert: (expected closeTo: found precision: 1.0e-6) ].
	ahead := placement matrix
		         transformX: PVLetterF new extent x / 2.0
		         y: PVLetterF new extent y / 2.0
		         z: PVLetterF thickness / 2.0 - 1.0.
	#( 9.0 20.0 30.0 ) with: (ahead first: 3) do: [ :expected :found |
		self assert: (expected closeTo: found precision: 1.0e-6) ]
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testAProbeNamesThePixelTheLetterAndTheFaceItLooksAt [
	"What a probe says of itself is what the projection answered, and its rows say the same."

	| projected probe hit |
	projected := self projectedLettersAtTurn: 0.0.
	probe := (projected faceProbesTestingDepth: true) first.
	hit := projected visibleHitAt: probe pixel testingDepth: true.
	self assert: probe letterIndex equals: hit key.
	self assert: probe face normal equals: hit value face normal.
	self
		assert: (probe probeRows collect: [ :each | each value ])
		equals: {
				probe pixel printString.
				hit key printString.
				probe face printString }
]

{ #category : 'tests - matrix' }
PVGraphicsTest >> testAProductAppliesItsRightHandFirst [
	"The order is the one the shader reads: in a * b, b maps the point first. A quarter turn
	 about z sends (1,0,0) to (0,1,0), and the translation then moves it, so the product of the
	 translation and the rotation answers the moved, turned point — while the other order turns
	 the moved point and answers something else."

	| turn move |
	turn := PVMat4 rotationZ: Float pi / 2.0.
	move := PVMat4 translationX: 10.0 y: 0.0 z: 0.0.
	self assertMatrix: move * turn maps: #( 1.0 0.0 0.0 ) to: #( 10.0 1.0 0.0 ).
	self assertMatrix: turn * move maps: #( 1.0 0.0 0.0 ) to: #( 0.0 11.0 0.0 )
]

{ #category : 'tests - matrix' }
PVGraphicsTest >> testAQuarterTurnAboutEachAxisSendsAnAxisToTheNextOne [
	"A quarter turn is the one angle whose answer is exact, so each rotation is stated by where
	 it sends a unit vector. The turns are right-handed: about x, y goes to z; about y, z goes
	 to x; about z, x goes to y."

	| quarter |
	quarter := Float pi / 2.0.
	self
		assertMatrix: (PVMat4 rotationX: quarter)
		maps: #( 0.0 1.0 0.0 )
		to: #( 0.0 0.0 1.0 ).
	self
		assertMatrix: (PVMat4 rotationY: quarter)
		maps: #( 0.0 0.0 1.0 )
		to: #( 1.0 0.0 0.0 ).
	self
		assertMatrix: (PVMat4 rotationZ: quarter)
		maps: #( 1.0 0.0 0.0 )
		to: #( 0.0 1.0 0.0 )
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testARunHandsTheSceneTheWatcherItsWindowDeliversTo [
	"Both runs go through the hook, and a scene with nothing to steer ignores it."

	self
		assert: PVWindowSteeredLetterCircleScene newWatcher class
		equals: PVCameraMouseWatcher.
	self assert: PVWindowLetterCircleScene newWatcher class equals: PVWindowCloseWatcher.
	{
		(PVWindowScene class >> #run).
		(PVWindowScene class >> #runBoundedWith:) } do: [ :method |
		self assert: (method sendsSelector: #prepare:backendWindow:watcher:) ]
]

{ #category : 'tests - scenes' }
PVGraphicsTest >> testASceneNamesTheShaderPairItsPipelineIsBuiltFrom [
	"How a scene says what it draws with: its class answers the shader pair, and the shared
	 scene asks for it rather than naming a pair of its own. The pair is where the vertex
	 layout and the pushed byte count are declared, so naming it is all a scene has to do."

	self assert: PVTriangleScene shaders equals: PVGlslTriangleShaders.
	self
		should: [ PVVertexScene shaders ]
		raise: Error
		description: 'The shared scene draws nothing of its own.'
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testASceneWritesItsFrameDataBeforeItRecordsOnThisMachine [
	"The hook runs once for each render and before the draw is recorded; a scene with nothing to
	 write inherits one that does nothing."

	| context |
	context := VkContext offscreenGraphicsContext.
	[
	self
		rendered: PVFrameDataSceneStub
		on: context
		testingDepth: true
		do: [ :scene |
			| before |
			before := scene steps size.
			scene renderOnce.
			self assert: (scene steps allButFirst: before) asArray equals: #( #write #record ) ] ]
		ensure: [ context destroy ]
]

{ #category : 'tests - matrix' }
PVGraphicsTest >> testASingularMatrixHasNoInverse [
	self
		should: [ (PVMat4 elements: (Array new: PVMat4 elementCount withAll: 0.0)) inverse ]
		raise: Error
]

{ #category : 'tests - offscreen' }
PVGraphicsTest >> testASwatchCarriesTheColourOfThePixelItWasReadFromOnTheRangeItNames [
	"The channels a readback answers are bytes, and the swatch says so by naming the range the
	 colour is built on rather than dividing by it. No target is created here, so this holds
	 whether a device is present or not."

	| target swatch |
	target := PVOffscreenTarget basicNew.
	swatch := target swatchFor: #( 255 0 0 255 ).
	self assert: (swatch colorAt: 0 @ 0) equals: Color red.
	swatch := target swatchFor: #( 128 64 32 255 ).
	self
		assert: (swatch colorAt: 0 @ 0)
		equals: (Color r: 128 g: 64 b: 32 range: PVOffscreenTarget channelMaximum).
	self deny:
		((PVOffscreenTarget >> #swatchFor:) literals includes:
			 PVOffscreenTarget channelMaximum)
]

{ #category : 'tests - matrix' }
PVGraphicsTest >> testATranslationMovesAPointAndSitsInTheFourthColumn [
	"The translation is the one matrix whose storage order is easy to get wrong: column-major
	 puts tx, ty and tz in the last four floats, not every fourth float."

	| translation |
	translation := PVMat4 translationX: 10.0 y: 20.0 z: 30.0.
	self
		assert: (translation transformX: 1.0 y: 2.0 z: 3.0)
		equals: #( 11.0 22.0 33.0 1.0 ).
	self
		assert: (translation elements copyFrom: 13 to: 16)
		equals: #( 10.0 20.0 30.0 1.0 )
]

{ #category : 'tests' }
PVGraphicsTest >> testAWindowRunHandsItsBlockTheWatcherThatHearsTheOSClose [
	"The frame loop can only stop on the OS close button if the window it draws into delivers
	 its events to a watcher the loop can ask. A close delivered to the real window must reach
	 that watcher and leave the window valid, so the teardown still finds it to release."

	| answer |
	answer := PVHelloTriangleScene
		          openWindowTitled: PVHelloTriangleScene windowTitle
		          extent: PVHelloTriangleScene exampleExtent
		          during: [ :context :backendWindow :watcher |
			          | window |
			          window := backendWindow osWindow.
			          window deliverEvent: (OSWindowCloseEvent new
					           window: window;
					           yourself).
			          {
				          watcher isCloseRequested.
				          window isValid } ].
	self assert: answer equals: #( true true )
]

{ #category : 'tests - offscreen' }
PVGraphicsTest >> testAnOffscreenTargetWithDepthCarriesADepthViewAndStillReadsItsPixelsBackOnThisMachine [
	"The target the F is drawn into: the same colour image and readback buffer, with a depth
	 image beside them and a pass that declares both. The clear is rendered and read back, so
	 the gate says the two-attachment framebuffer and the two clear values are accepted by this
	 machine's driver and not only by this project's arithmetic."

	| context target pool |
	context := VkContext offscreenGraphicsContext.
	[
	target := PVOffscreenTarget
		          on: context device
		          extent: PVOffscreenTarget exampleExtent
		          depthFormat: context physicalDevice depthAttachmentFormat.
	pool := VkCommandPool
		        on: context device
		        queueFamilyIndex: context computeQueueFamily.
	[
	self assert: target renderPass hasDepthAttachment.
	target
		renderWith: [ :c |  ]
		on: context computeQueue
		pool: pool.
	self assert: target pixels size equals: target byteSize.
	self
		assert: (target pixelAtX: 1 y: 1)
		equals: (VkRenderConfig clearColorBlackOpaque collect: [ :each |
					 (each * PVOffscreenTarget channelMaximum) rounded ]) ]
		ensure: [
			pool destroy.
			target destroy ] ] ensure: [ context destroy ]
]

{ #category : 'tests' }
PVGraphicsTest >> testAnOpenEndedWindowRunDrawsUntilTheOSClose [
	"renderTriangle and turnTheF keep drawing until the reader presses the close button, so
	 the OS close is the only stop: a close during frame three ends the run after three frames,
	 and a close already recorded before the first frame draws none."

	| watcher pressed early |
	watcher := PVWindowCloseWatcher new.
	pressed := PVClosingSceneStub new closeOnFrame: 3 watcher: watcher.
	PVVertexScene renderFramesOf: pressed until: watcher.
	early := PVClosingSceneStub new closeOnFrame: nil watcher: watcher.
	PVVertexScene renderFramesOf: early until: watcher.
	self
		assert: pressed framesDrawn equals: 3;
		assert: early framesDrawn equals: 0
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testAnOrbitNobodyHasTouchedIsTheCameraTheCircleStartsWith [
	| still |
	still := PVLetterCircleDrawing new cameraAtTurn: 0 aspectRatio: 1.
	self
		assert: (PVCameraOrbit new cameraOfAspectRatio: 1) viewProjection pushConstantBytes
		equals: still viewProjection pushConstantBytes
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testAnotherButtonLeavesADragOfTheLeftOneAlone [
	| watcher angle |
	watcher := PVCameraMouseWatcher new.
	watcher handleEvent: (self mouseButton: 1 event: OSMouseButtonPressEvent at: 0 @ 0).
	watcher handleEvent: (self mouseButton: 3 event: OSMouseButtonReleaseEvent at: 0 @ 0).
	angle := watcher orbit angle.
	watcher handleEvent: (OSMouseMoveEvent new position: 10 @ 0).
	self assert: watcher orbit angle > angle
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testAtASteepTurnTheFrontColumnShowsTheMeanOfTheCheckerboardOnThisMachine [
	"Only the small levels of the chain are uniform, so the mean shows only where the GPU built
	 them; a device that cannot blit the format linearly is given one level and skips."

	| context |
	context := VkContext offscreenGraphicsContext.
	[
	self rendered: PVOffscreenSteepTexturedFScene on: context testingDepth: true do: [ :scene |
		scene hasMipChain ifFalse: [
			^ self skip: 'This device cannot build the mip chain by linear blits' ].
		scene pixelRules do: [ :rule |
			self
				assert: (rule holdsFor: (scene pixelAt: rule position))
				description: rule description , ' at ' , rule position printString ] ] ] ensure: [ context destroy ]
]

{ #category : 'tests' }
PVGraphicsTest >> testBothColorPassVariantsBuildOnTheDevice [
	"The window and offscreen render passes now share one body, so this states that both final
	 layouts are accepted by the driver. Without it, a mistake in the extraction would only show
	 when a window opens."

	| context window offscreen |
	context := VkContext offscreenGraphicsContext.
	[
	window := VkRenderPass
		          createColorPassDevice: context device
		          format: PVOffscreenTarget colorFormat.
	offscreen := VkRenderPass
		             createOffscreenColorPassDevice: context device
		             format: PVOffscreenTarget colorFormat.
	self deny: window handle getHandle isNull.
	self deny: offscreen handle getHandle isNull.
	window destroy.
	offscreen destroy ] ensure: [ context destroy ]
]

{ #category : 'tests - render pass' }
PVGraphicsTest >> testBothPassVariantsAreBuiltFromTheSameBuildersOnThisMachine [
	"The window variant and the offscreen variant differ in one field, the layout the
	 attachment leaves the pass in, and are otherwise built from the same four builders. The
	 window variant is never reached headlessly, because a swapchain needs a surface, yet the
	 driver accepts it on any device that can draw: presentSrcKHR is a layout, not a surface.
	 Creating both here is the shape that would break if a builder kept state between calls
	 or freed a structure before the driver had read it, and it is the only place the window
	 variant is exercised at all on this machine."

	| context passes |
	context := VkContext offscreenGraphicsContext.
	[
		passes := {
			          (VkRenderPass
				           createColorPassDevice: context device
				           format: PVOffscreenTarget colorFormat).
			          (VkRenderPass
				           createOffscreenColorPassDevice: context device
				           format: PVOffscreenTarget colorFormat).
			          (VkRenderPass
				           createOffscreenColorPassDevice: context device
				           format: PVOffscreenTarget colorFormat) }.
		[
			passes do: [ :each | self deny: each handle getHandle isNull ].
			self
				assert: (passes collect: [ :each | each handle getHandle asInteger ])
						asSet size
				equals: passes size ] ensure: [ passes do: [ :each | each destroy ] ] ]
		ensure: [ context destroy ]
]

{ #category : 'tests' }
PVGraphicsTest >> testCloseWatcherLetsEveryOtherEventRunItsDefaultAction [
	"Only the close is the frame loop's to handle. A resize, an expose or a key press must still
	 reach the default OSWindow does for it, so the watcher cannot suppress events wholesale."

	| window watcher |
	window := PVRecordingWindowStub new.
	watcher := PVWindowCloseWatcher new.
	watcher handleEvent: (OSWindowResizeEvent new window: window; yourself).
	self assert: window rendererAskCount equals: 1.
	self deny: watcher isCloseRequested
]

{ #category : 'tests' }
PVGraphicsTest >> testCloseWatcherRecordsACloseRequestAndLeavesTheWindowStanding [
	"The OS close button reaches Pharo as an OSWindowCloseEvent whose default action destroys
	 the window. Under a live Vulkan surface that destroy pulls the SDL window out from under the
	 swapchain, so the watcher must record the request for the frame loop and stop the default."

	| window watcher event |
	window := PVRecordingWindowStub new.
	watcher := PVWindowCloseWatcher new.
	event := OSWindowCloseEvent new window: window; yourself.
	self deny: watcher isCloseRequested.
	watcher handleEvent: event.
	self assert: watcher isCloseRequested.
	self assert: window destroyCount equals: 0
]

{ #category : 'tests - letter F' }
PVGraphicsTest >> testDestroyingEitherFSceneLeavesNothingLiveButWhatItDoesNotOwn [
	"Both scenes of the F are reached from ensure: blocks, so destroy has to clear every slot
	 it owns: a slot still holding a handle to a destroyed object is the state that resurfaces
	 as a segfault on the next run. What each scene does not own — the context, the letter, the
	 frame counter, and the offscreen target whose pixels outlive its Vulkan objects — is named
	 by its own class and is the only thing allowed to read live afterwards."

	| scenes |
	PVHelloTriangleScene displayAvailable ifFalse: [
		^ self skip: PVHelloTriangleScene displayUnavailableReason ].
	scenes := OrderedCollection new.
	self renderedColouredFTestingDepth: true do: [ :scene |
		scenes add: scene ].
	scenes add: (self colouredFWindowSceneDo: [ :scene | scene renderFrame ]).
	scenes do: [ :scene |
		scene lifecycleReport do: [ :slot |
			(scene class unownedSlotNames includes: slot key) ifFalse: [
				self
					assert: slot value = scene class releasedLabel
					description: slot key , ' of ' , scene class name ] ] ]
]

{ #category : 'tests' }
PVGraphicsTest >> testDisplayAvailabilityAndItsReasonAgreeOnThisMachine [
	"Whatever this machine offers, exactly one of the two answers holds: a display and no
	 reason, or no display and a reason. The window tests rely on that, because they skip on
	 the predicate and report the reason."

	PVHelloTriangleScene displayAvailable
		ifTrue: [ self assert: PVHelloTriangleScene displayUnavailableReason isNil ]
		ifFalse: [
		self deny: PVHelloTriangleScene displayUnavailableReason isNil ]
]

{ #category : 'tests' }
PVGraphicsTest >> testDisplayAvailabilityFollowsTheDisplayEnvironment [
	"The window tests are skipped where no display exists, so the predicate that decides it is
	 worth stating as a rule rather than trusting on one machine. It is asked of a dictionary
	 so the degenerate cases can be put to it: no variable at all, and a variable that is set
	 but empty, which is what a stripped environment leaves behind."

	self deny: (PVHelloTriangleScene displayAvailableIn: Dictionary new).
	self assert: (PVHelloTriangleScene displayAvailableIn:
			 (Dictionary with: 'DISPLAY' -> ':0')).
	self assert: (PVHelloTriangleScene displayAvailableIn:
			 (Dictionary with: 'WAYLAND_DISPLAY' -> 'wayland-0')).
	self deny: (PVHelloTriangleScene displayAvailableIn:
			 (Dictionary with: 'DISPLAY' -> ''))
]

{ #category : 'tests' }
PVGraphicsTest >> testDisplayUnavailableReasonNamesWhatIsMissing [
	"A skipped test that says nothing is a test that silently stops covering the window path,
	 so the reason names the two variables that were looked at. Where a display does exist
	 there is nothing to report, and the reason is nil."

	| reason |
	reason := PVHelloTriangleScene displayUnavailableReasonIn: Dictionary new.
	self assert: (reason includesSubstring: 'DISPLAY').
	self assert: (reason includesSubstring: 'WAYLAND_DISPLAY').
	self
		assert: (PVHelloTriangleScene displayUnavailableReasonIn:
				 (Dictionary with: 'DISPLAY' -> ':0'))
		equals: nil
]

{ #category : 'tests - driver lifecycle' }
PVGraphicsTest >> testDriverInstallDuringKeepsUiManagerAndDoesNotPrompt [

	| original manager |
	original := OSWindowDriver driverClass.
	manager := UIManager default.
	PVVulkanDriver installDuring: [
		self assert: UIManager default identicalTo: manager ].
	self assert: UIManager default identicalTo: manager.
	self assert: OSWindowDriver driverClass equals: original
]

{ #category : 'tests - driver lifecycle' }
PVGraphicsTest >> testDriverInstallDuringRestoresDriver [

	| original inside |
	original := OSWindowDriver driverClass.
	inside := nil.
	PVVulkanDriver installDuring: [ inside := OSWindowDriver driverClass ].
	self assert: inside equals: PVVulkanDriver.
	self assert: OSWindowDriver driverClass equals: original
]

{ #category : 'tests - driver lifecycle' }
PVGraphicsTest >> testDriverInstallDuringRestoresDriverOnException [
	"The driver must be restored even when the block raises — this is the leak that
	 crashed the image twice: an aborted render loop left PVVulkanDriver installed.
	 entered must be set, otherwise a DNU on installDuring: would satisfy should:raise:."

	| original entered |
	original := OSWindowDriver driverClass.
	entered := false.
	self
		should: [
			PVVulkanDriver installDuring: [
				entered := true.
				Error signal: 'boom' ] ]
		raise: Error.
	self assert: entered.
	self assert: OSWindowDriver driverClass equals: original
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testEachTurningLetterKeepsItsPlaceAndGoesRoundAtItsOwnSpeed [
	"The places are those of the still circle, the turns are not, and no two letters turn alike.
	 Whole speeds bring every letter back when the camera is back, so the run has no jump."

	| drawing still before after moved |
	drawing := PVTurningLetterCircleDrawing new.
	still := PVLetterCircleDrawing new placementsAtTurn: 0.
	before := drawing placementsAtTurn: 0.
	after := drawing placementsAtTurn: 0.1.
	self
		assert: (after collect: [ :each | each place ])
		equals: (still collect: [ :each | each place ]).
	moved := before with: after collect: [ :one :other |
		         (other turn - one turn roundTo: 1.0e-6) ].
	self assert: moved asSet size equals: PVLetterCircleDrawing letterCount.
	self deny: (moved includes: 0.0).
	(drawing placementsAtTurn: Float twoPi) with: before do: [ :round :start |
		round floats with: start floats do: [ :one :other |
			self assert: (one closeTo: other precision: 1.0e-6) ] ]
]

{ #category : 'tests' }
PVGraphicsTest >> testEveryBoundedWindowRunStopsOnTheOSClose [
	"A lifecycle that loops over renderFrame itself would draw its full count whatever the
	 reader pressed. The bounded run is written once, on the window scene, and hands its loop to
	 the method that reads the watcher; every bounded run a scene offers is that one, under the
	 scene's own name, so none can loop on its own."

	self assert: ((PVWindowScene class >> #runBoundedWith:) sendsSelector:
			 #renderFramesOf:atMost:until:).
	{
		PVHelloTriangleScene -> #renderTriangleWith:.
		PVWindowColouredFScene -> #turnTheFWith:.
		PVWindowTexturedFScene -> #turnTheFWith: } do: [ :each |
		self assert:
			((each key class lookupSelector: each value) sendsSelector: #runBoundedWith:) ]
]

{ #category : 'tests - geometry' }
PVGraphicsTest >> testEveryFaceOfTheSolidFPointsAwayFromIt [
	"A face is wound so that its normal points out of the solid. Out is asked for rather than
	 listed: a step from the face's middle along its normal must leave the letter, and a step
	 against it must stay inside, which is what outward means and what a mis-wound face fails."

	| f |
	f := PVLetterF new.
	f faces do: [ :face |
		| middle outward inward |
		middle := self middleOfFace: face.
		outward := self point: middle movedAlong: face normal by: self faceStep.
		inward := self
			          point: middle
			          movedAlong: face normal
			          by: self faceStep negated.
		self
			assert: (self solidF: f holdsPoint: inward)
			description: 'a step behind this face leaves the solid: ' , face printString.
		self
			deny: (self solidF: f holdsPoint: outward)
			description: 'a step in front of this face stays inside: ' , face printString ]
]

{ #category : 'tests - coverage' }
PVGraphicsTest >> testEveryGraphicsClassIsExercisedOnADeviceOrSaysWhyNot [
	"The gap this plan closed was silent: a graphics class could be added, and nothing but a
	 human running the triangle would notice that no test ever put it on a device. Every class
	 tagged Graphics must therefore be reachable from a test that builds a device context, or be
	 named with its reason in graphicsClassNamesWithoutDeviceCoverage.

	 Reachability is static: it says a device test leads to the class through project code, not
	 that every one of its methods ran. That is the fact this test can state honestly, and it is
	 enough to make a new graphics class with no device path fail here."

	| reachable exempt uncovered |
	reachable := self class deviceReachableClasses.
	exempt := (self class graphicsClassNamesWithoutDeviceCoverage collect: [
			           :each | each key ]) asSet.
	uncovered := (self class graphicsClasses
		              reject: [ :each | reachable includes: each ])
		             collect: [ :each | each name ].
	self
		assertCollection: (uncovered reject: [ :each | exempt includes: each ])
		hasSameElements: #(  ).
	self
		assertCollection: (exempt reject: [ :each | uncovered includes: each ])
		hasSameElements: #(  )
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testEveryLetterOfTheCircleShowsTheMiddleOfAFaceAtEveryTurnOfTheGate [
	PVOffscreenLetterCircleScene gateTurns do: [ :angle |
		| probes |
		probes := (self projectedLettersAtTurn: angle) faceProbesTestingDepth: true.
		self
			assert: (probes collect: [ :each | each letterIndex ]) asSet size
			equals: PVLetterCircleDrawing letterCount ]
]

{ #category : 'tests - lit F' }
PVGraphicsTest >> testEveryLitVertexCarriesItsPositionTheNormalOfItsFaceAndItsColour [
	"Nine floats a vertex, in the order the lit pair declares its attributes, face by face."

	| letterF floats width |
	letterF := PVLetterF new.
	floats := letterF litVertexFloats.
	width := PVLetterF litFloatsPerVertex.
	self assert: width equals: PVLitFShaders attributeComponents sum.
	self assert: floats size equals: letterF vertexCount * width.
	self assert: letterF litVertexBytes size equals: PVLetterF litVertexByteCount.
	letterF faces withIndexDo: [ :face :faceIndex |
		face triangleCorners withIndexDo: [ :corner :cornerIndex |
			| start |
			start := (faceIndex - 1 * face vertexCount + cornerIndex - 1) * width.
			self
				assert: (floats copyFrom: start + 1 to: start + width)
				equals: corner asArray , face normal asArray , face colour asArray ] ]
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testEveryProbeLooksAtTheMiddleOfTheFaceItNamesAwayFromItsEdges [
	PVOffscreenLetterCircleScene gateTurns do: [ :angle |
		| projected faces shownAt |
		projected := self projectedLettersAtTurn: angle.
		shownAt := [ :pixel |
			           (projected visibleHitAt: pixel testingDepth: true) ifNotNil: [ :found |
				           { found key. found value recordingIndex } ] ].
		faces := projected faceProbesTestingDepth: true.
		faces do: [ :each |
			| letter |
			letter := projected letters at: each letterIndex.
			self
				assert: (letter pixelOf: (each face pointAtTextureCoordinates: 0.5 @ 0.5))
				equals: each pixel ].
		(projected overlapProbesTestingDepth: true) do: [ :each |
			self deny: (faces anySatisfy: [ :other | other pixel = each pixel ]) ].
		(faces collect: [ :each | each pixel ]) , projected gapProbes do: [ :pixel |
			pixel fourNeighbors do: [ :each |
				self assert: (shownAt value: each) equals: (shownAt value: pixel) ] ].
		projected gapProbes do: [ :pixel | self assert: (shownAt value: pixel) isNil ] ]
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testEveryTexturedVertexCarriesItsPositionAndACornerOfTheWholeTexture [
	"Each face maps to the whole texture, so the six vertices of a face carry the four corners of
	 the unit square, in the order of its two triangles, after the same positions the coloured
	 letter uploads."

	| letter textured coloured firstFace |
	letter := PVLetterF new.
	textured := letter texturedVertexFloats.
	coloured := letter vertexFloats.
	self
		assert: textured size
		equals: letter vertexCount * PVLetterF texturedFloatsPerVertex.
	firstFace := (1 to: 6) collect: [ :vertex |
		             | start |
		             start := vertex - 1 * PVLetterF texturedFloatsPerVertex.
		             self
			             assert: (textured copyFrom: start + 1 to: start + 3)
			             equals:
				             (coloured
					              copyFrom: vertex - 1 * PVLetterF floatsPerVertex + 1
					              to: vertex - 1 * PVLetterF floatsPerVertex + 3).
		             textured copyFrom: start + 4 to: start + 5 ].
	self
		assert: firstFace
		equals: #( #( 0.0 0.0 ) #( 1.0 0.0 ) #( 1.0 1.0 ) #( 0.0 0.0 ) #( 1.0 1.0 ) #( 0.0 1.0 ) )
]

{ #category : 'tests' }
PVGraphicsTest >> testEveryWindowFrameEndsTheRenderPassItBegins [
	"A window frame records its pass and submits it in the same method, so that method must close
	 the pass. Ending a command buffer inside an open pass is invalid Vulkan, and the driver then
	 skips the store and the move to presentSrcKHR: on 22 December the turning F kept the edges of
	 its earlier frames as black vertical stripes. The triangle drew the same picture every frame,
	 which is why it never showed. Every scene that draws a window frame is asked, so a new one is
	 held to the same rule without being named here."

	| framers |
	framers := (PVVertexScene withAllSubclasses select: [ :each |
		            each includesSelector: #renderFrame ]) collect: [ :each |
		           each >> #renderFrame ].
	self deny: framers isEmpty.
	framers do: [ :each |
		self
			assert: (each sendsSelector: #endRenderPass)
			description: each printString , ' leaves its render pass open' ]
]

{ #category : 'tests' }
PVGraphicsTest >> testFragmentShaderBuilds [
	self
		assertValidSpirv: PVHelloTriangleScene new buildFragmentShader
		description: 'PVHelloTriangleScene buildFragmentShader'
]

{ #category : 'tests' }
PVGraphicsTest >> testGlslSceneColoursTheTriangleWithItsOwnWhiteMix [
	"Inside the triangle the two renders do not agree, and must not: the DSL fragment shader
	 mixes white into the interpolated colour, so every channel sits half way between the
	 hand-built value and full brightness. Measured on 11 October 2026 at the centroid of a 32
	 by 32 render: 76, 92, 88 by hand against 165, 173, 171 from the DSL. Asserting the
	 relation rather than equality is what makes this a test of the DSL's arithmetic instead of
	 a test that two shaders happen to be identical."

	self renderedOffscreenTrianglePairDo: [ :handBuilt :fromDsl |
		handBuilt coveredPixelCoordinates do: [ :coordinate |
			| expected measured |
			expected := handBuilt pixelAt: coordinate.
			measured := fromDsl pixelAt: coordinate.
			1 to: 3 do: [ :channel |
				self assert: (PVGlslOffscreenTriangleScene
						 channel: (measured at: channel)
						 matchesMixOf: (expected at: channel)) ] ] ]
]

{ #category : 'tests' }
PVGraphicsTest >> testGlslSceneCoversTheSamePixelsAsTheHandBuiltShaders [
	"The DSL's vertex shader computes the clip position the same way the hand-built one does,
	 so the two renders must cover exactly the same pixels. This is the geometric half of the
	 comparison, and it is what turns the DSL claim from emitting SPIR-V the validator accepts
	 into rasterising the same triangle."

	self renderedOffscreenTrianglePairDo: [ :handBuilt :fromDsl |
		self
			assert: fromDsl coveredPixelCoordinates
			equals: handBuilt coveredPixelCoordinates ]
]

{ #category : 'tests' }
PVGraphicsTest >> testGlslSceneFragmentShaderBuilds [
	self
		assertValidSpirv: PVGlslTriangleScene new buildFragmentShader
		description: 'PVGlslTriangleScene buildFragmentShader'
]

{ #category : 'tests' }
PVGraphicsTest >> testGlslSceneVertexShaderBuilds [
	self
		assertValidSpirv: PVGlslTriangleScene new buildVertexShader
		description: 'PVGlslTriangleScene buildVertexShader'
]

{ #category : 'tests' }
PVGraphicsTest >> testGlslWhiteMixFactorIsTheOneItsShaderSourceUses [
	"The pixel comparison needs the factor the DSL fragment shader mixes white with, and a
	 constant restating it would make the comparison lie the moment the shader source changed.
	 This test ties the constant to the literal in the method the shader is compiled from."

	self assert: ((PVKernelExamples >> #glslTriFragment:) literals includes:
			 PVGlslTriangleShaders whiteMixFactor)
]

{ #category : 'tests' }
PVGraphicsTest >> testGraphicsSubmitBatchCarriesSemaphoresAndAFenceOnThisMachine [
	"The driver leg of the submit unit: two real batches on a graphics queue, the first
	 signalling a semaphore and the second waiting on it, signalling a second semaphore and
	 taking a fence. The window path's batch is the one with semaphores on both sides, and no
	 test could reach it before, because acquiring a swapchain image is what signals its wait
	 semaphore; a batch that signals first lets the same structures be submitted headlessly.
	 The driver reads all three structures as it validates the batch, so a count beside the
	 wrong pointer, a stage mask at the wrong offset or a semaphore handle in the wrong word
	 fails here. Waiting on the fence is the proof the second batch ran at all."

	| context pool waitSemaphore signalSemaphore fence |
	context := VkContext offscreenGraphicsContext.
	[
	pool := context device createCommandPool: context computeQueueFamily.
	[
	waitSemaphore := VkSemaphoreWrapper createDevice: context device.
	signalSemaphore := VkSemaphoreWrapper createDevice: context device.
	fence := VkFenceWrapper createDevice: context device.
	[
	| first second |
	first := pool allocateBuffer.
	second := pool allocateBuffer.
	first begin.
	first end.
	second begin.
	second end.
	self
		submitSignalling: first
		semaphore: waitSemaphore
		on: context computeQueue.
	context computeQueue
		submitGraphics: second
		waitSemaphore: waitSemaphore
		signalSemaphore: signalSemaphore
		fence: fence.
	fence waitTimeout: self class fenceWaitNanoseconds.
	context computeQueue waitIdle.
	self assert: (fence fenceRows at: #live) ] ensure: [
		fence destroy.
		signalSemaphore destroy.
		waitSemaphore destroy ] ] ensure: [ pool destroy ] ] ensure: [
		context destroy ]
]

{ #category : 'tests - lifecycle report' }
PVGraphicsTest >> testInspectorLifecycleViewReportsEverySlotWithoutMutating [

	| scene view |
	scene := PVHelloTriangleScene new.
	scene instVarNamed: 'ctx' put: PVRecordingContextStub new.
	view := scene inspectorLifecycle: SpPresenter new.
	self assert: view items size equals: PVHelloTriangleScene allInstVarNames size.
	self
		assert: (scene instVarNamed: 'ctx') notNil
		description: 'building the view must not touch the inspected scene'.
	self assert: (scene instVarNamed: 'ctx') waitIdleCount equals: 0
]

{ #category : 'tests' }
PVGraphicsTest >> testInterruptedFrameStrandsNothing [
	"The 9 October crash: a raise in the middle of the render loop skipped the teardown, left a
	 live VkInstance and an SDL window registered with a swapped-out driver, and the next run
	 segfaulted. Only the stub covers that today. Here the raise happens against a real window:
	 afterwards the OSWindow driver must be the one that was installed before, and every owned
	 slot of the scene must be released."

	| driverBefore scene raised |
	PVHelloTriangleScene displayAvailable ifFalse: [
		^ self skip: PVHelloTriangleScene displayUnavailableReason ].
	driverBefore := OSWindowDriver driverClass.
	raised := false.
	scene := nil.
	[
	self windowSceneDo: [ :each :backendWindow |
		scene := each.
		each renderFrame.
		Error signal: 'interrupted mid-loop' ] ]
		on: Error
		do: [ :error | raised := error messageText = 'interrupted mid-loop' ].
	self assert: raised.
	self assert: OSWindowDriver driverClass equals: driverBefore.
	scene lifecycleReport do: [ :slot |
		(PVHelloTriangleScene unownedSlotNames includes: slot key) ifFalse: [
			self
				assert: slot value
				equals: PVHelloTriangleScene releasedLabel ] ]
]

{ #category : 'tests - lifecycle report' }
PVGraphicsTest >> testLifecycleReportTracksReleasedSlots [

	| scene before after |
	scene := PVHelloTriangleScene new.
	before := scene lifecycleReport.
	self assert: before size equals: PVHelloTriangleScene allInstVarNames size.
	self
		assert: (before allSatisfy: [ :each |
				 each value = PVHelloTriangleScene releasedLabel ])
		description: 'a fresh scene owns nothing yet'.
	scene instVarNamed: 'ctx' put: PVRecordingContextStub new.
	after := scene lifecycleReport.
	self
		assert: (after detect: [ :each | each key = #ctx ]) value
		equals: PVHelloTriangleScene liveLabel
]

{ #category : 'tests - pipeline' }
PVGraphicsTest >> testNoPairDeclaresInstanceAttributesUnlessItSaysSo [
	{ PVGlslTriangleShaders. PVLetterFShaders. PVTexturedFShaders. PVLitFShaders } do: [ :pair |
		self assert: pair instanceComponents isEmpty.
		self
			assert: (VkGraphicsPipeline vertexBindingDescriptionsForShaders: pair) size
			equals: 1 ]
]

{ #category : 'tests - geometry' }
PVGraphicsTest >> testNoTwoFacesOfTheSolidFShareAColour [
	"A probe in the offscreen gate says which face it hit by its colour, so the sixteen must
	 differ. The channels are read from the faces, which hold them as the shader does."

	| colours |
	colours := PVLetterF new faces collect: [ :each | each colour ].
	self assert: colours asSet size equals: colours size.
	self
		assert: (colours allSatisfy: [ :each |
				 each allSatisfy: [ :channel | channel between: 0.0 and: 1.0 ] ])
		description: 'a channel is outside 0 to 1: ' , colours printString
]

{ #category : 'tests' }
PVGraphicsTest >> testOffscreenTargetClearColourReachesEveryChannelSeparately [
	"The driver leg of the declared begin info and its clear values: four channels given four
	 different values must come back in that order. A clear value written at the wrong stride,
	 or a channel written to its neighbour's word, reads back plausibly when the colour is black
	 or a single channel and wrongly here. The swatch is not involved, so only the driver's own
	 rounding of a float to a byte is allowed."

	self offscreenTargetExtent: 2 @ 2 do: [ :target :queue :pool |
		| pixel |
		target clearColor: #( 0.0 0.25 0.5 1.0 ).
		target renderWith: [ :c |  ] on: queue pool: pool.
		pixel := target pixelAtX: 1 y: 1.
		#( 0 64 128 255 ) withIndexDo: [ :expected :channel |
			self assert: ((pixel at: channel) - expected) abs <= 1 ] ]
]

{ #category : 'tests' }
PVGraphicsTest >> testOffscreenTargetDefaultsToTheClearTheWindowPathUses [
	"A target told nothing must behave like the window path, which is the only thing that keeps
	 the extracted clear colour honest: the delegating three-keyword method is what the scene
	 still calls."

	self offscreenTargetExtent: 2 @ 2 do: [ :target :queue :pool |
		target renderWith: [ :c |  ] on: queue pool: pool.
		self
			assert: target clearColor
			equals: VkRenderConfig clearColorBlackOpaque.
		self assert: (target pixelAtX: 0 y: 0) equals: #( 0 0 0 255 ) ]
]

{ #category : 'tests' }
PVGraphicsTest >> testOffscreenTargetDestroyIsIdempotent [
	"The helper destroys the target as well, so a target that cannot be destroyed twice would
	 fail every other target test too; this one states the rule on its own."

	self offscreenTargetExtent: 4 @ 4 do: [ :target :queue :pool |
		target renderWith: [ :c |  ] on: queue pool: pool.
		target destroy.
		target destroy.
		self assert: target pixels size equals: 4 * 4 * PVOffscreenTarget bytesPerPixel ]
]

{ #category : 'tests' }
PVGraphicsTest >> testOffscreenTargetOfANonSquareExtentReadsBackEveryPixel [
	"The driver leg of the declared copy region: a three by two target reads back six pixels and
	 every one of them carries the clear colour. A width and a height swapped in the region —
	 the one layout mistake a square target cannot show — leaves the last column unwritten or
	 fails the copy outright."

	self offscreenTargetExtent: 3 @ 2 do: [ :target :queue :pool |
		target clearColor: #( 0.0 1.0 0.0 1.0 ).
		target renderWith: [ :c |  ] on: queue pool: pool.
		self
			assert: target pixels size
			equals: 3 * 2 * PVOffscreenTarget bytesPerPixel.
		0 to: 1 do: [ :y |
			0 to: 2 do: [ :x |
				self
					assert: (target pixelAtX: x y: y)
					equals: #( 0 255 0 255 ) ] ] ]
]

{ #category : 'tests' }
PVGraphicsTest >> testOffscreenTargetOfOnePixelReadsBack [
	"One pixel catches a row pitch assumed from the width and a copy region built from the
	 wrong extent: both read plausible bytes at 8 by 8 and nothing at all here."

	self offscreenTargetExtent: 1 @ 1 do: [ :target :queue :pool |
		target clearColor: #( 1.0 0.0 0.0 1.0 ).
		target renderWith: [ :c |  ] on: queue pool: pool.
		self assert: target pixels size equals: 4.
		self assert: (target pixelAtX: 0 y: 0) equals: #( 255 0 0 255 ) ]
]

{ #category : 'tests' }
PVGraphicsTest >> testOffscreenTargetPixelOutsideTheExtentIsRefused [
	"Reading one past the last column must raise, not answer the first pixel of the next row,
	 which is what the index arithmetic alone would do."

	self offscreenTargetExtent: 2 @ 2 do: [ :target :queue :pool |
		target renderWith: [ :c |  ] on: queue pool: pool.
		self should: [ target pixelAtX: 2 y: 0 ] raise: Error.
		self should: [ target pixelAtX: 0 y: 2 ] raise: Error.
		self should: [ target pixelAtX: -1 y: 0 ] raise: Error.
		self assert: (target pixelAtX: 1 y: 1) size equals: 4 ]
]

{ #category : 'tests' }
PVGraphicsTest >> testOffscreenTargetPixelRowsAgreeWithTheReadbackAndChangeNothing [
	"What the Pixels tab shows must be what the readback holds: every sampled coordinate lies
	 inside the extent, its swatch carries the channels the bytes carry, and looking changes
	 neither the bytes nor the clear colour. The swatch goes through a Form, so a channel is
	 allowed one step of rounding."

	self offscreenTargetExtent: 4 @ 4 do: [ :target :queue :pool |
		| before clear |
		clear := #( 0.25 0.5 0.75 1.0 ).
		target clearColor: clear.
		target renderWith: [ :c |  ] on: queue pool: pool.
		before := target pixels copy.
		self deny: target pixelProbeCoordinates isEmpty.
		target pixelProbeCoordinates do: [ :point |
			| pixel colour |
			self assert: (point x between: 0 and: target extent x - 1).
			self assert: (point y between: 0 and: target extent y - 1).
			pixel := target pixelAtX: point x y: point y.
			colour := (target swatchFor: pixel) colorAt: 0 @ 0.
			{
				(colour red -> (pixel at: 1)).
				(colour green -> (pixel at: 2)).
				(colour blue -> (pixel at: 3)) } do: [ :pair |
				self assert: ((pair key * 255) rounded - pair value) abs <= 1 ] ].
		self assert: target pixels equals: before.
		self assert: target clearColor equals: clear ]
]

{ #category : 'tests' }
PVGraphicsTest >> testOffscreenTriangleCentroidMixesAllThreeVertexColours [
	"The barycentric coordinates of the centroid are a third each, so the interpolated colour
	 there carries all three vertex colours and none of them dominates. Measured on 11 October
	 2026: pixel 16@18 of a 32 by 32 render reads 76, 92, 88. A centroid showing one pure
	 colour means the fragment shader dropped the interpolated input."

	self renderedOffscreenTriangleDo: [ :scene |
		self assert: (PVOffscreenTriangleScene isEvenlyMixed: scene centroidPixel) ]
]

{ #category : 'tests' }
PVGraphicsTest >> testOffscreenTriangleCoversTheCentroid [
	"The centroid of the three vertices is inside the triangle by definition, so the pixel
	 there must not be the clear colour. This is the assertion that fails when nothing is
	 drawn at all, which is the failure a human eye catches first and no other test caught."

	self renderedOffscreenTriangleDo: [ :scene |
		self deny: (PVOffscreenTriangleScene isCleared: scene centroidPixel) ]
]

{ #category : 'tests' }
PVGraphicsTest >> testOffscreenTriangleIsBlueNearItsBlueVertex [
	"Vertex 3 carries blue and is the apex, at the top of the picture because its y is
	 negative. Measured on 11 October 2026: pixel 16@10 of a 32 by 32 render reads 12, 28,
	 215. Together with the red and green tests this fixes the whole orientation of the
	 picture, which until now only a human looking at the window could confirm."

	self renderedOffscreenTriangleDo: [ :scene |
		self
			assert: (PVOffscreenTriangleScene dominantChannelOfColour:
					 (scene vertexColourAt: 3))
			equals: #blue.
		self assert: (scene dominantChannelNearVertex: 3) equals: #blue ]
]

{ #category : 'tests' }
PVGraphicsTest >> testOffscreenTriangleIsGreenNearItsGreenVertex [
	"Vertex 2 carries green and sits at the bottom right of the triangle. Measured on 11
	 October 2026: pixel 22@22 of a 32 by 32 render reads 12, 219, 24. Swapping two vertex
	 positions, or flipping the y axis, moves green somewhere else and this test fails."

	self renderedOffscreenTriangleDo: [ :scene |
		self
			assert: (PVOffscreenTriangleScene dominantChannelOfColour:
					 (scene vertexColourAt: 2))
			equals: #green.
		self assert: (scene dominantChannelNearVertex: 2) equals: #green ]
]

{ #category : 'tests' }
PVGraphicsTest >> testOffscreenTriangleIsOpaqueEverywhere [
	"Every pixel of the render, inside the triangle and outside it, has full alpha: the clear
	 colour sets it and the fragment shader writes it. A pixel with alpha 0 would be invisible
	 once composited, and nothing else here would notice, because the colour channels would
	 still read correctly."

	self renderedOffscreenTriangleDo: [ :scene |
		self assert: scene nonOpaquePixelCoordinates isEmpty ]
]

{ #category : 'tests' }
PVGraphicsTest >> testOffscreenTriangleIsRedNearItsRedVertex [
	"Vertex 1 carries red. In Vulkan clip space y points down, so a y of 0.5 is the bottom of
	 the picture and this vertex lands in the bottom left corner of the triangle. Measured on
	 11 October 2026: pixel 10@22 of a 32 by 32 render reads 203, 28, 24. Both halves of the
	 claim are asserted, so the test pins the winding and the y direction rather than assuming
	 them: the vertex data is asked which colour vertex 1 carries, and the render is asked
	 which colour arrived near it."

	self renderedOffscreenTriangleDo: [ :scene |
		self
			assert: (PVOffscreenTriangleScene dominantChannelOfColour:
					 (scene vertexColourAt: 1))
			equals: #red.
		self assert: (scene dominantChannelNearVertex: 1) equals: #red ]
]

{ #category : 'tests' }
PVGraphicsTest >> testOffscreenTriangleLeavesTheCornersCleared [
	"The triangle spans half the clip volume, so no corner of the picture is inside it. A
	 corner that is not the clear colour means the draw covered the whole target, which is how
	 a broken vertex buffer or a missing viewport looks."

	self renderedOffscreenTriangleDo: [ :scene |
		scene cornerPixels do: [ :pixel |
			self assert: (PVOffscreenTriangleScene isCleared: pixel) ] ]
]

{ #category : 'tests - scenes' }
PVGraphicsTest >> testOffscreenTrianglePixelRulesAllPassAndChangeNothing [
	"The comparison view's verdict column asks these same rules, so a rule that failed on a
	 correct render would show a red picture in the inspector where the suite is green. Reading
	 the rules must also leave the pixels alone: a view that re-mapped the buffer would be a
	 view that changes what it inspects."

	self renderedOffscreenTriangleDo: [ :scene |
		| before |
		before := scene target pixels copy.
		self deny: scene pixelRules isEmpty.
		scene pixelRules do: [ :rule |
			self assert: (rule holdsFor: (scene pixelAt: rule position)) ].
		self assert: scene target pixels equals: before ]
]

{ #category : 'tests - scenes' }
PVGraphicsTest >> testOffscreenTriangleRulesHoldOnANonSquareTarget [
	"Every pixel rule of the render holds on a target twice as wide as it is high. The viewport
	 and the scissor are the two structures whose width and height a square target cannot tell
	 apart: swap them and the triangle is drawn into half the picture and clipped out of the
	 other half, so the corners stop being cleared or the probe near a vertex stops carrying
	 that vertex's colour. The rules are asked of the scene rather than restated, so this test
	 says the same thing on a non-square target that the square tests say on theirs."

	self
		renderedOffscreenTriangleOfExtent:
		PVOffscreenTriangleScene exampleExtent x
		@ (PVOffscreenTriangleScene exampleExtent y // 2)
		do: [ :scene |
			self deny: scene pixelRules isEmpty.
			scene pixelRules do: [ :rule |
				self
					assert: (rule holdsFor: (scene pixelAt: rule position))
					description:
						rule description , ' failed at ' , rule position printString ] ]
]

{ #category : 'tests' }
PVGraphicsTest >> testOneRequestServesSeveralFramebuffersOnThisMachine [
	"The window path builds one framebuffer per swapchain image, in a loop over the same
	 builder, and no machine without a window can run that loop: a swapchain needs a surface.
	 This leg runs the loop headlessly over one view and one offscreen pass instead, which is
	 the shape that would break if the builder kept state between calls, or freed the
	 attachment run or the request before the driver had read it. Each framebuffer is destroyed
	 here, because none of them is held by a target."

	| context image pass framebuffers |
	context := VkContext offscreenGraphicsContext.
	[
		image := VkImage
			         on: context device
			         format: PVOffscreenTarget colorFormat
			         extent: VkImage exampleExtent
			         usage: VkImageUsage colorAttachmentBit.
		image createView.
		pass := VkRenderPass
			        createOffscreenColorPassDevice: context device
			        format: PVOffscreenTarget colorFormat.
		[
			framebuffers := (1 to: 3) collect: [ :each |
				                VkFramebuffer
					                on: context device
					                renderPass: pass
					                imageView: image view
					                extent: VkImage exampleExtent ].
			[
				framebuffers do: [ :each |
					self deny: each handle getHandle isNull ].
				self
					assert: (framebuffers collect: [ :each |
							 each handle getHandle asInteger ]) asSet size
					equals: framebuffers size ] ensure: [
				framebuffers do: [ :each | each destroy ] ] ] ensure: [
			pass destroy.
			image destroy ] ] ensure: [ context destroy ]
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testOnlyAMoveWithTheLeftButtonDownTurnsTheCamera [
	"The events are built in memory and handed over the way OSWindow does; no window is open."

	| watcher angle turned |
	watcher := PVCameraMouseWatcher new.
	angle := watcher orbit angle.
	watcher handleEvent: (OSMouseMoveEvent new position: 100 @ 100).
	self assert: watcher orbit angle equals: angle.
	watcher handleEvent: (self mouseButton: 3 event: OSMouseButtonPressEvent at: 100 @ 100).
	watcher handleEvent: (OSMouseMoveEvent new position: 160 @ 100).
	self assert: watcher orbit angle equals: angle.
	watcher handleEvent: (self mouseButton: 1 event: OSMouseButtonPressEvent at: 160 @ 100).
	watcher handleEvent: (OSMouseMoveEvent new position: 180 @ 100).
	watcher handleEvent: (OSMouseMoveEvent new position: 200 @ 100).
	turned := PVCameraOrbit new dragBy: 40 @ 0; yourself.
	self assert: (watcher orbit angle closeTo: turned angle precision: 1.0e-9).
	watcher handleEvent: (self mouseButton: 1 event: OSMouseButtonReleaseEvent at: 200 @ 100).
	watcher handleEvent: (OSMouseMoveEvent new position: 400 @ 300).
	self assert: (watcher orbit angle closeTo: turned angle precision: 1.0e-9)
]

{ #category : 'tests - driver lifecycle' }
PVGraphicsTest >> testPrepareReleasesSceneWhenInitialisationFails [

	| raised |
	PVFailingTriangleSceneStub resetDestroyCount.
	raised := false.
	[ PVFailingTriangleSceneStub prepare: nil backendWindow: nil ]
		on: Error
		do: [ :e | raised := true ].
	self assert: raised.
	self assert: PVFailingTriangleSceneStub destroyCount equals: 1
]

{ #category : 'tests' }
PVGraphicsTest >> testPresentRequestForARealSwapchainCarriesItsHandleAndIndex [
	"What only a real swapchain can exercise: the request a present is built from carries the
	 swapchain's own handle and the index of an image it actually holds. The runs are read
	 back through the pointers the request holds, which is what proves the driver would find
	 the handle this project meant to give it, and the request and its runs go back together."

	PVHelloTriangleScene displayAvailable ifFalse: [
		^ self skip: PVHelloTriangleScene displayUnavailableReason ].
	self windowSceneDo: [ :scene :backendWindow |
		| swapchain imageIndex info rows |
		swapchain := scene swapchain.
		imageIndex := swapchain imageCount - 1.
		info := VkSwapchain
			        presentInfoForSwapchain: swapchain handle
			        imageIndex: imageIndex
			        waitSemaphore: ExternalAddress null.
		rows := [
		        self
			        assert: (info pSwapchains getHandle pointerAt: 1)
			        equals: swapchain handle getHandle.
		        self
			        assert: (info pImageIndices getHandle unsignedLongAt: 1)
			        equals: imageIndex.
		        info presentRows ] ensure: [
			        VkSwapchain freePresentInfo: info ].
		self assert: (rows at: #swapchainGiven).
		self assert: (rows at: #imageIndexGiven).
		self deny: (rows at: #resultsRequested) ]
]

{ #category : 'tests' }
PVGraphicsTest >> testRenderFrameCyclesThroughTheSwapchainImages [
	"Phase 6 claimed stable frames; this asserts it. Rendering more frames than the swapchain
	 has images must acquire every image at least once, which is what says the acquire, submit
	 and present cycle really is a cycle and not one image presented over and over. A fence or
	 semaphore left unsignalled shows up here as a hang or as a repeated index."

	PVHelloTriangleScene displayAvailable ifFalse: [
		^ self skip: PVHelloTriangleScene displayUnavailableReason ].
	self windowSceneDo: [ :scene :backendWindow |
		| acquired |
		acquired := Set new.
		1 to: scene swapchain imageCount * 2 + 1 do: [ :frame |
			acquired add: scene renderFrame ].
		self
			assert: acquired size
			equals: scene swapchain imageCount ]
]

{ #category : 'tests' }
PVGraphicsTest >> testRenderPassClearsToTheColourItWasGiven [
	"The clear colour the render pass is given must reach the pixels, which is what makes a
	 readback proof that the GPU wrote them. Unorm rounding is driver-defined, so each channel
	 may sit one step either side of (value * 255) rounded."

	| clear expected |
	clear := #( 0.25 0.5 0.75 1.0 ).
	expected := clear collect: [ :each | (each * 255) rounded ].
	self offscreenTargetExtent: 8 @ 8 do: [ :target :queue :pool |
		target clearColor: clear.
		target renderWith: [ :c |  ] on: queue pool: pool.
		{
			(0 @ 0).
			(7 @ 0).
			(0 @ 7).
			(7 @ 7).
			(3 @ 4) } do: [ :point |
			| pixel |
			pixel := target pixelAtX: point x y: point y.
			1 to: 4 do: [ :i |
			self assert: ((pixel at: i) - (expected at: i)) abs <= 1 ] ] ]
]

{ #category : 'tests' }
PVGraphicsTest >> testRequiredInstanceExtensionsRaisesWhenTheCountCallRefuses [
	"SDL_Vulkan_GetInstanceExtensions answers a boolean, so a refusal has to be read as false.
	 It was read as zero, which a boolean never equals, and the window went on to read a count
	 SDL never wrote."

	| window raised |
	window := PVRefusingVulkanWindowStub new refusedCall: #count.
	raised := [
	          window requiredInstanceExtensions.
	          nil ]
		          on: Error
		          do: [ :failure | failure messageText ].
	self
		assert: raised
		equals: 'SDL_Vulkan_GetInstanceExtensions (count) failed'.
	self assert: window callCount equals: 1
]

{ #category : 'tests' }
PVGraphicsTest >> testRequiredInstanceExtensionsRaisesWhenTheNamesCallRefuses [
	"The second call answers a boolean too: a window that was told how many extensions there are
	 and then refused the names must raise rather than read the pointers SDL never wrote."

	| window raised |
	window := PVRefusingVulkanWindowStub new refusedCall: #names.
	raised := [
	          window requiredInstanceExtensions.
	          nil ]
		          on: Error
		          do: [ :failure | failure messageText ].
	self
		assert: raised
		equals: 'SDL_Vulkan_GetInstanceExtensions (names) failed'.
	self assert: window callCount equals: 2
]

{ #category : 'tests - driver lifecycle' }
PVGraphicsTest >> testSceneDestroyIsIdempotent [
	"destroy runs from an ensure: block, so it may be reached twice, or on a scene
	 that never got prepared. Neither may raise."

	| scene |
	scene := PVHelloTriangleScene new.
	scene destroy.
	scene destroy.
	self assert: (scene instVarNamed: 'surface') isNil.
	self assert: (scene instVarNamed: 'swapchain') isNil
]

{ #category : 'tests' }
PVGraphicsTest >> testSceneDestroyReleasesEverySlotOnARealDevice [
	"The same claim PVRecordingContextStub covers, against a device and a surface instead. The
	 stub cannot catch a slot that only the window path fills, so this asks the scene after
	 teardown: every owned slot released, and only the context still held, because the scene
	 does not own it."

	| scene report |
	PVHelloTriangleScene displayAvailable ifFalse: [
		^ self skip: PVHelloTriangleScene displayUnavailableReason ].
	scene := self windowSceneDo: [ :each :backendWindow |
		         self
			         assert: (each lifecycleReport allSatisfy: [ :slot |
					          slot value = PVHelloTriangleScene liveLabel ])
			         description: 'a prepared scene holds every slot' ].
	report := scene lifecycleReport.
	self
		assert: report size
		equals: PVHelloTriangleScene allInstVarNames size.
	report do: [ :slot |
		self
			assert: slot value
			equals: ((PVHelloTriangleScene unownedSlotNames includes: slot key)
					 ifTrue: [ PVHelloTriangleScene liveLabel ]
					 ifFalse: [ PVHelloTriangleScene releasedLabel ]) ]
]

{ #category : 'tests - driver lifecycle' }
PVGraphicsTest >> testSceneDestroyWaitsForGpu [
	"destroy must wait for the GPU itself. Relying on the caller to send
	 waitIdle first means an aborted render loop destroys fences, semaphores
	 and a pipeline that the GPU is still reading."

	| scene stub |
	scene := PVHelloTriangleScene new.
	stub := PVRecordingContextStub new.
	scene instVarNamed: 'ctx' put: stub.
	scene destroy.
	self assert: stub waitIdleCount equals: 1
]

{ #category : 'tests - pipeline' }
PVGraphicsTest >> testShaderStagesForRealModulesCarryTheirOwnHandles [
	"The stages of a real pipeline on this machine: each one names the module its code was
	 created from, and the two handles differ. A builder that wrote both elements over the same
	 bytes, or that stamped one module into both stages, would draw with the vertex shader twice
	 and the error would only show as a blank frame."

	| context vertex fragment |
	context := VkContext offscreenGraphicsContext.
	[
		vertex := VkShaderModule
			          fromBytes: PVTriangleScene new buildVertexShader
			          device: context device.
		fragment := VkShaderModule
			            fromBytes: PVTriangleScene new buildFragmentShader
			            device: context device.
		[
			| stages read |
			stages := VkGraphicsPipeline
				          shaderStagesForVertexModule: vertex handle
				          fragmentModule: fragment handle.
			read := [
			        stages collect: [ :each |
				        each stageRows
					        at: #moduleAddress
					        put: each module getHandle asInteger;
					        yourself ] ] ensure: [
				        VkGraphicsPipeline freeShaderStages: stages ].
			read do: [ :each |
				self assert: (each at: #moduleGiven).
				self
					assert: (each at: #entryPoint)
					equals: VkShaderModule defaultEntryPoint ].
			self
				assert: (read first at: #moduleAddress)
				equals: vertex handle getHandle asInteger.
			self
				assert: (read second at: #moduleAddress)
				equals: fragment handle getHandle asInteger.
			self
				deny: (read first at: #moduleAddress)
				equals: (read second at: #moduleAddress).
			self
				assert: (read first at: #stageName)
				equals: (VkShaderStage nameForFlags: VkShaderStage vertexBit).
			self
				assert: (read second at: #stageName)
				equals: (VkShaderStage nameForFlags: VkShaderStage fragmentBit) ]
			ensure: [
				fragment destroy.
				vertex destroy ] ] ensure: [ context destroy ]
]

{ #category : 'tests - window' }
PVGraphicsTest >> testSurfaceReportsWhatItAllowsAndWhatItOffersOnThisMachine [
	"What only a real surface can exercise: the two structures the driver fills. The report
	 must survive the block it was written into being freed, which is what asking twice and
	 comparing proves. The format the swapchain was created with must be one the surface
	 actually offered, and the extent it was created with must lie inside the extents the
	 surface accepts, or the driver would have refused the swapchain."

	PVHelloTriangleScene displayAvailable ifFalse: [
		^ self skip: PVHelloTriangleScene displayUnavailableReason ].
	self windowSceneDo: [ :scene :backendWindow |
		| capabilities formats chosen |
		capabilities := scene surface capabilities.
		self assert: capabilities surfaceRows equals: scene surface capabilities surfaceRows.
		self assert: capabilities minImageCount >= 1.
		formats := scene surface formats.
		self denyEmpty: formats.
		chosen := scene surface preferredFormat.
		self assert: (formats anySatisfy: [ :each |
					 each format = chosen format and: [
						 each colorSpace = chosen colorSpace ] ]).
		self assert: scene swapchain format equals: chosen format.
		self assert: scene swapchain imageCount
			>= (VkSwapchain imageCountFor: capabilities).
		self
			assert: scene swapchain extent x >= capabilities minImageExtent width;
			assert: scene swapchain extent x <= capabilities maxImageExtent width;
			assert: scene swapchain extent y >= capabilities minImageExtent height;
			assert: scene swapchain extent y <= capabilities maxImageExtent height ]
]

{ #category : 'tests' }
PVGraphicsTest >> testSwapchainHasAnImageViewForEveryImage [
	"What only a surface can exercise: the swapchain the driver actually gave us. Presentation
	 needs at least two images to alternate between, every image needs a view for its
	 framebuffer, and the extent must be the one the window drawable reported, not the size
	 asked for. This says nothing about what appears on screen; the pixels are proven offscreen
	 in the triangle tests."

	PVHelloTriangleScene displayAvailable ifFalse: [
		^ self skip: PVHelloTriangleScene displayUnavailableReason ].
	self windowSceneDo: [ :scene :backendWindow |
		| swapchain |
		swapchain := scene swapchain.
		self assert: swapchain imageCount >= 2.
		self assert: swapchain imageViews size equals: swapchain imageCount.
		self
			assert: swapchain extent
			equals: backendWindow vulkanDrawableExtent ]
]

{ #category : 'tests' }
PVGraphicsTest >> testSwapchainRequestForARealSurfaceCarriesWhatTheSurfaceReported [
	"What only a real surface can exercise: the request built from a driver report. The
	 request must carry the surface's own transform and one of the pairs it offered, ask for
	 an image count the surface allows, and name an extent inside the ones it accepts — the
	 same request the live swapchain was created from, which is why its format is compared
	 with the one the swapchain reports."

	PVHelloTriangleScene displayAvailable ifFalse: [
		^ self skip: PVHelloTriangleScene displayUnavailableReason ].
	self windowSceneDo: [ :scene :backendWindow |
		| capabilities chosen info rows |
		capabilities := scene surface capabilities.
		chosen := scene surface preferredFormat.
		info := VkSwapchain
			        createInfoForSurface: scene surface handle
			        format: chosen
			        capabilities: capabilities
			        extent: scene swapchain extent.
		rows := [
		        self assert: info surface isNull not.
		        self assert: info imageFormat equals: scene swapchain format.
		        self assert: info preTransform equals: capabilities currentTransform.
		        self assert: info minImageCount >= capabilities minImageCount.
		        capabilities maxImageCount = VkSwapchain unlimitedImageCount ifFalse: [
			        self assert: info minImageCount <= capabilities maxImageCount ].
		        self
			        assert: info imageExtent width >= capabilities minImageExtent width;
			        assert: info imageExtent width <= capabilities maxImageExtent width;
			        assert: info imageExtent height >= capabilities minImageExtent height;
			        assert: info imageExtent height
				        <= capabilities maxImageExtent height.
		        info swapchainRows ] ensure: [ info getHandle free ].
		self assert: (rows at: #surfaceSet).
		self assert: (rows at: #extent) equals: scene swapchain extent.
		self
			assert: (rows at: #presentModeName)
			equals: scene swapchain presentModeName ]
]

{ #category : 'tests - window' }
PVGraphicsTest >> testSwapchainViewReportsEveryImageWithoutMutating [
	"The view is the only place that states what the driver handed us for this window, so it has
	 to carry a row for every swapchain image with both of that image's objects, and building it
	 must not disturb the scene it reports on."

	| scene expected |
	PVHelloTriangleScene displayAvailable ifFalse: [
		^ self skip: PVHelloTriangleScene displayUnavailableReason ].
	expected := PVHelloTriangleScene attachmentSeparator join: {
			            PVHelloTriangleScene viewLabel.
			            PVHelloTriangleScene framebufferLabel }.
	scene := self windowSceneDo: [ :aScene :backendWindow |
		         | before view imageRows |
		         before := aScene swapchainReport.
		         view := aScene inspectorSwapchain: SpPresenter new.
		         imageRows := view items select: [ :each |
			                      each name beginsWith:
				                      PVHelloTriangleScene imageRowPrefix ].
		         self assert: imageRows size equals: aScene swapchain imageCount.
		         imageRows do: [ :each | self assert: each value equals: expected ].
		         self
			         assert: aScene swapchainReport = before
			         description: 'building the view must not change what the scene reports' ].
	self
		assert: scene swapchainReport
			  = { 'swapchain' -> PVHelloTriangleScene releasedLabel }
		description: 'a released scene must report the release, not a swapchain it dropped'
]

{ #category : 'tests - drawings' }
PVGraphicsTest >> testTheAbstractDrawingLeavesWhatIsDrawnToItsSubclasses [
	"PVDrawing names what a scene asks of a drawing and answers none of it itself."

	self should: [ PVDrawing shaders ] raise: Error.
	self should: [ PVDrawing new vertexBytes ] raise: Error.
	self should: [ PVDrawing new vertexCount ] raise: Error
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testTheCameraDescriptorsHoldTheMatrixTheVertexStageReadsOnThisMachine [
	"One set of one uniform buffer, at the binding the pragma names and visible to the vertex
	 stage alone, holding the sixty-four bytes of the camera last written. Everything is let go
	 of at the end, and a second release is safe."

	| context camera descriptors bindings |
	context := VkContext offscreenGraphicsContext.
	camera := PVCamera circlingAt: 1.0 radius: 500.0 height: 150.0 aspectRatio: 1.0.
	[
	descriptors := PVCameraDescriptors on: context.
	[
	self assert: descriptors setLayouts size equals: 1.
	bindings := descriptors setLayouts first bindingRows.
	self assert: bindings size equals: 1.
	self assert: (bindings first at: #binding) equals: PVKernelExamples cameraBinding.
	self assert: (bindings first at: #type) equals: VkDescriptorType uniformBuffer.
	self assert: (bindings first at: #stages) equals: VkShaderStage vertexBit.
	descriptors writeCamera: camera.
	self
		assert: descriptors uniformBuffer copyToByteArray
		equals: camera viewProjection pushConstantBytes ] ensure: [ descriptors destroy ].
	self assert: (descriptors lifecycleReport allSatisfy: [ :each |
			 each value = PVVertexScene releasedLabel ]).
	descriptors destroy ] ensure: [ context destroy ]
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testTheCameraOfAnOrbitNeverGoesOverTheTopNorPastItsFarPlane [
	"At the ends of both ranges the farthest letter is still in front of the far plane."

	| orbit reach |
	orbit := PVCameraOrbit new.
	orbit dragBy: 0 @ 100000.
	self assert: orbit height equals: PVCameraOrbit highestHeight.
	orbit dragBy: 0 @ -200000.
	self assert: orbit height equals: PVCameraOrbit highestHeight negated.
	orbit zoomBy: -1000.
	reach := (orbit radius squared + orbit height squared) sqrt
	         + PVLetterCircleDrawing circleRadius + PVLetterF new extent r.
	self assert: reach < PVCamera farDistance
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testTheCameraViewSaysWhereTheEyeStandsAndWhatItLooksAt [
	| camera presenter names |
	camera := PVCamera circlingAt: 0.0 radius: 500.0 height: 150.0 aspectRatio: 1.5.
	presenter := (StInspectionContext new
		              inspectedObject: camera;
		              methodSelector: #inspectorCamera:;
		              yourself) basicNewInspectionPresenter:
			             (SpPresenterBuilder newApplication: SpApplication new).
	names := presenter columns first evaluation.
	self
		assert: (presenter items collect: [ :each | names value: each ]) asArray
		equals: #( 'Eye' 'Target' 'Field of view' 'Aspect ratio' 'Near and far' 'Target lands at' ).
	self
		assert: (presenter columns second evaluation value: presenter items fourth)
		equals: '1.5'
]

{ #category : 'tests - texture' }
PVGraphicsTest >> testTheCheckerColoursAreTheLessonsAndTheirMeanIsWhatTheSmallLevelsTendTo [
	"From the level whose texel covers two squares a side, every texel of a box-filtered chain
	 holds as many light squares as dark ones, so it is the arithmetic mean of the two colours.
	 That is the colour a face seen at a steep angle takes, because the sampler reads such a
	 level there."

	self assert: PVCheckerTexture lightColour equals: #( 230 230 230 ).
	self assert: PVCheckerTexture darkColour equals: #( 200 70 120 ).
	self assert: PVCheckerTexture meanColour equals: #( 215 150 175 ).
	self assert: PVCheckerTexture firstUniformLevel equals: 6.
	self
		assert: (VkImage extent: PVCheckerTexture extent atLevel: PVCheckerTexture firstUniformLevel)
		equals: (PVCheckerTexture squaresPerSide // 2) asPoint
]

{ #category : 'tests - texture' }
PVGraphicsTest >> testTheCheckerSampledInTheMiddleOfASquareIsThatSquaresColourBetweenZeroAndOne [
	"The Pharo side of the shader's sampleAt: answers four components between 0 and 1, the
	 colour of the square the coordinate falls in, made opaque."

	| texture |
	texture := PVCheckerTexture new.
	self
		assert: (texture sampleAt: (1 / 16) @ (1 / 16))
		equals: ((PVCheckerTexture lightColour , { 255 }) collect: [ :each | each / 255 ]).
	self
		assert: (texture sampleAt: (3 / 16) @ (1 / 16))
		equals: ((PVCheckerTexture darkColour , { 255 }) collect: [ :each | each / 255 ])
]

{ #category : 'tests - texture' }
PVGraphicsTest >> testTheCheckerTexelAtAnyCoordinateIsTheColourOfItsSquare [
	"The square in the corner at (0, 0) is light, and the colour alternates from square to
	 square along both axes, so a square is light when its column and row add up to an even
	 number. A coordinate of 1 belongs to the last square, not to one past it."

	| texture light dark |
	texture := PVCheckerTexture new.
	light := PVCheckerTexture lightColour , { PVCheckerTexture opaque }.
	dark := PVCheckerTexture darkColour , { PVCheckerTexture opaque }.
	self assert: (texture texelAt: 0 @ 0) equals: light.
	self assert: (texture texelAt: 31 @ 31) equals: light.
	self assert: (texture texelAt: 32 @ 0) equals: dark.
	self assert: (texture texelAt: 32 @ 32) equals: light.
	self assert: (texture colourAtUV: 0.5 / 8 @ (1.5 / 8)) equals: PVCheckerTexture darkColour.
	self assert: (texture colourAtUV: 1 @ 1) equals: PVCheckerTexture lightColour.
	self assert: (texture squareAtUV: 1 @ 0) equals: 7 @ 0
]

{ #category : 'tests - texture' }
PVGraphicsTest >> testTheCheckerTextureIsEightSquaresOfThirtyTwoTexelsASide [
	"Decision 8 of TEXTURED-F-PLAN.md: 256 texels a side in 8 squares of 32, which makes a full
	 chain of 9 levels, four bytes a texel in a linear format."

	self assert: PVCheckerTexture extent equals: 256 @ 256.
	self assert: PVCheckerTexture squaresPerSide equals: 8.
	self assert: PVCheckerTexture squareSide equals: 32.
	self assert: PVCheckerTexture levelCount equals: 9.
	self assert: PVCheckerTexture format equals: VkFormat r8g8b8a8Unorm.
	self assert: PVCheckerTexture new bytes size equals: 256 * 256 * 4
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testTheCircleDescriptorsHoldTheCameraAndThePlacementsOnThisMachine [
	"The instance buffer beside the uniform one, holding the five floats of each letter as they
	 were last written, and both let go of at the end."

	| context drawing descriptors placements floats |
	context := VkContext offscreenGraphicsContext.
	drawing := PVLetterCircleDrawing new.
	[
	descriptors := drawing descriptorsOn: context.
	[
	placements := drawing placementsAtTurn: 0.
	descriptors writePlacements: placements.
	floats := descriptors placementBuffer copyToByteArray.
	self assert: floats size equals: 5 * 5 * 4.
	placements withIndexDo: [ :each :index |
		each floats withIndexDo: [ :float :position |
			self
				assert: (floats
						 unsignedLongAt: ((index - 1) * 5 + position - 1) * 4 + 1
						 bigEndian: false)
				equals: float asIEEE32BitWord ] ].
	self assert: descriptors setLayouts size equals: 1 ] ensure: [ descriptors destroy ].
	self assert: (descriptors lifecycleReport allSatisfy: [ :each |
			 each value = PVVertexScene releasedLabel ]) ] ensure: [ context destroy ]
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testTheCircleIsDrawnOnceForEveryLetterAndPushesNothing [
	| recorder drawing |
	recorder := PVRecordingCommandBufferStub new.
	drawing := PVLetterCircleDrawing new.
	drawing recordDrawInto: recorder layout: nil turn: 0.3.
	self
		assert: recorder recorded
		equals: { (#draw:instances: -> { PVLetterF new vertexCount. 5 }) }.
	self assert: drawing vertexBytes equals: PVLitFDrawing new vertexBytes
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testTheCircleStandsFiveLettersAtEvenStepsEachFacingOutwards [
	| placements |
	placements := PVLetterCircleDrawing new placementsAtTurn: 0.
	self assert: placements size equals: 5.
	placements withIndexDo: [ :each :index |
		| angle outwards |
		angle := index - 1 * Float twoPi / 5.
		self assert: (each turn closeTo: angle precision: 1.0e-9).
		outwards := (PVMat4 rotationY: angle) transformX: 0 y: 0 z: -1.
		each place with: (outwards first: 3) do: [ :coordinate :direction |
			self assert: (coordinate
					 closeTo: direction * PVLetterCircleDrawing circleRadius
					 precision: 1.0e-6) ] ].
	self
		assert: ((PVLetterCircleDrawing new placementsAtTurn: 1.0) collect: [ :each | each floats ])
		equals: (placements collect: [ :each | each floats ])
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testTheCircleWindowRunsUntilItsWindowIsClosedLikeEveryOther [
	| scene |
	scene := PVWindowLetterCircleScene new.
	self assert: scene class drawingClass equals: PVLetterCircleDrawing.
	self assert: ((scene class class lookupSelector: #showTheCircle) sendsSelector: #run).
	self deny: scene class windowTitle = PVWindowColouredFScene windowTitle
]

{ #category : 'tests - letter F' }
PVGraphicsTest >> testTheColouredFComparisonViewShowsAPassForEveryRuleAndChangesNoPixel [
	"The offscreen F's own view, built through the presenter builder as the inspector builds
	 it. A column block runs once per drawn row, so each one is sent a row itself. Every
	 verdict must read pass where the suite is green, and reading the rules must leave the
	 readback bytes alone."

	self renderedColouredFTestingDepth: true do: [ :scene |
		| before view verdicts |
		before := scene target pixels copy.
		view := scene inspectorExpectedVersusMeasured: SpPresenter new.
		self assert: view items size equals: scene pixelRules size.
		verdicts := view columns last evaluation.
		self assert: (view items allSatisfy: [ :rule |
				 (verdicts value: rule) = 'pass' ]).
		self assert: scene target pixels equals: before ]
]

{ #category : 'tests - drawings' }
PVGraphicsTest >> testTheColouredFDrawingStatesTheLetterItsShadersAndDepth [
	"The coloured F draws the letter's ninety-six vertices with the letter's own shaders, and
	 a solid needs depth, so it asks for an attachment."

	| drawing |
	drawing := PVColouredFDrawing new.
	self assert: PVColouredFDrawing shaders equals: PVLetterFShaders.
	self assert: drawing vertexCount equals: PVLetterF new vertexCount.
	self assert: drawing vertexBytes equals: PVLetterF new vertexBytes.
	self assert: PVColouredFDrawing vertexDataSize equals: PVLetterF vertexByteCount.
	self assert: drawing usesDepth
]

{ #category : 'tests - letter F' }
PVGraphicsTest >> testTheColouredFOffscreenRenderKeepsEveryOneOfItsPixelRulesOnThisMachine [
	"The render's own list of rules: a colour at each of the three front faces, cleared pixels
	 in the two notches of the letter, and the near face's colour where the turn puts one face
	 in front of another. Reading the rules must also leave the pixels alone, since the
	 inspector view reads the same list on a scene a person is looking at."

	self renderedColouredFTestingDepth: true do: [ :scene |
		| before |
		before := scene target pixels copy.
		self deny: scene pixelRules isEmpty.
		scene pixelRules do: [ :rule |
			self
				assert: (rule holdsFor: (scene pixelAt: rule position))
				description: rule description , ' at ' , rule position printString ].
		self assert: scene target pixels equals: before ]
]

{ #category : 'tests - letter F' }
PVGraphicsTest >> testTheColouredFsMatrixPutsTheWholeSolidInsideClipSpace [
	"The matrix the scene pushes has to leave every corner of the turned solid where the
	 rasterizer can see it: x and y inside minus one to one, and z inside nought to one, which
	 is Vulkan's depth range. Every one of the ninety-six vertices is checked, so a projection
	 that clipped a corner of the F could not pass."

	| matrix letterF |
	matrix := PVLetterF matrixForTurn:
		          PVOffscreenColouredFScene exampleTurn.
	letterF := PVLetterF new.
	letterF faces do: [ :face |
		face triangleCorners do: [ :corner |
			| clip |
			clip := matrix
				        transformX: (corner at: 1)
				        y: (corner at: 2)
				        z: (corner at: 3).
			self assert: (clip at: 1) abs <= 1.0.
			self assert: (clip at: 2) abs <= 1.0.
			self assert: ((clip at: 3) between: 0.0 and: 1.0) ] ]
]

{ #category : 'tests - coverage' }
PVGraphicsTest >> testTheCoveragePopulationsAreNotEmpty [
	"The coverage test above compares two collections, so it passes when both are empty, and
	 unit 7 of the package split made them empty for a whole commit by moving the graphics
	 classes out of the package this class asked for them by name. Nothing failed, because there
	 was nothing left to fail. This states the populations that test is built on: graphics classes
	 to cover, and test methods that reach a device to cover them from. A move that empties either
	 one fails here instead of passing quietly."

	self deny: self class graphicsClasses isEmpty.
	self deny: self class deviceTestMethods isEmpty.
	self deny: self class projectClasses isEmpty
]

{ #category : 'tests - drawings' }
PVGraphicsTest >> testTheDrawingViewShowsWhatADrawingDrawsReadFromTheDrawing [
	"The Drawing tab of each drawing reads the drawing itself: the shader pair, how many
	 vertices and bytes it uploads, and whether it asks for depth."

	{ PVTriangleDrawing new. PVColouredFDrawing new } do: [ :drawing |
		| rows |
		rows := (drawing inspectorDrawing: SpPresenter new) items collect: [ :each |
			        each name -> each value ].
		self
			assert: rows asArray
			equals: {
					('shaders' -> drawing class shaders name).
					('vertices' -> drawing vertexCount printString).
					('vertex bytes' -> drawing vertexBytes size printString).
					('depth' -> drawing usesDepth printString) } ]
]

{ #category : 'tests - geometry' }
PVGraphicsTest >> testTheFaceViewShowsItsFourCornersAndItsNormal [
	"The face's own view, built through the presenter builder as the inspector builds it."

	| face presenter names |
	face := PVLetterF new faces first.
	presenter := (StInspectionContext new
		              inspectedObject: face;
		              methodSelector: #inspectorFace:;
		              yourself) basicNewInspectionPresenter:
			             (SpPresenterBuilder newApplication: SpApplication new).
	names := presenter columns first evaluation.
	self
		assert: (presenter items collect: [ :each | names value: each ]) asArray
		equals: #( 'Corner 1' 'Corner 2' 'Corner 3' 'Corner 4' 'Normal'
			   'Colour' 'Vertices' 'Floats' ).
	self
		assert: (presenter columns second evaluation value:
				 (presenter items detect: [ :each | (names value: each) = 'Normal' ]))
		equals: face normal printString
]

{ #category : 'tests - geometry' }
PVGraphicsTest >> testTheFacesOfTheSolidFAreToldApartAtAGlance [
	"No shadow is painted into a colour, since a light is what darkens a face: every face is as
	 bright as the darkest side of the outline, on its brightest channel. Any two faces stand at
	 least forty apart, out of two hundred and fifty-five, on some channel."

	| colours darkestSide |
	colours := PVLetterF frontColours , PVLetterF backColours , PVLetterF sideColours.
	darkestSide := (PVLetterF sideColours collect: [ :each | each max ]) min.
	colours do: [ :each |
		self assert: each max >= darkestSide description: each printString , ' is painted dark' ].
	colours combinations: 2 atATimeDo: [ :pair |
		self
			assert: ((1 to: 3) anySatisfy: [ :channel |
					 ((pair first at: channel) - (pair second at: channel)) abs >= 40 ])
			description: pair printString , ' look alike' ]
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testTheFloatsOfAPlacementSayWhatItsMatrixDoes [
	"The vertex half has only the five floats: it turns a corner with the cosine and the sine and
	 adds the place. That sum, done here as the kernel does it, lands where the matrix sends the
	 corner."

	| placement floats cosine sine |
	placement := PVLetterPlacement at: #( -40.0 5.0 120.0 ) turn: 0.7.
	floats := placement floats.
	self assert: floats size equals: PVPlacedLitFShaders instanceComponents sum.
	cosine := floats at: 4.
	sine := floats at: 5.
	PVLetterF new faces do: [ :face |
		face corners do: [ :corner |
			| expected x z |
			expected := placement matrix
				            transformX: corner first
				            y: corner second
				            z: corner third.
			x := cosine * corner first + (sine * corner third) + floats first.
			z := cosine * corner third - (sine * corner first) + floats third.
			self assert: (x closeTo: expected first precision: 1.0e-6).
			self assert: (corner second + floats second closeTo: expected second precision: 1.0e-6).
			self assert: (z closeTo: expected third precision: 1.0e-6) ] ]
]

{ #category : 'tests - lit F' }
PVGraphicsTest >> testTheFrontIsStillSeenWhereItIsTurnedAwayFromTheLight [
	"The turn away from the light is worth a render only because the front still faces the viewer
	 there: its rule is the first, and holds it to a fifth of its colour."

	| scene rule |
	scene := PVOffscreenLitFScene new.
	scene turn: PVOffscreenLitFScene turnAwayFromTheLight.
	rule := (scene
		         predictedRulesOn: PVOffscreenLitFScene exampleExtent
		         testingDepth: true) first.
	self assert: (rule holdsFor: #( 46 10 12 255 ))
]

{ #category : 'tests - lit F' }
PVGraphicsTest >> testTheFrontOfTheLetterBrightensAndDarkensAsItTurns [
	"Seen square on the front shows 0.84 of its colour. Turned to face the light it shows all of
	 it, and turned past sixty degrees the other way it keeps the ambient part alone, although a
	 viewer still sees it."

	| drawing front brightness |
	drawing := PVLitFDrawing new.
	front := drawing letterF faces first.
	brightness := [ :angle | drawing brightnessOf: front atTurn: angle ].
	self assert: (brightness value: 0.0) closeTo: 0.84.
	self
		assert: (brightness value: PVOffscreenLitFScene turnTowardsTheLight)
		closeTo: 1.0.
	self
		assert: (brightness value: PVOffscreenLitFScene turnAwayFromTheLight)
		closeTo: 0.2.
	self
		assert: (drawing litColourOf: front atTurn: PVOffscreenLitFScene turnAwayFromTheLight)
		equals: (PVLetterF frontColumnColour collect: [ :each | (each * 0.2) rounded ])
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testTheGateSeesALetterHideALetterDrawnAfterItAndAGapBetweenTwo [
	"The letter that hides must be drawn before the one it hides, or the order of the draw alone
	 would paint the right picture and the depth test would go unproved."

	PVOffscreenLetterCircleScene gateTurns do: [ :angle |
		| projected overlaps |
		projected := self projectedLettersAtTurn: angle.
		overlaps := projected overlapProbesTestingDepth: true.
		self assert: (overlaps anySatisfy: [ :each |
				 each letterIndex < (projected visibleHitAt: each pixel testingDepth: false) key ]).
		self deny: projected gapProbes isEmpty ]
]

{ #category : 'tests - matrix' }
PVGraphicsTest >> testTheIdentityMatrixLeavesAPointWhereItIs [
	"The identity is the matrix every other one is built from, so it is the first fact."

	| mapped |
	mapped := PVMat4 identity transformX: 3.0 y: -4.0 z: 5.0.
	self assert: mapped equals: #( 3.0 -4.0 5.0 1.0 )
]

{ #category : 'tests - swapchain' }
PVGraphicsTest >> testTheImagesOfARealSwapchainAreBorrowedImagesOfItsFormatAndExtent [
	"What a swapchain hands out: images, not bare handles. Whatever draws into one has to
	 transition its layout and know its extent, and whatever tears down must not destroy what
	 the swapchain created, which is what a borrowed image answers for."

	PVHelloTriangleScene displayAvailable ifFalse: [
		^ self skip: PVHelloTriangleScene displayUnavailableReason ].
	self windowSceneDo: [ :scene :backendWindow |
		| swapchain |
		swapchain := scene swapchain.
		self assert: swapchain images size equals: swapchain imageCount.
		swapchain images do: [ :image |
			self assert: image class equals: VkBorrowedImage.
			self deny: image ownsHandle.
			self assert: image format equals: swapchain format.
			self assert: image extent equals: swapchain extent.
			self assert: image usage equals: VkSwapchain imageUsage ] ]
]

{ #category : 'tests - matrix' }
PVGraphicsTest >> testTheInverseOfTheLettersMatrixUndoesIt [
	"The textured gate follows a pixel back into the letter through the inverse of the matrix
	 the render pushed, so the inverse has to send every point the matrix moved back where it
	 came from, and an inverse of the identity is the identity."

	| matrix inverse point there back |
	matrix := PVLetterF matrixForTurn: Float pi / 6.0.
	inverse := matrix inverse.
	point := #( 12.5 -40.0 7.25 ).
	there := matrix transformX: point first y: point second z: point third.
	back := inverse transformX: there first y: there second z: there third.
	(1 to: 3) do: [ :axis |
		self assert: ((back at: axis) - (point at: axis)) abs < 1.0e-9 ].
	self assert: (back at: 4) equals: 1.0.
	self assert: PVMat4 identity inverse elements equals: PVMat4 identity elements
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testTheLetterCircleKeepsItsPixelRulesAtEveryTurnOfTheGateOnThisMachine [
	"Place, colour and light of each letter, the hiding of one by another and the gaps between
	 them, on the pixels and from two places of the camera."

	| context |
	context := VkContext offscreenGraphicsContext.
	[
	self
		rendered: PVOffscreenLetterCircleScene
		on: context
		testingDepth: true
		do: [ :scene |
			PVOffscreenLetterCircleScene gateTurns do: [ :angle |
				scene turn: angle.
				scene renderOnce.
				self assertEveryPixelRuleOf: scene ] ] ] ensure: [ context destroy ]
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testTheLetterCircleWithoutDepthPaintsAHiddenLetterOnThisMachine [
	"The control: with no depth attachment the draw order decides, so the render keeps the rules
	 predicted for that order and breaks at least one of those a depth test keeps."

	| context |
	context := VkContext offscreenGraphicsContext.
	[
	self
		rendered: PVOffscreenLetterCircleScene
		on: context
		testingDepth: false
		do: [ :scene |
			| tested |
			self assertEveryPixelRuleOf: scene.
			tested := scene predictedRulesOn: scene target extent testingDepth: true.
			self deny: (tested allSatisfy: [ :rule |
					 rule holdsFor: (scene pixelAt: rule position) ]) ] ] ensure: [ context destroy ]
]

{ #category : 'tests - letter F shaders' }
PVGraphicsTest >> testTheLetterFFragmentShaderPaintsTheFacesOwnColour [
	"The fragment shader takes the one colour the vertex half handed on and writes it opaque:
	 one input, one output and no pushed matrix, since nothing it does depends on the frame.
	 Nothing is mixed in and nothing is lit, which is what lets a probe read a face's own
	 colour back out of the rendered image."

	| validator |
	validator := PVSpirvValidator on: PVLetterFShaders fragmentShaderBytes.
	self
		assert: (validator variableCountInStorageClass: SpvStorageClass input)
		equals: 1.
	self
		assert: (validator variableCountInStorageClass: SpvStorageClass output)
		equals: 1.
	self
		assert:
			(validator variableCountInStorageClass: SpvStorageClass pushConstant)
		equals: 0.
	self assert:
		((PVKernelExamples >> #letterFFragment:) literals includes: 1.0)
]

{ #category : 'tests - letter F shaders' }
PVGraphicsTest >> testTheLetterFShaderViewShowsWhatEachHalfDeclares [
	"The holder's own view, built through the presenter builder as the inspector builds it. It
	 is on the class side, because the holder has no instances: the two modules are compiled
	 on the spot."

	| presenter names |
	presenter := (StInspectionContext new
		              inspectedObject: PVLetterFShaders;
		              methodSelector: #inspectorShaders:;
		              yourself) basicNewInspectionPresenter:
			             (SpPresenterBuilder newApplication: SpApplication new).
	names := presenter columns first evaluation.
	self
		assert: (presenter items collect: [ :each | names value: each ]) asArray
		equals: #( 'Vertex inputs' 'Vertex outputs' 'Pushed blocks'
			   'Vertex bytes' 'Fragment inputs' 'Fragment outputs'
			   'Fragment bytes' ).
	self
		assert: (presenter columns second evaluation value:
				 (presenter items detect: [ :each |
					  (names value: each) = 'Pushed blocks' ]))
		equals: '1'
]

{ #category : 'tests - letter F shaders' }
PVGraphicsTest >> testTheLetterFShadersCompileToSpirv [
	"Both halves of the pair compile, and spirv-val passes on each where the tool is installed."

	self
		assertValidSpirv: PVLetterFShaders vertexShaderBytes
		description: 'PVLetterFShaders vertexShaderBytes'.
	self
		assertValidSpirv: PVLetterFShaders fragmentShaderBytes
		description: 'PVLetterFShaders fragmentShaderBytes'
]

{ #category : 'tests - letter F shaders' }
PVGraphicsTest >> testTheLetterFVertexShaderReadsTwoAttributesAndOnePushedMatrix [
	"The vertex shader's interface, read from the words of the module so this holds on a machine
	 with no spirv-val: the position and the colour the vertex buffer carries are two input
	 variables, the matrix is one push-constant block, and the pair of outputs is the clip
	 position and the colour handed on. The attributes it declares and the floats PVLetterF
	 writes per vertex have to agree, or the solid is read through the wrong stride."

	| validator |
	validator := PVSpirvValidator on: PVLetterFShaders vertexShaderBytes.
	self
		assert: (validator variableCountInStorageClass: SpvStorageClass input)
		equals: 2.
	self
		assert:
			(validator variableCountInStorageClass: SpvStorageClass pushConstant)
		equals: 1.
	self
		assert: (validator variableCountInStorageClass: SpvStorageClass output)
		equals: 2.
	self
		assert: PVLetterF floatsPerVertex
		equals: (validator variableCountInStorageClass: SpvStorageClass input) * 3.
	self
		assert: validator entryPointInterfaceIds size
		equals: 5
]

{ #category : 'tests - letter F' }
PVGraphicsTest >> testTheLetterFWritesItsVerticesAsFourByteFloats [
	"What a vertex buffer is filled from: the float run the faces answer, each float in four
	 bytes, in the order the run holds them. The first float of the first corner is read back
	 to state that the order is kept and the width is four."

	| letterF bytes |
	letterF := PVLetterF new.
	bytes := letterF vertexBytes.
	self
		assert: bytes size
		equals: letterF vertexFloats size * PVMat4 bytesPerElement.
	self
		assert: (bytes floatAt: 1 bigEndian: false)
		equals: letterF vertexFloats first
]

{ #category : 'tests - letter F' }
PVGraphicsTest >> testTheLetterSaysHowManyBytesItsVerticesTake [
	"The vertex buffer of either F scene is sized from the letter rather than from a figure a
	 scene restates, so the two scenes cannot disagree about it and a change to the outline
	 resizes both."

	self
		assert: PVLetterF vertexByteCount
		equals: PVLetterF new vertexBytes size
]

{ #category : 'tests - lit F' }
PVGraphicsTest >> testTheLightThePixelRulesReadIsTheOneTheShaderSourceUses [
	"The rules predict a brightness from the direction and the floor PVLitFShaders names, and the
	 kernel holds them as literals. Every one of its floats is accounted for here, so neither
	 side can change alone."

	| literals |
	literals := (PVKernelExamples >> #litFFragment:colour:) literals select: [ :each |
		            each isFloat ].
	self
		assert: literals asSet
		equals: (PVLitFShaders lightDirection , {
				 PVLitFShaders ambientBrightness.
				 (1.0 - PVLitFShaders ambientBrightness).
				 0.0.
				 1.0 }) asSet
]

{ #category : 'tests - lit F' }
PVGraphicsTest >> testTheLitDrawingPushesTheTurnAfterTheMatrixOfTheLetter [
	"The block the vertex half declares holds the matrix that places a vertex and then the one
	 that turns its normal, so the bytes go out in that order, and they fill the range the pair
	 declares. The coloured drawing still pushes the first of them alone."

	| angle placing turning |
	angle := Float pi / 5.
	placing := (PVLetterF matrixForTurn: angle) pushConstantBytes.
	turning := (PVMat4 rotationY: angle) pushConstantBytes.
	self assert: (PVLitFDrawing new pushedBytesForTurn: angle) equals: placing , turning.
	self
		assert: (PVLitFDrawing new pushedBytesForTurn: angle) size
		equals: PVLitFShaders pushConstantByteCount.
	self assert: (PVColouredFDrawing new pushedBytesForTurn: angle) equals: placing
]

{ #category : 'tests - lit F' }
PVGraphicsTest >> testTheLitDrawingUploadsNineFloatsAVertexAndDrawsWithTheLitPair [
	| drawing |
	drawing := PVLitFDrawing new.
	self assert: PVLitFDrawing shaders equals: PVLitFShaders.
	self assert: drawing vertexBytes equals: PVLetterF new litVertexBytes.
	self assert: PVLitFDrawing vertexDataSize equals: drawing vertexBytes size.
	self assert: drawing usesDepth
]

{ #category : 'tests - lit F' }
PVGraphicsTest >> testTheLitFDrawsFramesInAWindowAndReleasesEverythingOnThisMachine [
	"The two pushed matrices reach a swapchain too, frame after frame, and the scene leaves
	 nothing behind."

	| scene |
	scene := self litFWindowSceneDo: [ :live |
		         3 timesRepeat: [ live renderFrame ].
		         self assert: live framesDrawn equals: 3 ].
	self assert: (scene lifecycleReport allSatisfy: [ :each |
			 (PVWindowLitFScene unownedSlotNames includes: each key) or: [
				 each value = PVVertexScene releasedLabel ] ])
]

{ #category : 'tests - lit F' }
PVGraphicsTest >> testTheLitFOffscreenRenderKeepsItsPixelRulesAtEveryTurnOfTheGateOnThisMachine [
	"The light the shader computes against the light the rules predict, on the pixels: square on,
	 facing the light, turned away from it, and showing its back. A normal left unturned, turned
	 the wrong way or read from the wrong offset fails one of the four."

	| context |
	context := VkContext offscreenGraphicsContext.
	[
	self
		rendered: PVOffscreenLitFScene
		on: context
		testingDepth: true
		do: [ :scene |
			PVOffscreenLitFScene gateTurns do: [ :angle |
				scene turn: angle.
				scene renderOnce.
				self assert: scene pixelRules size >= 3.
				scene pixelRules do: [ :rule |
					self
						assert: (rule holdsFor: (scene pixelAt: rule position))
						description: rule description , ' at ' , rule position printString , ' found '
							, (scene pixelAt: rule position) printString ] ] ] ] ensure: [
		context destroy ]
]

{ #category : 'tests - lit F' }
PVGraphicsTest >> testTheLitPairReadsThreeAttributesAndTwoPushedMatrices [
	"The interface of the lit pair, read from the words of its modules: a position, a normal and
	 a colour come in, one block holds both matrices, and the fragment half reads the two values
	 the vertex half hands on beside the clip position."

	| vertex fragment |
	vertex := PVSpirvValidator on: PVLitFShaders vertexShaderBytes.
	fragment := PVSpirvValidator on: PVLitFShaders fragmentShaderBytes.
	self assert: PVLitFShaders attributeComponents equals: #( 3 3 3 ).
	self
		assert: (vertex variableCountInStorageClass: SpvStorageClass input)
		equals: PVLitFShaders attributeComponents size.
	self
		assert: (vertex variableCountInStorageClass: SpvStorageClass pushConstant)
		equals: 1.
	self
		assert: (vertex variableCountInStorageClass: SpvStorageClass output)
		equals: 3.
	self
		assert: (fragment variableCountInStorageClass: SpvStorageClass input)
		equals: 2.
	self
		assert: PVLitFShaders pushConstantByteCount
		equals: 2 * PVMat4 byteCount
]

{ #category : 'tests - lit F' }
PVGraphicsTest >> testTheLitRulesNameEveryFaceWhoseMiddleIsSeen [
	"Without a device: at every turn of the gate the rules hold the three rectangles that look at
	 the viewer to a colour, and the two notches of the letter seen square on to the clear
	 colour. Over the whole gate a face at full brightness and a face at the ambient floor are
	 both probed, or the light could be left out of the shader unnoticed."

	| scene descriptions |
	scene := PVOffscreenLitFScene new.
	scene turn: 0.0.
	descriptions := (scene
		                 predictedRulesOn: PVOffscreenLitFScene exampleExtent
		                 testingDepth: true) collect: [ :each | each description ].
	self assert: descriptions size equals: 5.
	self assert: (descriptions count: [ :each | each = 'cleared' ]) equals: 2.
	self
		assert: (descriptions count: [ :each | each includesSubstring: 'lit 0.84' ])
		equals: 3.
	descriptions := PVOffscreenLitFScene gateTurns flatCollect: [ :angle |
		                scene turn: angle.
		                (scene
			                 predictedRulesOn: PVOffscreenLitFScene exampleExtent
			                 testingDepth: true) collect: [ :each | each description ] ].
	self assert: (descriptions anySatisfy: [ :each | each includesSubstring: 'lit 1.0' ]).
	self assert: (descriptions anySatisfy: [ :each | each includesSubstring: 'lit 0.2 ' ])
]

{ #category : 'tests - lit F' }
PVGraphicsTest >> testTheLitShadersCompileToSpirv [
	"Both halves of the pair compile, and spirv-val passes on each where the tool is installed."

	self
		assertValidSpirv: PVLitFShaders vertexShaderBytes
		description: 'PVLitFShaders vertexShaderBytes'.
	self
		assertValidSpirv: PVLitFShaders fragmentShaderBytes
		description: 'PVLitFShaders fragmentShaderBytes'
]

{ #category : 'tests - lit F' }
PVGraphicsTest >> testTheLitWindowSceneTurnsTheLitFAndHandsItsBoundedLoopToTheWatcher [
	"The lit window scene is the turning F with another drawing and another title; its bounded
	 run is the F's own, so the OS close button stops it like every other."

	self assert: PVWindowLitFScene superclass equals: PVWindowColouredFScene.
	self assert: PVWindowLitFScene drawingClass equals: PVLitFDrawing.
	self deny: PVWindowLitFScene windowTitle = PVWindowColouredFScene windowTitle.
	self assert: ((PVWindowLitFScene class >> #turnTheLitF) sendsSelector: #run).
	self
		assert: (PVWindowLitFScene class lookupSelector: #turnTheFWith:)
		equals: PVWindowColouredFScene class >> #turnTheFWith:
]

{ #category : 'tests - matrix' }
PVGraphicsTest >> testTheMatrixViewShowsTheFourRowsAndThePushConstantSize [
	"The view builds through the presenter builder Pharo hands it, so it is built here the way
	 the inspector builds it. A column block runs once per drawn row, so each one is sent a row
	 by hand."

	| matrix presenter names values |
	matrix := PVMat4 translationX: 10.0 y: 20.0 z: 30.0.
	presenter := (StInspectionContext new
		              inspectedObject: matrix;
		              methodSelector: #inspectorMatrix:;
		              yourself) basicNewInspectionPresenter:
			             (SpPresenterBuilder newApplication: SpApplication new).
	names := presenter columns first evaluation.
	values := presenter columns second evaluation.
	self
		assert: (presenter items collect: [ :each | names value: each ]) asArray
		equals: #( 'Row 1' 'Row 2' 'Row 3' 'Row 4' 'Origin maps to'
			   'Unit x maps to' 'Unit y maps to' 'Unit z maps to'
			   'Push-constant bytes' ).
	self
		assert: (values value: (presenter items detect: [ :each |
					  (names value: each) = 'Push-constant bytes' ]))
		equals: matrix pushConstantByteCount printString.
	self
		assert: (values value: (presenter items detect: [ :each |
					  (names value: each) = 'Origin maps to' ]))
		equals: (matrix transformX: 0.0 y: 0.0 z: 0.0) printString
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testTheMouseWatcherReadsTheWheelAndStillHearsTheClose [
	| watcher window radius |
	watcher := PVCameraMouseWatcher new.
	radius := watcher orbit radius.
	watcher handleEvent: (OSMouseWheelEvent new
			 scrollHorizontal: 0;
			 scrollVertical: 1;
			 yourself).
	self assert: watcher orbit radius < radius.
	window := PVRecordingWindowStub new.
	watcher handleEvent: (OSWindowCloseEvent new window: window; yourself).
	self assert: watcher isCloseRequested.
	self assert: window destroyCount equals: 0
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testTheNearestOfSeveralLettersWinsAPixelAndTheLastDrawnWinsItWithoutDepth [
	"Two letters one behind the other on the camera's axis: the near one wins whichever is drawn
	 first, and without a depth test the last one drawn does."

	| camera near far extent middle |
	extent := PVOffscreenLetterCircleScene exampleExtent.
	camera := PVCamera
		          circlingAt: 0
		          radius: 500.0
		          height: 0.0
		          aspectRatio: extent x / extent y.
	near := PVLetterPlacement at: #( 0.0 0.0 -20.0 ) turn: 0.0.
	far := PVLetterPlacement at: #( 0.0 0.0 60.0 ) turn: 0.0.
	{ { near. far }. { far. near } } do: [ :placements |
		| projected |
		projected := PVProjectedLetters camera: camera placements: placements extent: extent.
		middle := (projected letters at: (placements indexOf: near)) pixelOf:
			          (PVLetterF new frontFaces first pointAtTextureCoordinates: 0.5 @ 0.5).
		self
			assert: (projected visibleHitAt: middle testingDepth: true) key
			equals: (placements indexOf: near).
		self assert: (projected visibleHitAt: middle testingDepth: false) key equals: 2 ].
	self
		assert: ((PVProjectedLetters camera: camera placements: { near } extent: extent)
				 visibleHitAt: 0 @ 0
				 testingDepth: true)
		equals: nil
]

{ #category : 'tests - letter F' }
PVGraphicsTest >> testTheNotchesOfTheLetterAreInsideItsBoundsAndNoRectangleOfTheSolidCoversThem [
	"The two notches are the parts of the letter's bounding box the F does not fill: the gap
	 between the two rungs and the gap below the lower one. A render reads them to prove the
	 clear shows through where the letter is absent, so a notch overlapping a rectangle of the
	 solid would make that proof worthless."

	| letterF bounds |
	letterF := PVLetterF new.
	bounds := 0 @ 0 corner: letterF extent.
	self assert: PVLetterF notchRectangles size equals: 2.
	PVLetterF notchRectangles do: [ :notch |
		self assert: (bounds containsRect: notch).
		PVLetterF rectangles do: [ :rectangle |
			self deny: (rectangle intersects: notch) ] ]
]

{ #category : 'tests - scenes' }
PVGraphicsTest >> testTheOffscreenScenesShareOnePresentationAndNameOnlyWhatTheyDraw [
	"The offscreen plumbing lives once, in PVOffscreenScene: the target, the pixel read, the
	 release of the pass and the guarded constructor. Each concrete offscreen scene names its
	 drawing and keeps only the probes that are its own."

	self assert: PVOffscreenScene superclass equals: PVVertexScene.
	{ PVOffscreenTriangleScene. PVOffscreenColouredFScene } do: [ :each |
		self assert: (each inheritsFrom: PVOffscreenScene).
		#( #pixelAt: #target #destroyPresentation #renderOnce
		   #inspectorExpectedVersusMeasured: ) do: [ :selector |
			self deny: (each includesSelector: selector) ].
		self deny: (each class includesSelector: #on:extent:) ].
	#( #pixelAt: #target #destroyPresentation #renderOnce #inspectorExpectedVersusMeasured: )
		do: [ :selector | self assert: (PVOffscreenScene includesSelector: selector) ].
	self assert: PVOffscreenTriangleScene drawingClass equals: PVTriangleDrawing.
	self assert: PVOffscreenColouredFScene drawingClass equals: PVColouredFDrawing
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testTheOrbitingCameraDrawsFramesInAWindowAndReleasesEverythingOnThisMachine [
	"The camera moves on between two frames and the matrix written for the last one is the one the
	 uniform buffer holds."

	| scene cameras |
	cameras := OrderedCollection new.
	scene := self
		         windowScene: PVWindowLetterCircleScene
		         contextFrom: [ :extensions |
			         VkContext graphicsContextForExtensions: extensions ]
		         do: [ :live |
			         3 timesRepeat: [
				         cameras add: live camera.
				         live renderFrame.
				         self
					         assert: live descriptors uniformBuffer copyToByteArray
					         equals: cameras last viewProjection pushConstantBytes ] ].
	self assertCircleWindowScene: scene draws: 3.
	self assert: (cameras collect: [ :each | each eye ]) asSet size equals: 3.
	self
		assert: cameras first eye
		equals: (PVLetterCircleDrawing new cameraAtTurn: 0 aspectRatio: 1) eye
]

{ #category : 'tests - matrix' }
PVGraphicsTest >> testTheOrthographicMatrixPutsTheNearPlaneAtZeroAndTheFarPlaneAtOne [
	"Vulkan's clip space holds depth in 0 to 1, where the lesson's WebGL one holds it in -1 to
	 1, so this is the one place the lesson's matrix is not copied. The eight corners of the
	 box map to the corners of the clip cube, and y is not flipped, since Vulkan's y already
	 points down."

	| projection |
	projection := PVMat4
		              orthographicLeft: 0.0
		              right: 400.0
		              bottom: 300.0
		              top: 0.0
		              near: -200.0
		              far: 200.0.
	self
		assertMatrix: projection
		maps: #( 0.0 0.0 -200.0 )
		to: #( -1.0 -1.0 0.0 ).
	self
		assertMatrix: projection
		maps: #( 400.0 300.0 200.0 )
		to: #( 1.0 1.0 1.0 ).
	self
		assertMatrix: projection
		maps: #( 200.0 150.0 0.0 )
		to: #( 0.0 0.0 0.5 )
]

{ #category : 'tests - letter F shaders' }
PVGraphicsTest >> testThePipelineLaysOutEveryAttributeAShaderPairDeclares [
	"The pair answers how wide each attribute of a vertex is, in the order the shader reads them.
	 The location counts them, each offset is what the ones before it take, and the stride is what
	 all of them take."

	| pair attributes |
	pair := PVLetterFShaders newAnonymousSubclass.
	pair class compile: 'attributeComponents ^ #( 3 2 3 )'.
	attributes := VkGraphicsPipeline vertexAttributeDescriptionsForShaders: pair.
	self
		assert: (attributes collect: [ :each | each location ]) asArray
		equals: #( 0 1 2 ).
	self
		assert: (attributes collect: [ :each | each offset ]) asArray
		equals: #( 0 12 20 ).
	self
		assert: (attributes collect: [ :each | each format ]) asArray
		equals: {
				VkFormat r32g32b32Sfloat.
				VkFormat r32g32Sfloat.
				VkFormat r32g32b32Sfloat }.
	self
		assert: (VkGraphicsPipeline vertexBindingDescriptionsForShaders: pair) first stride
		equals: 32
]

{ #category : 'tests - pipeline' }
PVGraphicsTest >> testThePipelineReadsTheVertexLayoutAndThePushedBytesFromTheShadersItIsBuiltFor [
	"The triangle's vertex carries a two-float position and pushes nothing; the letter F's
	 carries a three-float position and pushes a matrix into the vertex stage. Both facts
	 belong to the shader pair that declares them, and the pipeline reads them from there
	 rather than holding one vertex layout for the whole project. The colour follows the
	 position in both, so its offset and the stride move with the position's width. The textured
	 pair puts a two-float texture coordinate where the others put the colour."

	| triangle letterF textured |
	triangle := VkGraphicsPipeline
		            vertexAttributeDescriptionsForShaders: PVGlslTriangleShaders.
	letterF := VkGraphicsPipeline
		           vertexAttributeDescriptionsForShaders: PVLetterFShaders.
	self assert: triangle first format equals: VkFormat r32g32Sfloat.
	self assert: letterF first format equals: VkFormat r32g32b32Sfloat.
	self assert: triangle second format equals: VkFormat r32g32b32Sfloat.
	self assert: letterF second format equals: VkFormat r32g32b32Sfloat.
	self
		assert: triangle second offset
		equals: PVGlslTriangleShaders positionComponents
			* PVTriangleScene bytesPerFloat.
	self
		assert: letterF second offset
		equals: PVLetterFShaders positionComponents * PVTriangleScene bytesPerFloat.
	self
		assert: (VkGraphicsPipeline
				 vertexBindingDescriptionsForShaders: PVLetterFShaders) first stride
		equals: PVLetterFShaders positionComponents
			+ PVLetterFShaders colourComponents * PVTriangleScene bytesPerFloat.
	textured := VkGraphicsPipeline
		            vertexAttributeDescriptionsForShaders: PVTexturedFShaders.
	self assert: textured second format equals: VkFormat r32g32Sfloat.
	self
		assert: (VkGraphicsPipeline
				 vertexBindingDescriptionsForShaders: PVTexturedFShaders) first stride
		equals: PVTexturedFShaders positionComponents
			+ PVTexturedFShaders textureCoordinateComponents * PVTriangleScene bytesPerFloat.
	self assert: PVGlslTriangleShaders pushConstantByteCount equals: 0.
	self assert: PVLetterFShaders pushConstantByteCount equals: PVMat4 byteCount
]

{ #category : 'tests - pipeline' }
PVGraphicsTest >> testThePipelineTestsDepthOnlyWhereThePassCarriesADepthAttachment [
	"A pipeline created against a pass with a depth attachment tests depth and writes it, with
	 the nearer fragment winning and no stencil test; a pipeline created against a colour-only
	 pass names no depth state at all, which is what every triangle path asks for. One is
	 VK_TRUE and zero is what a fresh block holds for a disabled VkBool32, so both are read as
	 the figures the driver reads them as."

	| state asked |
	state := VkGraphicsPipeline depthStencilState.
	[
	self assert: state depthTestEnable equals: 1.
	self assert: state depthWriteEnable equals: 1.
	self assert: state depthCompareOp equals: VkCompareOp less.
	self assert: state stencilTestEnable equals: 0.
	self
		assert: (VkGraphicsPipeline depthStencilStateForPassTestingDepth: false)
		equals: nil ] ensure: [ state getHandle free ].
	asked := VkGraphicsPipeline depthStencilStateForPassTestingDepth: true.
	[ self assert: asked depthTestEnable equals: 1 ] ensure: [
		asked getHandle free ]
]

{ #category : 'tests - views' }
PVGraphicsTest >> testThePipelineViewNamesTheFixedStateEveryPipelineOfThisProjectIsCreatedWith [
	"A pipeline is opaque once the driver holds it, so what a reader opens it for is the state it
	 was created with. Every row but the two handles is read from this class's own builders and
	 constants — the stages from the syntax tree of the method that fills the stage run — so the
	 tab cannot name a state the code stopped asking for. A pipeline with no handle shows that
	 same fixed state, which is what makes the tab worth opening after destroy."

	| view valueOf |
	view := VkGraphicsPipeline new inspectorPipeline: SpPresenter new.
	valueOf := [ :name |
	           (view items detect: [ :each | each name = name ]) value ].
	self assert: (valueOf value: 'pipeline') equals: PVFactRow destroyedLabel.
	self assert: (valueOf value: 'layout') equals: PVFactRow destroyedLabel.
	self
		assert: VkGraphicsPipeline stageNames size
		equals: VkGraphicsPipeline shaderStagesPerPipeline.
	self
		assert: (valueOf value: 'shader stages')
		equals: (VkGraphicsPipeline rowValueSeparator join:
				 VkGraphicsPipeline stageNames).
	self
		assert: (valueOf value: 'set while recording')
		equals: (VkGraphicsPipeline rowValueSeparator join:
				 (VkGraphicsPipeline dynamicStatesSetWhileRecording collect: [ :each |
					  (VkDynamicState nameForValue: each) asString ])).
	self
		assert: (valueOf value: 'viewports')
		equals: VkGraphicsPipeline viewportsPerPipeline printString.
	self
		assert: (valueOf value: 'scissors')
		equals: VkGraphicsPipeline scissorsPerPipeline printString.
	self
		assert: (valueOf value: 'subpass drawn in')
		equals: VkGraphicsPipeline subpassThisPipelineDrawsIn printString.
	self
		assert: (valueOf value: 'vertex stride')
		equals: VkGraphicsPipeline vertexBindingDescriptions first stride printString.
	self
		assert: (valueOf value: 'vertex attributes')
		equals: VkGraphicsPipeline vertexAttributeDescriptions size printString
]

{ #category : 'tests' }
PVGraphicsTest >> testThePipelineViewOfTheOffscreenTriangleIsLiveOnThisMachineAndDestroyedAfterwards [
	"A real pipeline exercises the two rows the fixed state does not cover: the pipeline handle
	 and the layout it owns. The offscreen scene builds one with no window, and the pipeline
	 object is kept past the teardown — the scene nils its slot — so the same view then says
	 destroyed on both while every other row reads as it did."

	| pipeline rowsOf live destroyed |
	pipeline := nil.
	live := nil.
	rowsOf := [ :aPipeline |
	          ((aPipeline inspectorPipeline: SpPresenter new) items collect: [
		           :each | each name -> each value ]) asArray ].
	self renderedOffscreenTriangleDo: [ :scene |
		pipeline := scene pipeline.
		live := rowsOf value: pipeline ].
	destroyed := rowsOf value: pipeline.
	self
		assert: (live detect: [ :each | each key = 'pipeline' ]) value
		equals: PVFactRow liveLabel.
	self
		assert: (live detect: [ :each | each key = 'layout' ]) value
		equals: PVFactRow liveLabel.
	#( 'pipeline' 'layout' ) do: [ :each |
		self
			assert: (destroyed detect: [ :row | row key = each ]) value
			equals: PVFactRow destroyedLabel ].
	self
		assert: (destroyed reject: [ :each |
				 #( 'pipeline' 'layout' ) includes: each key ])
		equals: (live reject: [ :each |
				 #( 'pipeline' 'layout' ) includes: each key ])
]

{ #category : 'tests - scenes' }
PVGraphicsTest >> testThePixelRuleViewNamesWhereItLooksAndWhereItsPredicateWasWritten [
	"The rule's own view, built through the presenter builder as the inspector builds it. The
	 last row names the method the predicate block was written in, which is how a reader of one
	 rule finds the list it came from — here, this test itself."

	| rule rows |
	rule := PVPixelRule
		        at: 7 @ 9
		        saying: 'cleared'
		        satisfiedBy: [ :pixel | pixel last = 0 ].
	rows := (rule inspectorRule: SpPresenter new) items collect: [ :each |
		        each name -> each value ].
	self assert: (rows includes: 'point' -> '(7@9)').
	self assert: (rows includes: 'rule' -> 'cleared').
	self assert: (rows includes:
			 'written in'
			 -> '#testThePixelRuleViewNamesWhereItLooksAndWhereItsPredicateWasWritten')
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testThePlacedPairReadsFiveAttributesAndOneUniformMatrixAndNothingPushed [
	"Read from the words of the module: a position, a normal and a colour of a vertex, a place and
	 a heading of an instance, and the camera's matrix in a uniform buffer. The fragment half is
	 the lit F's own."

	| vertex |
	vertex := PVSpirvValidator on: PVPlacedLitFShaders vertexShaderBytes.
	self assert: PVPlacedLitFShaders instanceComponents equals: #( 3 2 ).
	self
		assert: (vertex variableCountInStorageClass: SpvStorageClass input)
		equals: 5.
	self
		assert: (vertex variableCountInStorageClass: SpvStorageClass uniform)
		equals: 1.
	self
		assert: (vertex variableCountInStorageClass: SpvStorageClass pushConstant)
		equals: 0.
	self assert: PVPlacedLitFShaders pushConstantByteCount equals: 0.
	self
		assert: PVPlacedLitFShaders fragmentShaderBytes
		equals: PVLitFShaders fragmentShaderBytes
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testTheRulesOfTheCircleHoldEachProbeToTheColourOfItsOwnLetter [
	"Asked of the turning letters, where the turn of one letter says nothing of another's. A
	 probe comes before the gaps, and a gap is held to the clear colour."

	| scene extent |
	scene := PVOffscreenTurningLetterCircleScene new.
	extent := PVOffscreenLetterCircleScene exampleExtent.
	PVOffscreenLetterCircleScene gateTurns do: [ :angle |
		| projected placements probes rules |
		scene turn: angle.
		projected := scene projectedOn: extent.
		placements := scene drawing placementsAtTurn: angle.
		{ true. false } do: [ :depth |
			probes := (projected faceProbesTestingDepth: depth)
			          , (projected overlapProbesTestingDepth: depth).
			rules := scene predictedRulesOn: extent testingDepth: depth.
			self assert: rules size equals: probes size + projected gapProbes size.
			probes with: (rules first: probes size) do: [ :probe :rule |
				| colour |
				colour := scene drawing
					          litColourOf: probe face
					          atTurn: (placements at: probe letterIndex) turn.
				self assert: rule position equals: probe pixel.
				self assert: (rule holdsFor: (colour first: 3) , #( 255 )).
				self deny: (rule holdsFor: #( 0 0 0 0 )) ].
			(rules allButFirst: probes size) with: projected gapProbes do: [ :rule :pixel |
				self assert: rule position equals: pixel.
				self assert: rule description equals: 'cleared' ] ] ]
]

{ #category : 'tests - scenes' }
PVGraphicsTest >> testTheSharedSceneHoldsTheDevicePlumbingAndTheTriangleKeepsItsGeometry [
	"Where Point 4 put each half of a scene. Every slot a device object lives in, and the
	 methods that build, report and release them, belong to PVVertexScene; where the scene is
	 presented belongs to PVWindowScene or PVOffscreenScene; what is drawn belongs to a
	 PVDrawing. PVTriangleScene is left holding only the helpers the tests send, forwarding to
	 the triangle's drawing."

	self assert: PVTriangleScene superclass equals: PVVertexScene.
	#( #ctx #renderPass #commandPool #commandBuffer #vertexShaderModule
	   #fragmentShaderModule #pipeline #vertexBuffer #drawing ) do: [ :each |
		self assert: (PVVertexScene instVarNames includes: each) ].
	self assertEmpty: PVTriangleScene instVarNames.
	#( #initializeCtx:renderPass: #waitForIdleGpu #destroy #destroyPresentation
	   #lifecycleReport ) do: [ :each |
		self assert: (PVVertexScene includesSelector: each) ].
	{ PVWindowScene. PVOffscreenScene } do: [ :each |
		self assert: each superclass equals: PVVertexScene ].
	#( #vertexPositionAt: #vertexColourAt: #centroidPosition ) do: [ :each |
		self assert: (PVTriangleDrawing includesSelector: each).
		self deny: (PVVertexScene includesSelector: each).
		self deny: (PVTriangleScene includesSelector: each) ].
	self assert: PVTriangleScene drawingClass equals: PVTriangleDrawing.
	self assert: (PVVertexScene class >> #drawingClass) isSubclassResponsibility.
	self assert: (PVDrawing >> #vertexBytes) isSubclassResponsibility
]

{ #category : 'tests - geometry' }
PVGraphicsTest >> testTheSolidFIsSixteenQuadsOfTwoTrianglesEach [
	"The flat F is three rectangles — the column, the top rung and the middle rung. Extruded,
	 that is a front and a back face for each, and ten faces around the outline, so sixteen
	 quads, thirty-two triangles and ninety-six vertices."

	| f |
	f := PVLetterF new.
	self assert: f quadCount equals: 16.
	self assert: f faces size equals: f quadCount.
	self assert: f vertexCount equals: 96.
	self assert: f triangleCount equals: 32
]

{ #category : 'tests - geometry' }
PVGraphicsTest >> testTheSolidFSpansTheLessonsBoxInEachAxis [
	"The lesson's F is a hundred wide and a hundred and fifty tall, with the origin at its top
	 left, and this one is thirty deep."

	| f coordinates |
	f := PVLetterF new.
	coordinates := (1 to: 3) collect: [ :axis |
		               f faces flatCollect: [ :face |
			               face corners collect: [ :corner | corner at: axis ] ] ].
	self assert: (coordinates first) min equals: 0.0.
	self assert: (coordinates first) max equals: 100.0.
	self assert: (coordinates second) min equals: 0.0.
	self assert: (coordinates second) max equals: 150.0.
	self assert: (coordinates third) min equals: 0.0.
	self assert: (coordinates third) max equals: PVLetterF thickness
]

{ #category : 'tests - geometry' }
PVGraphicsTest >> testTheSolidFWritesSixFloatsPerVertex [
	"What the vertex buffer holds: a position and a colour per vertex, in the order the vertex
	 attributes are declared, so the first six floats are the first corner of the first face
	 and its colour."

	| f floats |
	f := PVLetterF new.
	floats := f vertexFloats.
	self
		assert: floats size
		equals: f vertexCount * PVLetterF floatsPerVertex.
	self
		assert: (floats first: 3)
		equals: f faces first corners first.
	self
		assert: (floats copyFrom: 4 to: 6)
		equals: f faces first colour
]

{ #category : 'tests - geometry' }
PVGraphicsTest >> testTheSolidViewsShowEveryFaceAndTheCounts [
	"Both views of the solid are built the way the inspector builds them, through the presenter
	 builder. A column block runs once per drawn row, so each one is sent a row by hand."

	| f facesPresenter solidPresenter names |
	f := PVLetterF new.
	facesPresenter := (StInspectionContext new
		                   inspectedObject: f;
		                   methodSelector: #inspectorFaces:;
		                   yourself) basicNewInspectionPresenter:
			                  (SpPresenterBuilder newApplication: SpApplication new).
	self assert: facesPresenter items size equals: f quadCount.
	self
		assert: (facesPresenter columns second evaluation value:
				 facesPresenter items first)
		equals: f faces first colour printString.
	solidPresenter := (StInspectionContext new
		                   inspectedObject: f;
		                   methodSelector: #inspectorSolid:;
		                   yourself) basicNewInspectionPresenter:
			                  (SpPresenterBuilder newApplication: SpApplication new).
	names := solidPresenter columns first evaluation.
	self
		assert: (solidPresenter columns second evaluation value:
				 (solidPresenter items detect: [ :each |
					  (names value: each) = 'Vertices' ]))
		equals: f vertexCount printString
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testTheSteepTurnSqueezesTheFrontColumnIntoAStripTheTextureIsAveragedOver [
	"The steep render's one probe reads the small levels only if the front of the column is so
	 narrow that a pixel spans more texels than a level below firstUniformLevel holds."

	| scene projected left right |
	scene := PVOffscreenSteepTexturedFScene new.
	projected := PVProjectedLetterF
		             letter: scene letterF
		             matrix: scene matrix
		             extent: PVOffscreenSteepTexturedFScene exampleExtent.
	left := projected pixelOf: #( 0.0 75.0 0.0 ).
	right := projected pixelOf: { PVLetterF thickness asFloat. 75.0. 0.0 }.
	self assert:
		PVCheckerTexture extent x / (right x - left x max: 1)
		>= (2 raisedTo: PVCheckerTexture firstUniformLevel).
	self
		assert: ((projected visibleHitAt: (projected pixelOf: scene meanProbePosition)
				  testingDepth: true) recordingIndex)
		equals: 1
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testTheSteeredSceneIsSeenFromTheOrbitItsMouseTurnsOnThisMachine [
	"The letters stand still and the frames do not move the camera: only the watcher does, and the
	 next frame's matrix is the one of the orbit it turned."

	| scene watcher |
	watcher := PVWindowSteeredLetterCircleScene newWatcher.
	scene := self
		         windowScene: PVWindowSteeredLetterCircleScene
		         contextFrom: [ :extensions |
			         VkContext graphicsContextForExtensions: extensions ]
		         do: [ :live |
			         | written |
			         written := [
			                    live renderFrame.
			                    live descriptors uniformBuffer copyToByteArray ].
			         live followWatcher: watcher.
			         self assert: written value equals: written value.
			         watcher handleEvent:
				         (self mouseButton: 1 event: OSMouseButtonPressEvent at: 0 @ 0).
			         watcher handleEvent: (OSMouseMoveEvent new position: 50 @ 30).
			         self
				         assert: written value
				         equals: (watcher orbit cameraOfAspectRatio: live aspectRatio)
						         viewProjection pushConstantBytes ].
	self assertCircleWindowScene: scene draws: 3
]

{ #category : 'tests - window' }
PVGraphicsTest >> testTheSurfaceViewNamesWhatTheDriverOffersForThisWindowOnThisMachine [
	"What only a real surface can exercise: the rows that query the driver. They must agree with
	 what the surface itself answers, the state must be the live one, and reading the view twice
	 must answer the same rows, which is what says the queries free their blocks and leave the
	 surface alone. The surface object is kept past the teardown — the scene nils its slot — so
	 the same view on the same object then reports the destroyed state."

	| surface rowsOf |
	surface := nil.
	PVHelloTriangleScene displayAvailable ifFalse: [
		^ self skip: PVHelloTriangleScene displayUnavailableReason ].
	rowsOf := [ :aSurface |
	          ((aSurface inspectorSurface: SpPresenter new) items collect: [ :each |
		           each name -> each value ]) asArray ].
	self windowSceneDo: [ :aScene :backendWindow |
		| rows valueOf capabilities |
		surface := aScene surface.
		rows := rowsOf value: surface.
		self assert: rows equals: (rowsOf value: surface).
		valueOf := [ :name | (rows detect: [ :each | each key = name ]) value ].
		capabilities := surface capabilities.
		self assert: (valueOf value: 'surface') equals: PVFactRow liveLabel.
		self
			assert: (valueOf value: 'formats offered')
			equals: surface formats size printString.
		self
			assert: (valueOf value: 'preferred format')
			equals: (surface preferredFormat formatRows at: #formatName).
		self
			assert: (valueOf value: 'images the swapchain asks for')
			equals: capabilities swapchainImageCount printString.
		self
			assert: (valueOf value: 'current extent')
			equals: (capabilities surfaceRows at: #currentExtent) printString ].
	self
		assert:
		((rowsOf value: surface) detect: [ :each | each key = 'surface' ]) value
		equals: PVFactRow destroyedLabel
]

{ #category : 'tests - views' }
PVGraphicsTest >> testTheSurfaceViewOpensOnASurfaceWithNoHandleAndAsksTheDriverNothing [
	"A destroyed surface is what a reader opens after a window run, and the only surface a
	 machine with no display can build at all. The view must still name the state and the
	 format this project renders in, and it must ask the driver nothing: a query through a
	 nil handle is a segmentation fault rather than a failing test, so the rows that need the
	 driver are absent instead of empty."

	| view valueOf names |
	view := VkSurface new inspectorSurface: SpPresenter new.
	names := view items collect: [ :each | each name ].
	valueOf := [ :name |
	           (view items detect: [ :each | each name = name ]) value ].
	self assert: (valueOf value: 'surface') equals: PVFactRow destroyedLabel.
	self
		assert: (valueOf value: 'format this project renders in')
		equals: (VkFormat nameForValue: VkSurface formatRenderedIn) asString.
	self deny: (names includes: 'formats offered').
	self deny: (names includes: 'preferred format')
]

{ #category : 'tests - window' }
PVGraphicsTest >> testTheSwapchainViewNamesWhatTheDriverGaveThisWindowOnThisMachine [
	"What only a real swapchain can exercise: the rows for what the driver handed back. They must
	 agree with the swapchain's own accessors and with the scene's report of it, and reading the
	 view must leave the swapchain alone. The swapchain object is kept past the teardown — the
	 scene nils its slot — so the same view then shows the destroyed state with the format, the
	 extent and the image count it kept, and no row for the views it dropped."

	| swapchain rowsOf rows |
	swapchain := nil.
	PVHelloTriangleScene displayAvailable ifFalse: [
		^ self skip: PVHelloTriangleScene displayUnavailableReason ].
	rowsOf := [ :aSwapchain |
	          ((aSwapchain inspectorSwapchain: SpPresenter new) items collect: [
		           :each | each name -> each value ]) asArray ].
	self windowSceneDo: [ :aScene :backendWindow |
		| valueOf |
		swapchain := aScene swapchain.
		rows := rowsOf value: swapchain.
		self assert: rows equals: (rowsOf value: swapchain).
		valueOf := [ :name | (rows detect: [ :each | each key = name ]) value ].
		self assert: (valueOf value: 'swapchain') equals: PVFactRow liveLabel.
		self
			assert: (valueOf value: 'format')
			equals: aScene swapchainFormatName.
		self assert: (valueOf value: 'extent') equals: swapchain extent printString.
		self
			assert: (valueOf value: 'images')
			equals: swapchain imageCount printString.
		self
			assert: (valueOf value: 'image views')
			equals: swapchain imageViews size printString ].
	rows := rowsOf value: swapchain.
	self
		assert: (rows detect: [ :each | each key = 'swapchain' ]) value
		equals: PVFactRow destroyedLabel.
	self assert: (rows anySatisfy: [ :each | each key = 'format' ]).
	self assert: (rows anySatisfy: [ :each | each key = 'images' ]).
	self deny: (rows anySatisfy: [ :each | each key = 'image views' ])
]

{ #category : 'tests - views' }
PVGraphicsTest >> testTheSwapchainViewOpensOnASwapchainThatWasNeverCreated [
	"A swapchain needs a surface, so a machine with no display can only build one that was never
	 created. The view must still name the state and the two rules creation follows — the present
	 mode and how many images are asked for beyond the surface minimum — and must leave out the
	 rows whose slot is empty rather than show a row with nothing in it."

	| view valueOf names |
	view := VkSwapchain new inspectorSwapchain: SpPresenter new.
	names := view items collect: [ :each | each name ].
	valueOf := [ :name |
	           (view items detect: [ :each | each name = name ]) value ].
	self assert: (valueOf value: 'swapchain') equals: PVFactRow destroyedLabel.
	self
		assert: (valueOf value: 'present mode')
		equals: (VkSwapchain presentModeNameFor: VkRenderConfig presentModeFifo).
	self
		assert: (valueOf value: 'images asked for beyond the surface minimum')
		equals: VkSwapchain imagesBeyondMinimum printString.
	self deny: (names includes: 'format').
	self deny: (names includes: 'extent').
	self deny: (names includes: 'images').
	self deny: (names includes: 'image views')
]

{ #category : 'tests - texture' }
PVGraphicsTest >> testTheTextureBytesAreTheTexelsRowByRowRedFirst [
	| texture bytes |
	texture := PVCheckerTexture new.
	bytes := texture bytes.
	self assert: (bytes copyFrom: 1 to: 4) asArray equals: (texture texelAt: 0 @ 0).
	self
		assert: (bytes copyFrom: 32 * 4 + 1 to: 32 * 4 + 4) asArray
		equals: (texture texelAt: 32 @ 0).
	self
		assert: (bytes copyFrom: 256 * 32 * 4 + 1 to: 256 * 32 * 4 + 4) asArray
		equals: (texture texelAt: 0 @ 32)
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testTheTextureViewOfASceneSaysWhatItsDrawingSamplesAndThatAReleasedSceneSamplesNothing [
	"A scene whose drawing samples nothing binds no set; a scene not yet built or already
	 released holds no descriptors, and the view says so rather than failing."

	| scene rows |
	scene := PVOffscreenTexturedFScene new.
	rows := (scene inspectorTexture: SpPresenter new) items.
	self assert: rows size equals: 1.
	self assert: rows first value equals: PVVertexScene releasedLabel.
	scene instVarNamed: #descriptors put: PVNoDescriptors new.
	rows := (scene inspectorTexture: SpPresenter new) items.
	self assert: (rows detect: [ :each | each name = 'Set layouts' ]) value equals: '0'.
	self assert: (rows detect: [ :each | each name = 'Mip chain' ]) value equals: 'true'
]

{ #category : 'tests - texture' }
PVGraphicsTest >> testTheTextureViewsStateTheCheckerAndShowItReadFromTheTexture [
	"The Texture tab states the extent, the squares, the full chain and the three colours; the
	 Picture tab shows the full-size level, each pixel read from the texel it stands for."

	| texture rows form |
	texture := PVCheckerTexture new.
	rows := (texture inspectorTexture: SpPresenter new) items.
	self
		assert: (rows collect: [ :each | each name ]) asArray
		equals: #( 'Extent' 'Squares a side' 'Texels a square side' 'Mip levels of a full chain' 'Light colour' 'Dark colour' 'Mean colour' 'First level holding only the mean' ).
	self assert: rows first value equals: '(256@256)'.
	self assert: (rows at: 7) value equals: '#(215 150 175)'.
	form := (texture inspectorPicture: SpPresenter new) image.
	self assert: form extent equals: PVCheckerTexture extent.
	self assert: ((form colorAt: 40 @ 3) red * 255) rounded equals: 200.
	self assert: ((form colorAt: 3 @ 3) green * 255) rounded equals: 230
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testTheTexturedDepthProbeSeesOppositeSquaresOnTheNearAndTheFarFace [
	"The control is only worth reading if the two faces under the probe predict different
	 colours: half a square below the middle of the column they do, where at the middle both
	 sit on the edge between two rows."

	| scene projected probe near far texture |
	scene := PVOffscreenTexturedFScene new.
	projected := PVProjectedLetterF
		             letter: scene letterF
		             matrix: scene matrix
		             extent: PVOffscreenTexturedFScene exampleExtent.
	probe := projected pixelOf: scene overlapFrontPosition.
	near := projected visibleHitAt: probe testingDepth: true.
	far := projected visibleHitAt: probe testingDepth: false.
	texture := PVCheckerTexture new.
	self assert: near recordingIndex equals: 1.
	self assert: far recordingIndex equals: 4.
	self
		deny: (texture colourAtUV: near textureCoordinates)
		equals: (texture colourAtUV: far textureCoordinates)
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testTheTexturedDrawingSamplesTheCheckerboardThroughOneSetOfOneLayoutOnThisMachine [
	"The checkerboard reaches the device as an image of every level the device can build, a
	 sampler over them, and a set of one combined image sampler at the binding the fragment half
	 reads; destroy hands everything back."

	| context descriptors |
	context := VkContext offscreenGraphicsContext.
	[
	descriptors := PVTexturedFDrawing new descriptorsOn: context.
	[
	self assert: descriptors setLayouts size equals: 1.
	self
		assert: descriptors levelCount
		equals: (VkImage
				 levelsToSample: PVCheckerTexture extent
				 format: PVCheckerTexture format
				 on: context physicalDevice).
	self
		assert: descriptors hasMipChain
		equals: descriptors levelCount = PVCheckerTexture levelCount ] ensure: [
		descriptors destroy ].
	self assert: (descriptors lifecycleReport allSatisfy: [ :each |
			 each value = PVVertexScene releasedLabel ]) ] ensure: [
		context destroy ]
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testTheTexturedDrawingUploadsFiveFloatsAVertexAndDrawsWithTheTexturedPair [
	| drawing |
	drawing := PVTexturedFDrawing new.
	self assert: PVTexturedFDrawing shaders equals: PVTexturedFShaders.
	self
		assert: drawing vertexBytes size
		equals: PVTexturedFDrawing vertexDataSize.
	self
		assert: PVTexturedFDrawing vertexDataSize
		equals: drawing vertexCount * PVLetterF texturedFloatsPerVertex
			* PVDrawing bytesPerFloat.
	self
		assert: (Float fromIEEE32Bit:
				 (drawing vertexBytes
					  unsignedLongAt: 4 * PVDrawing bytesPerFloat + 1
					  bigEndian: false))
		equals: 0.0.
	self assert: drawing usesDepth
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testTheTexturedFDrawsFramesInAWindowAndReleasesEverythingOnThisMachine [
	"The checkerboard reaches a swapchain too: the set is bound inside the frame the window
	 records, and the texture is released with the scene."

	| scene |
	scene := self texturedFWindowSceneDo: [ :live |
		         3 timesRepeat: [ live renderFrame ].
		         self assert: live framesDrawn equals: 3 ].
	self assert: (scene lifecycleReport allSatisfy: [ :each |
			 (PVWindowTexturedFScene unownedSlotNames includes: each key) or: [
				 each value = PVVertexScene releasedLabel ] ])
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testTheTexturedFOffscreenRenderKeepsEveryOneOfItsPixelRulesOnThisMachine [
	"The checkerboard reaches each front face the right way round, the notches stay clear, and
	 the near face wins the depth probe."

	| context |
	context := VkContext offscreenGraphicsContext.
	[
	self rendered: PVOffscreenTexturedFScene on: context testingDepth: true do: [ :scene |
		self assert: scene pixelRules size equals: 9.
		scene pixelRules do: [ :rule |
			self
				assert: (rule holdsFor: (scene pixelAt: rule position))
				description: rule description , ' at ' , rule position printString ] ] ] ensure: [ context destroy ]
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testTheTexturedPairReadsAPositionAndATextureCoordinateAndSamplesOneTexture [
	"The attribute after the position is the texture coordinate, and the pair carries no
	 colour: it refuses the colour width it would otherwise inherit from the coloured pair."
	| rows |
	self assert: PVTexturedFShaders positionComponents equals: 3.
	self assert: PVTexturedFShaders textureCoordinateComponents equals: 2.
	self
		assert: PVTexturedFShaders attributeComponents last
		equals: PVTexturedFShaders textureCoordinateComponents.
	self
		should: [ PVTexturedFShaders colourComponents ]
		raise: ShouldNotImplement.
	self
		assert: PVTexturedFShaders pushConstantByteCount
		equals: PVMat4 byteCount.
	rows := (PVTexturedFShaders shaderRows collect: [ :each |
		         each name -> each value ]) asDictionary.
	self assert: (rows at: 'Vertex inputs') equals: '2'.
	self assert: (rows at: 'Vertex outputs') equals: '2'.
	self assert: (rows at: 'Fragment inputs') equals: '1'.
	self assert: (rows at: 'Sampled textures') equals: '1'
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testTheTexturedRulesNameBothColoursOnEveryFrontFaceTheDepthProbeAndTheNotches [
	"Without a target, the rules are read through a projection of the example extent: two
	 squares of each front face, one of each colour, the depth probe and the two notches. Every
	 square probe stands well inside its square, so filtering cannot blend in a neighbour."

	| rules |
	rules := PVOffscreenTexturedFScene new
		         predictedRulesOn: PVOffscreenTexturedFScene exampleExtent
		         testingDepth: true.
	self assert: rules size equals: 9.
	self
		assert: (rules count: [ :each | each description = 'cleared' ])
		equals: 2.
	self
		assert: ((rules collect: [ :each | each description ]) count: [ :each |
				 each includesSubstring: PVCheckerTexture lightColour printString ])
		equals: 4
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testTheTexturedWindowSceneTurnsTheCheckerboardedFAndHandsItsBoundedLoopToTheWatcher [
	"The textured window scene is the turning F with another drawing and another title; its
	 bounded run is the F's own, so the OS close button stops it like every other."

	self assert: PVWindowTexturedFScene superclass equals: PVWindowColouredFScene.
	self assert: PVWindowTexturedFScene drawingClass equals: PVTexturedFDrawing.
	self deny: PVWindowTexturedFScene windowTitle = PVWindowColouredFScene windowTitle.
	self assert: ((PVWindowTexturedFScene class >> #turnTheTexturedF) sendsSelector: #run).
	self
		assert: (PVWindowTexturedFScene class lookupSelector: #turnTheFWith:)
		equals: PVWindowColouredFScene class >> #turnTheFWith:
]

{ #category : 'tests - drawings' }
PVGraphicsTest >> testTheTriangleDrawingStatesItsVerticesItsShadersAndNoDepth [
	"What a scene asks of what it draws. The triangle is three vertices of two position and
	 three colour floats, built from the GLSL pair's declared layout, the third one blue at the
	 apex; it pushes no matrix, so it needs no depth attachment either."

	| drawing |
	drawing := PVTriangleDrawing new.
	self assert: PVTriangleDrawing shaders equals: PVGlslTriangleShaders.
	self assert: drawing vertexCount equals: 3.
	self assert: drawing vertexBytes size equals: PVTriangleDrawing vertexDataSize.
	self
		assert: PVTriangleDrawing vertexDataSize
		equals: 3 * PVTriangleDrawing floatsPerVertex * PVDrawing bytesPerFloat.
	self assert: (drawing vertexPositionAt: 3) equals: #( 0.0 -0.5 ).
	self assert: (drawing vertexColourAt: 3) equals: #( 0.0 0.0 1.0 ).
	self assert: drawing centroidPosition equals: #( 0.0 0.16666666666666666 ).
	self deny: drawing usesDepth
]

{ #category : 'tests' }
PVGraphicsTest >> testTheTriangleDrawsInItsOwnProcessUntilTheOSClose [
	"renderTriangle behaves as turnTheF does: the live scene comes back at once, the window
	 stays open with nothing but the close button to stop it, and the run that stops releases
	 the scene and the window. The wait is on the window because it is released last."

	| scene |
	scene := PVHelloTriangleScene renderTriangle.
	[
	self assert: scene pipeline notNil.
	self assert: self watchedWindows size equals: 1.
	self pressCloseOnEveryWatchedWindow.
	self assert: (self waitUntil: [ self watchedWindows isEmpty ]).
	self assert: scene pipeline isNil ] ensure: [
		self pressCloseOnEveryWatchedWindow ]
]

{ #category : 'tests - letter F' }
PVGraphicsTest >> testTheTurnViewSaysWhereInTheRevolutionTheSceneStandsOnThisMachine [
	"The window scene's own view, built through the presenter builder as the inspector builds
	 it. The turn it reports is the one the next frame pushes, so a reader who draws a frame
	 and opens the view again sees the degrees move; and the view reads slots only, so opening
	 it draws nothing."

	self colouredFWindowSceneDo: [ :scene |
		| before rows |
		scene renderFrame.
		before := scene framesDrawn.
		rows := (scene inspectorTurn: SpPresenter new) items collect: [ :each |
			        each name -> each value ].
		self assert: (rows includes:
				 'frames drawn' -> scene framesDrawn printString).
		self assert: (rows anySatisfy: [ :each |
				 each key = 'turn in degrees' ]).
		self assert: (rows anySatisfy: [ :each |
				 each key = 'frames in a revolution' and: [
					 each value = scene class exampleFrameCount printString ] ]).
		self assert: scene framesDrawn equals: before ]
]

{ #category : 'tests - letter F' }
PVGraphicsTest >> testTheTurningFDrawsIntoEverySwapchainImageOnThisMachine [
	"The window path of the F, against a real window: drawing more frames than the swapchain
	 has images must acquire every image at least once, which is what says the acquire, submit
	 and present cycle is a cycle. The pass carries a depth attachment, there is one depth
	 image behind all the framebuffers, and the matrix the scene pushes turns with the frame
	 count, so a frame counter left unincremented shows up here as a still picture."

	PVHelloTriangleScene displayAvailable ifFalse: [
		^ self skip: PVHelloTriangleScene displayUnavailableReason ].
	self colouredFWindowSceneDo: [ :scene |
		| acquired firstTurn |
		firstTurn := scene turn.
		acquired := Set new.
		1 to: scene swapchain imageCount * 2 + 1 do: [ :frame |
			acquired add: scene renderFrame ].
		self assert: acquired size equals: scene swapchain imageCount.
		self assert: scene renderPass hasDepthAttachment.
		self deny: scene depthImage isNil.
		self assert: firstTurn equals: 0.0.
		self deny: scene turn = firstTurn ]
]

{ #category : 'tests' }
PVGraphicsTest >> testTheTurningFTurnsInItsOwnProcessUntilTheOSClose [
	"turnTheF hands back the live scene at once and keeps turning the F in a process of its
	 own, so the image stays usable while the window is open. Only the close button stops it,
	 and the run that stops releases the scene and the window itself. The wait is on the
	 window because it is released last, after the scene and the context."

	| scene |
	scene := PVWindowColouredFScene turnTheF.
	[
	self assert: scene pipeline notNil.
	self assert: (self waitUntil: [ scene framesDrawn > 0 ]).
	self assert: self watchedWindows size equals: 1.
	self pressCloseOnEveryWatchedWindow.
	self assert: (self waitUntil: [ self watchedWindows isEmpty ]).
	self assert: scene pipeline isNil ] ensure: [
		self pressCloseOnEveryWatchedWindow ]
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testTheTurningLettersDrawFramesInAWindowAndReleaseEverythingOnThisMachine [
	| scene contents |
	contents := OrderedCollection new.
	scene := self
		         windowScene: PVWindowTurningLetterCircleScene
		         contextFrom: [ :extensions |
			         VkContext graphicsContextForExtensions: extensions ]
		         do: [ :live |
			         3 timesRepeat: [
				         live renderFrame.
				         contents add: live descriptors placementBuffer copyToByteArray ] ].
	self assertCircleWindowScene: scene draws: 3.
	self assert: contents asSet size equals: 3
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testTheTurningLettersKeepTheirPixelRulesOnThisMachine [
	"The headings of a turned frame reach the shader letter by letter: a heading read for the
	 wrong letter shows a wrong face or a wrong brightness. Every letter shows a face the rules
	 name at each turn of the gate."

	| context |
	context := VkContext offscreenGraphicsContext.
	[
	self
		rendered: PVOffscreenTurningLetterCircleScene
		on: context
		testingDepth: true
		do: [ :scene |
			PVOffscreenTurningLetterCircleScene gateTurns do: [ :angle |
				| probes |
				scene turn: angle.
				scene renderOnce.
				probes := (scene projectedOn: scene target extent) faceProbesTestingDepth: true.
				self
					assert: (probes collect: [ :each | each letterIndex ]) asSet size
					equals: PVLetterCircleDrawing letterCount.
				self assertEveryPixelRuleOf: scene ] ] ] ensure: [ context destroy ]
]

{ #category : 'tests - letter circle' }
PVGraphicsTest >> testTheTurningLettersStartATenthOfATurnApartAndKeepTheirSpeeds [
	| still turnsBeyond |
	still := PVLetterCircleDrawing new placementsAtTurn: 0.
	turnsBeyond := [ :radians |
	               (PVTurningLetterCircleDrawing new placementsAtTurn: radians)
		               with: still
		               collect: [ :turning :each |
		               (turning turn - each turn / Float twoPi roundTo: 1.0e-4) ] ].
	(turnsBeyond value: 0) with: #( 0.0 0.1 0.2 0.3 0.4 ) do: [ :one :other |
		self assert: (one closeTo: other precision: 1.0e-6) ].
	(turnsBeyond value: Float twoPi / 100)
		with: #( 0.01 0.08 0.22 0.29 0.43 )
		do: [ :one :other | self assert: (one closeTo: other precision: 1.0e-6) ]
]

{ #category : 'tests' }
PVGraphicsTest >> testTheUnboundedAcquireIsTheBoundedAcquireWithTheUnboundedTimeout [
	"An acquire is a plain uFFI call, so a wait inside it blocks the whole virtual machine and
	 takes the image's user interface down with it: on 4 November an unbounded acquire in a
	 present loop froze the image for minutes. A caller that renders frames needs a bounded
	 wait, so the bounded selector is the one that reaches the driver and the unbounded one
	 delegates to it with Vk noTimeout. One acquire, and the senders that were there before
	 keep the behaviour they had."

	| unbounded bounded driverSelector |
	unbounded := VkSwapchain >> #acquireNextImage:fence:.
	bounded := VkSwapchain >> #acquireNextImage:fence:timeout:.
	driverSelector := #acquireNextImageKHR:swapchain:timeout:semaphore:fence:imageIndex:.
	self assert: (bounded sendsSelector: driverSelector).
	self deny: (unbounded sendsSelector: driverSelector).
	self assert: (unbounded sendsSelector: #acquireNextImage:fence:timeout:).
	self assert: (unbounded sendsSelector: #noTimeout)
]

{ #category : 'tests - camera' }
PVGraphicsTest >> testTheWheelBringsTheCameraNearerAndNeverInsideTheLetters [
	| orbit start |
	orbit := PVCameraOrbit new.
	start := orbit radius.
	orbit zoomBy: 1.
	self assert: orbit radius < start.
	orbit zoomBy: -1.
	self assert: orbit radius equals: start.
	orbit zoomBy: 1000.
	self assert: orbit radius equals: PVCameraOrbit nearestRadius.
	self
		assert: PVCameraOrbit nearestRadius
		> (PVLetterCircleDrawing circleRadius + (PVLetterF new extent x / 2)
			 + PVCamera nearDistance).
	orbit zoomBy: -1000.
	self assert: orbit radius equals: PVCameraOrbit farthestRadius
]

{ #category : 'tests - letter F' }
PVGraphicsTest >> testTheWindowSceneTurnsTheFOneFullRevolutionOverItsFrames [
	"The window example turns the F once round the y axis and no more: the first frame draws
	 it square on, every frame after that turns a little further, and the frame after the last
	 one would be back where it started. A loop that turned by a fixed step would drift with
	 the frame count instead."

	| count turns |
	count := PVWindowColouredFScene exampleFrameCount.
	turns := (1 to: count) collect: [ :frame |
		         PVWindowColouredFScene turnForFrame: frame ofCount: count ].
	self assert: turns first equals: 0.0.
	self assert: turns asArray equals: turns asSortedCollection asArray.
	self assert: turns last < Float twoPi.
	self
		assert: (PVWindowColouredFScene turnForFrame: count + 1 ofCount: count)
		equals: Float twoPi
]

{ #category : 'tests - scenes' }
PVGraphicsTest >> testTheWindowScenesShareOnePresentationAndNameOnlyWhatTheyDraw [
	"The window plumbing lives once, in PVWindowScene: the surface, the swapchain, the frame
	 cycle, its release and the runs. Each concrete window scene names its drawing and its
	 title; the turning F adds its turn and its depth image."

	self assert: PVWindowScene superclass equals: PVVertexScene.
	{ PVHelloTriangleScene. PVWindowColouredFScene } do: [ :each |
		self assert: (each inheritsFrom: PVWindowScene).
		#( #renderFrame #initializeCtx:backendWindow: #destroyPresentation #surface #swapchain
		   #swapchainReport ) do: [ :selector |
			self deny: (each includesSelector: selector) ].
		#( #prepare:backendWindow: #exampleExtent #exampleFrameCount ) do: [ :selector |
			self deny: (each class includesSelector: selector) ] ].
	#( #renderFrame #initializeCtx:backendWindow: #destroyPresentation #surface #swapchain
	   #swapchainReport #inspectorSwapchain: #framesDrawn ) do: [ :selector |
		self assert: (PVWindowScene includesSelector: selector) ].
	self assert: PVHelloTriangleScene drawingClass equals: PVTriangleDrawing.
	self assert: PVWindowColouredFScene drawingClass equals: PVColouredFDrawing.
	self deny: (PVHelloTriangleScene allInstVarNames includes: #depthImage).
	self assert: (PVWindowColouredFScene instVarNames includes: #depthImage)
]

{ #category : 'tests' }
PVGraphicsTest >> testVertexDataSize [

	| data |
	data := PVHelloTriangleScene new buildVertexData.
	self assert: data size equals: 60
]

{ #category : 'tests' }
PVGraphicsTest >> testVertexLayoutAgreesWithTheVertexDataTheSceneUploads [
	"The declared vertex layout and the buffer the scene fills are two descriptions of the same
	 bytes, written in different classes. The stride must be the five floats per vertex the
	 scene uploads, and the colour must start where the two position floats end, or the shader
	 reads one vertex's colour as another's position and the triangle still renders."

	| binding colour |
	binding := VkGraphicsPipeline vertexBindingDescriptions first.
	colour := VkGraphicsPipeline vertexAttributeDescriptions second.
	self
		assert: binding stride
		equals:
		PVTriangleScene floatsPerVertex * PVTriangleScene bytesPerFloat.
	self
		assert: colour offset
		equals: VkGraphicsPipeline positionByteCount.
	self
		assert:
		VkGraphicsPipeline positionByteCount
		+ VkGraphicsPipeline colourByteCount
		equals: binding stride
]

{ #category : 'tests' }
PVGraphicsTest >> testVertexShaderBuilds [
	self
		assertValidSpirv: PVHelloTriangleScene new buildVertexShader
		description: 'PVHelloTriangleScene buildVertexShader'
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testWithoutTheDepthTestAPixelShowsTheLastFaceRecordedOverIt [
	"The turn sends the letter's depth towards its x axis, so behind the front of the column,
	 four fifths of the way across, stands the back of the column, both faces are hit. The
	 depth test keeps the nearer, the front, recorded first; without it the last face
	 recorded over the pixel wins, which is the back."

	| projected letter pixel hits |
	projected := self projectedTexturedF.
	letter := PVLetterF new.
	pixel := projected pixelOf: (letter frontFaces first pointAtTextureCoordinates: 0.5 @ 0.8).
	hits := projected hitsAt: pixel.
	self assert: (hits collect: [ :each | each recordingIndex ]) asArray equals: #( 1 4 ).
	self assert: (projected visibleHitAt: pixel testingDepth: true) recordingIndex equals: 1.
	self assert: (projected visibleHitAt: pixel testingDepth: false) recordingIndex equals: 4.
	self assert: hits first depth < hits last depth
]

{ #category : 'tests - letter F' }
PVGraphicsTest >> testWithoutTheDepthTestTheBackOfTheColumnCoversItsFront [
	"The control the depth test is read against. At the one probe where the turn puts the
	 column's front face straight in front of its back face, a pass that tests depth shows the
	 front colour and a pass that does not shows the back colour instead, because the back
	 faces are recorded after the front ones. A depth attachment that was never read would
	 paint the same picture both times."

	| probe depthTested |
	probe := nil.
	depthTested := nil.
	self renderedColouredFTestingDepth: true do: [ :scene |
		probe := scene pixelCoordinateOfWorldPosition: scene overlapFrontPosition.
		depthTested := scene pixelAt: probe ].
	self assert:
		(PVOffscreenColouredFScene
			 isPixel: depthTested
			 theColour: PVLetterF frontColumnColour).
	self renderedColouredFTestingDepth: false do: [ :scene |
		self
			assert: (scene pixelCoordinateOfWorldPosition: scene overlapFrontPosition)
			equals: probe.
		self assert: (PVOffscreenColouredFScene
				 isPixel: (scene pixelAt: probe)
				 theColour: PVLetterF backColumnColour) ]
]

{ #category : 'tests - textured F' }
PVGraphicsTest >> testWithoutTheDepthTestTheTexturedRenderShowsTheFarFaceAtTheDepthProbe [
	"The control: the same probe, the far face's square instead of the near one's. The rules of
	 this render drop a square probe the back faces cover close to an edge, but always keep the
	 depth probe."

	| context |
	context := VkContext offscreenGraphicsContext.
	[
	self rendered: PVOffscreenTexturedFScene on: context testingDepth: false do: [ :scene |
		| probe |
		probe := scene pixelCoordinateOfWorldPosition: scene overlapFrontPosition.
		self assert:
			(scene pixelRules anySatisfy: [ :rule | rule position = probe ]).
		scene pixelRules do: [ :rule |
			self
				assert: (rule holdsFor: (scene pixelAt: rule position))
				description: rule description , ' at ' , rule position printString ] ] ] ensure: [ context destroy ]
]

{ #category : 'running' }
PVGraphicsTest >> texturedFWindowSceneDo: aBlock [
	"A window scene of the textured F, on a context of its own, released before it is answered."

	^ self
		  windowScene: PVWindowTexturedFScene
		  contextFrom: [ :extensions |
			  VkContext graphicsContextForExtensions: extensions ]
		  do: aBlock
]

{ #category : 'private - helpers' }
PVGraphicsTest >> waitUntil: aBlock [
	"Poll with a Delay, never a busy loop: the forked window run sits below this process's
	 priority, so it only gets the processor while this one waits."

	| deadline |
	deadline := DateAndTime now + self windowRunPatience.
	[ aBlock value or: [ DateAndTime now > deadline ] ] whileFalse: [
		self windowRunPollInterval wait ].
	^ aBlock value
]

{ #category : 'private - helpers' }
PVGraphicsTest >> watchedWindows [
	^ OSWindow allInstances select: [ :window |
		  window isValid and: [
			  window eventHandler class == PVWindowCloseWatcher ] ]
]

{ #category : 'private - constants' }
PVGraphicsTest >> windowRunPatience [
	"Long enough for a forked window run to draw several frames at the display's rate, or to
	 release a scene, context and window after a close; short enough that a run that never
	 stops fails the test instead of hanging it."

	^ 5 seconds
]

{ #category : 'private - constants' }
PVGraphicsTest >> windowRunPollInterval [
	"About one frame at the display's rate, so a poll neither misses the state it waits for
	 by much nor wakes this process more often than the run can change it."

	^ 20 milliSeconds
]

{ #category : 'running' }
PVGraphicsTest >> windowScene: aSceneClass contextFrom: contextBlock do: aBlock [
	"Open a real window, build a scene of this class against it on the context the block answers
	 for the extensions the window needs, pass the scene to the last block, and answer the scene
	 once everything is released: scene, context, window, driver, each by its own ensure:,
	 because a raise that strands a live VkInstance or an SDL window still registered with the
	 driver resurfaces as a segfault on the next run with the validation layers off.

	 The caller builds the context because the coverage test counts a class as reached only from
	 a method that both names it and builds one."

	| attributes |
	attributes := PVWindowAttributes newVulkan.
	attributes
		title: aSceneClass windowTitle;
		extent: aSceneClass exampleExtent;
		windowCentered: true.
	^ PVVulkanDriver installDuring: [
		  | window |
		  window := OSWindow createWithAttributes: attributes.
		  [
		  | backendWindow context |
		  backendWindow := window backendWindow.
		  context := contextBlock value: backendWindow requiredInstanceExtensions.
		  [
		  | scene |
		  scene := aSceneClass prepare: context backendWindow: backendWindow.
		  [ aBlock value: scene ] ensure: [ scene destroy ].
		  scene ] ensure: [ context destroy ] ] ensure: [ window destroy ] ]
]

{ #category : 'running' }
PVGraphicsTest >> windowSceneDo: aBlock [
	"Open a real window, build a context and a scene against it, pass the scene and the
	 backend window to the block, and answer the scene once everything is released. The
	 teardown mirrors PVHelloTriangleScene class >> renderTriangle exactly: scene, context,
	 window, driver, each released by its own ensure:, because a raise that strands a live
	 VkInstance or an SDL window still registered with the driver resurfaces as a segfault on
	 the next run with the validation layers off. The scene is answered after teardown so a
	 test can assert on what destroy left behind."

	| attributes |
	attributes := PVWindowAttributes newVulkan.
	attributes
		title: PVHelloTriangleScene windowTitle;
		extent: PVHelloTriangleScene exampleExtent;
		windowCentered: true.
	^ PVVulkanDriver installDuring: [
		  | window |
		  window := OSWindow createWithAttributes: attributes.
		  [
		  | backendWindow context |
		  backendWindow := window backendWindow.
		  context := VkContext graphicsContextForExtensions:
			             backendWindow requiredInstanceExtensions.
		  [
		  | scene |
		  scene := PVHelloTriangleScene
			           prepare: context
			           backendWindow: backendWindow.
		  [ aBlock value: scene value: backendWindow ] ensure: [ scene destroy ].
		  scene ] ensure: [ context destroy ] ] ensure: [ window destroy ] ]
]
