Class {
	#name : 'PVDrawing',
	#superclass : 'Object',
	#category : 'PharoVulkan-Graphics-Drawings',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Drawings'
}

{ #category : 'constants' }
PVDrawing class >> bytesPerFloat [
	"The vertex attributes are 32-bit floats, as the pipeline's vertex input declares."

	^ 4
]

{ #category : 'hooks' }
PVDrawing class >> shaders [
	"The shader pair this drawing is drawn with: the pair declares the vertex layout and the
	 pushed byte count the pipeline is built from."

	^ self subclassResponsibility
]

{ #category : 'hooks' }
PVDrawing class >> vertexDataSize [
	"How many bytes the vertex buffer of this drawing holds."

	^ self subclassResponsibility
]

{ #category : 'shaders' }
PVDrawing >> fragmentShaderBytes [
	"The fragment module's SPIR-V: the pair's own, compiled from this project's DSL. A
	 drawing whose module is built by hand overrides this."

	^ self class shaders fragmentShaderBytes
]

{ #category : 'recording' }
PVDrawing >> recordDrawInto: aCommandBuffer layout: aPipelineLayout turn: anAngle [
	"Record what follows the binds the scene makes: the draw itself, preceded by whatever this
	 drawing pushes for the turn the scene stands at. A drawing whose shaders take no pushed
	 bytes ignores the turn and the layout."

	aCommandBuffer draw: self vertexCount
]

{ #category : 'testing' }
PVDrawing >> usesDepth [
	"Whether the scene presenting this drawing gives its pass a depth attachment. A flat
	 drawing has nothing to hide behind anything, so the default is no."

	^ false
]

{ #category : 'vertices' }
PVDrawing >> vertexBytes [
	"The bytes the vertex buffer is filled with, laid out as the shader pair says."

	^ self subclassResponsibility
]

{ #category : 'vertices' }
PVDrawing >> vertexCount [
	^ self subclassResponsibility
]

{ #category : 'shaders' }
PVDrawing >> vertexShaderBytes [
	"The vertex module's SPIR-V: the pair's own, compiled from this project's DSL. A
	 drawing whose module is built by hand overrides this."

	^ self class shaders vertexShaderBytes
]
