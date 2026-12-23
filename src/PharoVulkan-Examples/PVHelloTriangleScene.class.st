"
The hello triangle presented to a window: a PVWindowScene drawing a PVTriangleDrawing. Everything it builds and releases is PVWindowScene's. renderTriangle is its name for run, renderTriangleWith: its bounded run, and a subclass that overrides only its shaders, as doc/glsl-api-tutorial.md shows, inherits them whole.
"
Class {
	#name : 'PVHelloTriangleScene',
	#superclass : 'PVWindowScene',
	#category : 'PharoVulkan-Examples-Scenes',
	#package : 'PharoVulkan-Examples',
	#tag : 'Scenes'
}

{ #category : 'hooks' }
PVHelloTriangleScene class >> drawingClass [
	^ PVTriangleDrawing
]

{ #category : 'running' }
PVHelloTriangleScene class >> renderTriangle [
	"The triangle's own name for run. A subclass that overrides only its shaders, as
	 doc/glsl-api-tutorial.md shows, inherits this whole."

	^ self run
]

{ #category : 'running' }
PVHelloTriangleScene class >> renderTriangleWith: aBlock [
	"The bounded run of the triangle, under the name the examples that hand back one object of
	 the chain — the surface, the swapchain — send."

	^ self runBoundedWith: aBlock
]

{ #category : 'constants' }
PVHelloTriangleScene class >> windowTitle [
	^ 'Hello Triangle'
]
