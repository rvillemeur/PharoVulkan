"
The hello triangle presented to a window: a PVWindowScene drawing a PVTriangleDrawing. Everything it builds and releases is PVWindowScene's. renderTriangle is its name for run, renderTriangleWith: its bounded run, and a subclass that overrides only its shaders, as doc/glsl-api-tutorial.md shows, inherits them whole.
"
Class {
	#name : 'PVHelloTriangleScene',
	#superclass : 'PVWindowScene',
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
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
	"The bounded run of the triangle: at most exampleFrameCount frames, fewer if the OS close
	 button is pressed first, the block evaluated on the live scene before the teardown. The
	 examples that hand back one object of the chain — the surface, the swapchain — send this.
	 The loop stays written here rather than shared, because a gate holds each bounded run to
	 handing its own loop to the method that reads the watcher."	^ self
		  openWindowTitled: self windowTitle
		  extent: self exampleExtent
		  during: [ :context :backendWindow :watcher |
			  | scene |
			  scene := self prepare: context backendWindow: backendWindow.
			  [
			  self
				  renderFramesOf: scene
				  atMost: self exampleFrameCount
				  until: watcher.
			  aBlock value: scene ] ensure: [ scene destroy ] ]
]

{ #category : 'constants' }
PVHelloTriangleScene class >> windowTitle [
	^ 'Hello Triangle'
]
