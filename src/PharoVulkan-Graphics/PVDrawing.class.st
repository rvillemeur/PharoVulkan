"
What a scene draws, apart from where the picture ends up. A drawing answers the shader pair its pipeline is built from (class side shaders), the size of its vertex data (class side vertexDataSize), the SPIR-V of its two modules (vertexShaderBytes, fragmentShaderBytes), the bytes its vertex buffer is filled with (vertexBytes) and how many vertices it draws (vertexCount). usesDepth says whether the scene presenting it needs a depth attachment, and recordDrawInto:layout:turn: records the draw with whatever the drawing pushes first. A drawing holds no device object, so a scene never destroys it.
"
Class {
	#name : 'PVDrawing',
	#superclass : 'Object',
	#category : 'PharoVulkan-Graphics-Drawings',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Drawings'
}

{ #category : 'constants' }
PVDrawing class >> bytesPerFloat [
	"The width of one float of the vertex data, as the pipeline's vertex input declares it."

	^ VkGraphicsPipeline bytesPerFloat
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

{ #category : 'descriptors' }
PVDrawing >> descriptorsOn: aVkContext [
	"The descriptor sets the shaders of this drawing read. Most read none."

	^ PVNoDescriptors new
]

{ #category : 'reporting' }
PVDrawing >> drawingReport [
	"Name and value pairs for what this drawing draws, each read from the drawing itself so the
	 view cannot name a count the scene would not upload."

	^ {
		  ('shaders' -> self class shaders name).
		  ('vertices' -> self vertexCount printString).
		  ('vertex bytes' -> self vertexBytes size printString).
		  ('depth' -> self usesDepth printString) }
]

{ #category : 'shaders' }
PVDrawing >> fragmentShaderBytes [
	"The fragment module's SPIR-V: the pair's own, compiled from this project's DSL. A
	 drawing whose module is built by hand overrides this."

	^ self class shaders fragmentShaderBytes
]

{ #category : 'inspector' }
PVDrawing >> inspectorDrawing: aBuilder [
	"What this drawing draws, read through drawingReport. It builds the vertex bytes to count
	 them and changes nothing."

	<inspectorPresentationOrder: 10 title: 'Drawing'>
	^ PVFactRow
		  tableOf: (self drawingReport collect: [ :each |
				   PVFactRow name: each key value: each value ])
		  nameColumn: 'Property'
		  valueColumn: 'Value'
		  in: aBuilder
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
