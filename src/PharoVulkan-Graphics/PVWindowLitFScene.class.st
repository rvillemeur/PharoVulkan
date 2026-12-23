"
The solid letter F turning in a window under one directional light. The light stands still while the letter turns, so each face brightens as it comes round to it and fades to the ambient floor as it leaves.

It is the turning coloured F with another drawing and another title: its depth image, its turn and its frame cycle are inherited, and PVLitFDrawing pushes the second matrix. Key methods: class-side turnTheLitF, which runs until the OS close button, and the inherited turnTheFWith:, the bounded run that evaluates a block on the live scene.
"
Class {
	#name : 'PVWindowLitFScene',
	#superclass : 'PVWindowColouredFScene',
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Scenes'
}

{ #category : 'hooks' }
PVWindowLitFScene class >> drawingClass [
	^ PVLitFDrawing
]

{ #category : 'running' }
PVWindowLitFScene class >> turnTheLitF [
	"The lit F's own name for run. The one-click example is PVSceneExamples class >>
	 openTurningLitF, and it sends this."

	^ self run
]

{ #category : 'constants' }
PVWindowLitFScene class >> windowTitle [
	^ 'Turning lit F'
]
