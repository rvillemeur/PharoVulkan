"
The solid letter F with the checkerboard of a PVCheckerTexture on every face, drawn with the PVTexturedFShaders pair: five floats a vertex, a position and a texture coordinate. The letter, the depth and the pushed matrix come from PVLetterFDrawing; what this class names is the pair, the vertex bytes and the descriptors (descriptorsOn:), whose set the scene presenting it binds before the draw.
"
Class {
	#name : 'PVTexturedFDrawing',
	#superclass : 'PVLetterFDrawing',
	#category : 'PharoVulkan-Examples-Drawings',
	#package : 'PharoVulkan-Examples',
	#tag : 'Drawings'
}

{ #category : 'hooks' }
PVTexturedFDrawing class >> shaders [
	^ PVTexturedFShaders
]

{ #category : 'hooks' }
PVTexturedFDrawing class >> vertexDataSize [
	"Read from the letter itself, so a change to the outline resizes the buffer with it."

	^ PVLetterF texturedVertexByteCount
]

{ #category : 'descriptors' }
PVTexturedFDrawing >> descriptorsOn: aVkContext [
	"The checkerboard the fragment half samples, at the set and binding it declares."

	^ PVTextureDescriptors on: aVkContext texture: PVCheckerTexture new
]

{ #category : 'vertices' }
PVTexturedFDrawing >> vertexBytes [
	"The solid's faces as a position and a texture coordinate a vertex."

	^ letterF texturedVertexBytes
]
