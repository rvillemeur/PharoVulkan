"
The solid letter F turning in a window with the checkerboard sampled onto every face, through linear filtering and a mip chain the device blits. It is the turning coloured F with another drawing and another title: its depth image, its turn and its frame cycle are inherited, and the drawing brings the texture, its sampler and its descriptor set, which PVVertexScene binds on every frame. Key methods: class-side turnTheTexturedF, which runs until the OS close button, and the inherited turnTheFWith:, the bounded run that evaluates a block on the live scene.
"
Class {
	#name : 'PVWindowTexturedFScene',
	#superclass : 'PVWindowColouredFScene',
	#category : 'PharoVulkan-Examples-Scenes',
	#package : 'PharoVulkan-Examples',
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

{ #category : 'constants' }
PVWindowTexturedFScene class >> windowTitle [
	^ 'Turning textured F'
]
