"
The helpers the tests send about the triangle, kept by name after the scenes were turned round so that what is drawn is a PVDrawing: the class side floatsPerVertex and vertexCount, and on an instance buildVertexData and putFloat:into:at:, all forwarding to PVTriangleDrawing. It is never presented; PVHelloTriangleScene presents the triangle to a window and PVOffscreenTriangleScene renders it into an image.
"
Class {
	#name : 'PVTriangleScene',
	#superclass : 'PVVertexScene',
	#category : 'PharoVulkan-Examples-Scenes',
	#package : 'PharoVulkan-Examples',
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

{ #category : 'private' }
PVTriangleScene >> putFloat: aFloat into: aByteArray at: offset [
	PVTriangleDrawing new putFloat: aFloat into: aByteArray at: offset
]
