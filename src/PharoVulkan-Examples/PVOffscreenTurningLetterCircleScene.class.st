"
The circle of letters rendered offscreen with each letter at a turn of its own, held to the same kinds of rules as the still circle. It is what proves that the heading of each letter reaches that letter: on the still circle the headings follow from the places.
"
Class {
	#name : 'PVOffscreenTurningLetterCircleScene',
	#superclass : 'PVOffscreenLetterCircleScene',
	#category : 'PharoVulkan-Examples-Scenes',
	#package : 'PharoVulkan-Examples',
	#tag : 'Scenes'
}

{ #category : 'hooks' }
PVOffscreenTurningLetterCircleScene class >> drawingClass [
	^ PVTurningLetterCircleDrawing
]
