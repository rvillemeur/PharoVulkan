"
The circle of letters in a window with the camera going round it and each letter turning on its own spot, at its own speed. It is PVWindowLetterCircleScene with another drawing and another title.
"
Class {
	#name : 'PVWindowTurningLetterCircleScene',
	#superclass : 'PVWindowLetterCircleScene',
	#category : 'PharoVulkan-Examples-Scenes',
	#package : 'PharoVulkan-Examples',
	#tag : 'Scenes'
}

{ #category : 'hooks' }
PVWindowTurningLetterCircleScene class >> drawingClass [
	^ PVTurningLetterCircleDrawing
]

{ #category : 'constants' }
PVWindowTurningLetterCircleScene class >> windowTitle [
	^ 'Circle of letters, each turning'
]
