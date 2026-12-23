"
What every drawing of the solid letter F shares, whatever it paints the faces with: the PVLetterF it draws from (letterF), the vertex count, the depth a solid needs so the nearest face wins each pixel, and the matrix of the turn, matrixForTurn:, whose bytes pushedBytesForTurn: answers and recordDrawInto:layout:turn: pushes before the draw that reads them. A subclass names its shader pair and the vertex bytes that pair reads. Abstract.
"
Class {
	#name : 'PVLetterFDrawing',
	#superclass : 'PVDrawing',
	#instVars : [
		'letterF'
	],
	#category : 'PharoVulkan-Examples-Drawings',
	#package : 'PharoVulkan-Examples',
	#tag : 'Drawings'
}

{ #category : 'initialization' }
PVLetterFDrawing >> initialize [
	super initialize.
	letterF := PVLetterF new
]

{ #category : 'accessing' }
PVLetterFDrawing >> letterF [
	^ letterF
]

{ #category : 'geometry' }
PVLetterFDrawing >> matrixForTurn: anAngle [
	"The matrix the letter is drawn with when turned anAngle radians about the y axis."

	^ PVLetterF matrixForTurn: anAngle
]

{ #category : 'recording' }
PVLetterFDrawing >> pushedBytesForTurn: anAngle [
	"What the frame pushes for one turn: the matrix the letter is placed with. A drawing whose
	 shaders read more after it adds to these bytes."

	^ (self matrixForTurn: anAngle) pushConstantBytes
]

{ #category : 'recording' }
PVLetterFDrawing >> recordDrawInto: aCommandBuffer layout: aPipelineLayout turn: anAngle [
	"The letter's shaders take its matrix as a push constant, which has to be recorded before
	 the draw that reads it."

	aCommandBuffer
		pushConstants: (self pushedBytesForTurn: anAngle)
		layout: aPipelineLayout.
	super recordDrawInto: aCommandBuffer layout: aPipelineLayout turn: anAngle
]

{ #category : 'testing' }
PVLetterFDrawing >> usesDepth [
	"A solid: the nearest face must win each pixel whatever order the faces are recorded in."

	^ true
]

{ #category : 'vertices' }
PVLetterFDrawing >> vertexCount [
	^ letterF vertexCount
]
