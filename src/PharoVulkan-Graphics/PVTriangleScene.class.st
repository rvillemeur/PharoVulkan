"
The part of a hello-triangle scene that does not care where the picture ends up: the context, the render pass it was given, a command pool and buffer, the two shader modules, the graphics pipeline and the vertex buffer. `PVHelloTriangleScene` adds a surface, a swapchain and frame synchronisation and presents to a window; `PVOffscreenTriangleScene` renders into a `PVOffscreenTarget` whose pixels can be asserted.

Subclasses build their own render pass first, because a window needs the swapchain's format and an offscreen target needs the copy-out layout, then send `initializeCtx:renderPass:extent:`. `destroy` releases the drawing objects in reverse creation order and calls `destroyPresentation` first, which is the hook a subclass overrides for whatever it owns in front of them. `lifecycleReport` and the Lifecycle inspector tab reflect over every slot, inherited ones included, so an owned object added later cannot be left out.
"
Class {
	#name : 'PVTriangleScene',
	#superclass : 'PVVertexScene',
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Scenes'
}

{ #category : 'hooks' }
PVTriangleScene class >> drawingClass [
	^ PVTriangleDrawing
]

{ #category : 'constants' }
PVTriangleScene class >> floatsPerVertex [
	^ PVTriangleDrawing floatsPerVertex
]

{ #category : 'constants' }
PVTriangleScene class >> vertexCount [
	^ PVTriangleDrawing vertexCount
]

{ #category : 'hooks' }
PVTriangleScene >> buildVertexData [
	"The triangle's vertex bytes, asked of a drawing of its own rather than of the drawing
	 slot, so a scene that was never initialised still answers them."

	^ PVTriangleDrawing new vertexBytes
]

{ #category : 'geometry' }
PVTriangleScene >> centroidPosition [
	^ self drawing centroidPosition
]

{ #category : 'private' }
PVTriangleScene >> putFloat: aFloat into: aByteArray at: offset [
	PVTriangleDrawing new putFloat: aFloat into: aByteArray at: offset
]

{ #category : 'geometry' }
PVTriangleScene >> vertexAttributes [
	^ self drawing vertexAttributes
]

{ #category : 'geometry' }
PVTriangleScene >> vertexColourAt: anIndex [
	^ self drawing vertexColourAt: anIndex
]

{ #category : 'geometry' }
PVTriangleScene >> vertexPositionAt: anIndex [
	^ self drawing vertexPositionAt: anIndex
]
