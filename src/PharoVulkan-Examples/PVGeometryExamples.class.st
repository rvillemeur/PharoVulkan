"
Examples of the geometry the letter F scenes draw with: the matrices that place and turn it, and the solid itself with one of its faces.

Every one is pure object memory — no device is created and no window opens — so a click costs nothing and frees nothing. The matrices are the ones the scenes build: the orthographic projection of an example extent, a quarter turn about y, and the product that maps the F into clip space.
"
Class {
	#name : 'PVGeometryExamples',
	#superclass : 'Object',
	#category : 'PharoVulkan-Examples-Graphics',
	#package : 'PharoVulkan-Examples',
	#tag : 'Graphics'
}

{ #category : 'camera' }
PVGeometryExamples class >> cameraAnEighthRoundItsCircle [
	"One click: a camera an eighth of the way round its circle, looking down at the middle. The
	 Camera tab says where the eye stands and that its target lands in the middle of the picture.
	 Pure object memory."

	<sampleInstance>
	^ PVCamera
		  circlingAt: Float pi / 4.0
		  radius: 500.0
		  height: 150.0
		  aspectRatio: 1.0
]

{ #category : 'constants' }
PVGeometryExamples class >> exampleDepthRange [
	"How far the example projection reaches in front of and behind the origin, in world units.
	 A turned F of a hundred and fifty units reaches further than its own thickness, so the box
	 is deeper than the solid."

	^ 200.0
]

{ #category : 'textured F' }
PVGeometryExamples class >> faceHitAtTheDepthProbe [
	"One click: the face the textured gate's depth probe sees with depth tested, the front of
	 the column, with its depth and the texture coordinate the pixel falls on in the Hit tab."

	<sampleInstance>
	| projected |
	projected := self projectedLetterFTurnedASixth.
	^ projected
		  visibleHitAt:
		  (projected pixelOf: PVOffscreenTexturedFScene new overlapFrontPosition)
		  testingDepth: true
]

{ #category : 'examples' }
PVGeometryExamples class >> frontFaceOfTheColumn [
	"One click: the first face of the letter, the front of the column. Its normal points back at
	 the viewer, along negative z. Pure object memory."

	<sampleInstance>
	^ PVLetterF new faces first
]

{ #category : 'examples' }
PVGeometryExamples class >> matrixPushedForAQuarterTurnedF [
	"One click: the whole matrix a frame pushes — the projection, then a move to the middle of
	 the target, then a quarter turn about y. Read its rows to see where the F's own corners
	 land. Pure object memory."

	<sampleInstance>
	^ self orthographicProjectionOfAnExampleExtent
	  * (PVMat4
			   translationX: VkImage exampleExtent x / 2.0
			   y: VkImage exampleExtent y / 2.0
			   z: 0.0) * self quarterTurnAboutY
]

{ #category : 'examples' }
PVGeometryExamples class >> orbitDraggedAndZoomed [
	"One click: the camera's orbit after a drag to the right and down and two steps of the wheel.
	 The Orbit tab gives its limits beside where it stands."

	<sampleInstance>
	^ PVCameraOrbit new
		  dragBy: 120 @ 40;
		  zoomBy: 2;
		  yourself
]

{ #category : 'examples' }
PVGeometryExamples class >> orthographicProjectionOfAnExampleExtent [
	"One click: the projection that fills Vulkan's clip space from a box the size of the
	 offscreen target, with depth spanning the F's own thickness and the room a turn needs.
	 Pure object memory, so nothing is created and nothing is freed."

	<sampleInstance>
	^ PVMat4
		  orthographicLeft: 0.0
		  right: VkImage exampleExtent x asFloat
		  bottom: VkImage exampleExtent y asFloat
		  top: 0.0
		  near: self exampleDepthRange negated
		  far: self exampleDepthRange
]

{ #category : 'camera' }
PVGeometryExamples class >> perspectiveOfASixthOfATurn [
	"One click: a perspective of sixty degrees in a square picture. The fourth row reads 0 0 1 0,
	 so a point is divided by how far ahead it lies. Pure object memory."

	<sampleInstance>
	^ PVMat4
		  perspectiveFieldOfView: Float pi / 3.0
		  aspectRatio: 1.0
		  near: 10.0
		  far: 1000.0
]

{ #category : 'examples' }
PVGeometryExamples class >> placementOfTheSecondLetterOfTheCircle [
	"One click: the letter next to the one before the camera, a fifth of a turn round the circle,
	 facing away from its middle."

	<sampleInstance>
	^ (PVLetterCircleDrawing new placementsAtTurn: 0) second
]

{ #category : 'examples' }
PVGeometryExamples class >> probeOfTheFirstFaceTheCircleShows [
	"One click: the first pixel the gate of the circle looks at, with the letter and the face it
	 expects there in the Probe tab."

	<sampleInstance>
	^ (self projectedLettersOfTheCircle faceProbesTestingDepth: true) first
]

{ #category : 'textured F' }
PVGeometryExamples class >> projectedLetterFTurnedASixth [
	"One click: the letter F as the textured gate's render sees it, a sixth of a turn round at
	 512 pixels square. The Projection tab names the face each front face's middle pixel sees,
	 with depth tested and without, read back through the inverse of the matrix."

	<sampleInstance>
	^ PVProjectedLetterF
		  letter: PVLetterF new
		  matrix: (PVLetterF matrixForTurn: PVOffscreenTexturedFScene exampleTurn)
		  extent: PVOffscreenTexturedFScene exampleExtent
]

{ #category : 'examples' }
PVGeometryExamples class >> projectedLettersOfTheCircle [
	"One click: the five letters as the camera of the gate sees them. The Probes tab says how many
	 faces of each show, where one hides another and where nothing stands between two."

	<sampleInstance>
	^ PVOffscreenLetterCircleScene new projectedOn:
		  PVOffscreenLetterCircleScene exampleExtent
]

{ #category : 'examples' }
PVGeometryExamples class >> quarterTurnAboutY [
	"One click: the turn the window scene applies to the F, a quarter of the way through its
	 revolution. Right-handed, so it sends z towards x. Pure object memory."

	<sampleInstance>
	^ PVMat4 rotationY: Float pi / 2.0
]

{ #category : 'examples' }
PVGeometryExamples class >> solidLetterF [
	"One click: the solid the coloured F scenes draw, computed from the flat outline. Open the
	 Faces tab to see which way each of its sixteen faces looks. Pure object memory."

	<sampleInstance>
	^ PVLetterF new
]

{ #category : 'camera' }
PVGeometryExamples class >> viewFromTheRight [
	"One click: the world as an eye a hundred to the right of the origin sees it, looking back at
	 the origin. The origin maps to a hundred straight ahead. Pure object memory."

	<sampleInstance>
	^ PVMat4
		  lookAtFrom: #( 100.0 0.0 0.0 )
		  to: #( 0.0 0.0 0.0 )
		  up: #( 0.0 -1.0 0.0 )
]
