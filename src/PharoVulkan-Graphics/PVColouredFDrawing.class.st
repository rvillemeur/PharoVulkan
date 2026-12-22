"
The solid letter F, each face in its own colour, drawn with the PVLetterFShaders pair: a position and a colour a vertex. The letter, the depth and the pushed matrix come from PVLetterFDrawing; what this class names is the pair and the vertex bytes it reads.
"
Class {
	#name : 'PVColouredFDrawing',
	#superclass : 'PVLetterFDrawing',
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

{ #category : 'vertices' }
PVColouredFDrawing >> vertexBytes [
	"The solid's faces as four-byte floats."

	^ letterF vertexBytes
]
