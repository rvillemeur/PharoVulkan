"
The solid letter F with the checkerboard of a PVCheckerTexture on every face, drawn from the same PVLetterF with the PVTexturedFShaders pair. It inherits from PVColouredFDrawing the letter, the matrix pushed for a turn and the depth it asks for; what it changes is the pair and the vertex buffer, five floats a vertex, a position and a texture coordinate. The scene presenting it binds the texture's descriptor set before the draw.
"
Class {
	#name : 'PVTexturedFDrawing',
	#superclass : 'PVColouredFDrawing',
	#category : 'PharoVulkan-Graphics-Drawings',
	#package : 'PharoVulkan-Graphics',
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
