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

{ #category : 'constants' }
PVGeometryExamples class >> exampleDepthRange [
	"How far the example projection reaches in front of and behind the origin, in world units.
	 A turned F of a hundred and fifty units reaches further than its own thickness, so the box
	 is deeper than the solid."

	^ 200.0
]

{ #category : 'examples' }
PVGeometryExamples class >> frontFaceOfTheColumn [
	"One click: the face carrying the colour the lesson gives the F's first face, the front of
	 the column. Its normal points back at the viewer, along negative z. Pure object memory."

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
