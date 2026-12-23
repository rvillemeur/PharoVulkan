"
The solid letter F, each face in its own colour under one directional light, drawn with the PVLitFShaders pair: a position, a normal and a colour a vertex. After the matrix every letter F pushes, it pushes the turn alone, which the vertex half turns the normals with.

brightnessOf:atTurn: and litColourOf:atTurn: say what the shaders make of a face, asked of the same light the pair names, so a scene can predict its pixels. The Light tab shows the front of the letter brighten and darken over one revolution.
"
Class {
	#name : 'PVLitFDrawing',
	#superclass : 'PVLetterFDrawing',
	#category : 'PharoVulkan-Examples-Drawings',
	#package : 'PharoVulkan-Examples',
	#tag : 'Drawings'
}

{ #category : 'hooks' }
PVLitFDrawing class >> shaders [
	^ PVLitFShaders
]

{ #category : 'hooks' }
PVLitFDrawing class >> vertexDataSize [
	"Read from the letter itself, so a change to the outline resizes the buffer with it."

	^ PVLetterF litVertexByteCount
]

{ #category : 'light' }
PVLitFDrawing >> brightnessOf: aFace atTurn: anAngle [
	"How much of its colour a face shows with the letter turned this far: its normal goes through
	 the matrix the frame pushes for it, and the shader pair says what the light makes of it."

	| normal turned |
	normal := aFace normal.
	turned := (PVLetterF turnMatrixFor: anAngle)
		          transformX: normal first
		          y: normal second
		          z: normal third.
	^ self class shaders brightnessOfNormal: (turned first: 3)
]

{ #category : 'inspector' }
PVLitFDrawing >> inspectorLight: aBuilder [
	"How the front of the letter brightens and darkens as it turns under the fixed light. The
	 light does not know which faces a viewer sees, so half the rows describe a front that looks
	 away from the viewer."

	<inspectorPresentationOrder: 20 title: 'Light'>
	^ PVFactRow
		  tableOf: self lightRows
		  nameColumn: 'Turn'
		  valueColumn: 'Brightness'
		  in: aBuilder
]

{ #category : 'reporting' }
PVLitFDrawing >> lightRows [
	"The brightness of the front of the letter every thirty degrees of one revolution."

	^ (0 to: 330 by: 30) collect: [ :degrees |
		  PVFactRow
			  name: 'Front at ' , degrees printString , ' degrees'
			  value: ((self
					    brightnessOf: letterF faces first
					    atTurn: degrees degreesToRadians) roundTo: 0.01) printString ]
]

{ #category : 'light' }
PVLitFDrawing >> litColourOf: aFace atTurn: anAngle [
	"The colour a pixel of the face carries, in channels of nought to two hundred and
	 fifty-five."

	| brightness |
	brightness := self brightnessOf: aFace atTurn: anAngle.
	^ aFace colour collect: [ :each | (each * brightness * 255) rounded ]
]

{ #category : 'recording' }
PVLitFDrawing >> pushedBytesForTurn: anAngle [
	"The matrix that places the letter, then the turn alone, in the order the vertex half
	 declares them."

	^ (super pushedBytesForTurn: anAngle)
	  , (PVLetterF turnMatrixFor: anAngle) pushConstantBytes
]

{ #category : 'vertices' }
PVLitFDrawing >> vertexBytes [
	"The solid's faces as a position, a normal and a colour a vertex."

	^ letterF litVertexBytes
]
