"
The solid letter F turning in a window with the checkerboard sampled onto every face, through linear filtering and a mip chain the device blits. It is the turning coloured F with another drawing and another title: its depth image, its turn and its frame cycle are inherited, and the drawing brings the texture, its sampler and its descriptor set, which PVVertexScene binds on every frame. Key methods: class-side turnTheTexturedF, which runs until the OS close button, and turnTheTexturedFWith:, the bounded run that evaluates a block on the live scene.
"
Class {
	#name : 'PVWindowTexturedFScene',
	#superclass : 'PVWindowColouredFScene',
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Scenes'
}

{ #category : 'hooks' }
PVWindowTexturedFScene class >> drawingClass [
	^ PVTexturedFDrawing
]

{ #category : 'running' }
PVWindowTexturedFScene class >> turnTheTexturedF [
	"The textured F's own name for run. The one-click example is PVSceneExamples class >>
	 openTurningTexturedF, and it sends this."

	^ self run
]

{ #category : 'running' }
PVWindowTexturedFScene class >> turnTheTexturedFWith: aBlock [
	"The bounded run of the textured F: one revolution over exampleFrameCount frames, fewer if
	 the OS close button is pressed first, the block evaluated on the live scene before the
	 teardown. The loop is written here rather than inherited from turnTheFWith:, because a
	 gate holds each bounded run to handing its own loop to the method that reads the watcher."

	^ self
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
PVWindowTexturedFScene class >> windowTitle [
	^ 'Turning textured F'
]
