"
The solid letter F, each face in its own colour, drawn from a PVLetterF with the PVLetterFShaders pair. It needs depth, so the nearest face wins each pixel, and recordDrawInto:layout:turn: pushes the matrix of the turn, matrixForTurn:, before the draw that reads it.
"
Class {
	#name : 'PVColouredFDrawing',
	#superclass : 'PVDrawing',
	#instVars : [
		'letterF'
	],
	#category : 'PharoVulkan-Graphics-Drawings',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Drawings'
}

{ #category : 'hooks' }
PVColouredFDrawing class >> shaders [
	"The shader pair every drawing of the letter F is built from."

	^ PVLetterFShaders
]

{ #category : 'hooks' }
PVColouredFDrawing class >> vertexDataSize [
	"Read from the letter itself, so a change to the outline resizes the buffer with it."

	^ PVLetterF vertexByteCount
]

{ #category : 'initialization' }
PVColouredFDrawing >> initialize [
	super initialize.
	letterF := PVLetterF new
]

{ #category : 'accessing' }
PVColouredFDrawing >> letterF [
	^ letterF
]

{ #category : 'geometry' }
PVColouredFDrawing >> matrixForTurn: anAngle [
	"The matrix the letter is drawn with when turned anAngle radians about the y axis."

	^ PVLetterF matrixForTurn: anAngle
]

{ #category : 'recording' }
PVColouredFDrawing >> recordDrawInto: aCommandBuffer layout: aPipelineLayout turn: anAngle [
	"The letter's shaders take its matrix as a push constant, which has to be recorded before
	 the draw that reads it."

	aCommandBuffer
		pushConstants: (self matrixForTurn: anAngle) pushConstantBytes
		layout: aPipelineLayout.
	super recordDrawInto: aCommandBuffer layout: aPipelineLayout turn: anAngle
]

{ #category : 'testing' }
PVColouredFDrawing >> usesDepth [
	"A solid: the nearest face must win each pixel whatever order the faces are recorded in."

	^ true
]

{ #category : 'vertices' }
PVColouredFDrawing >> vertexBytes [
	"The solid's faces as four-byte floats."

	^ letterF vertexBytes
]

{ #category : 'vertices' }
PVColouredFDrawing >> vertexCount [
	^ letterF vertexCount
]
