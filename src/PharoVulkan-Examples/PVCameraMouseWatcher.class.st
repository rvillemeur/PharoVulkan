"
The event handler of a window whose camera the mouse steers. It hears the close button as PVWindowCloseWatcher does, and turns the mouse into movements of its PVCameraOrbit: a move with the left button down drags it, the wheel zooms it. The scene reads orbit when it writes the camera of a frame, so an event between two frames shows in the next one.
"
Class {
	#name : 'PVCameraMouseWatcher',
	#superclass : 'PVWindowCloseWatcher',
	#instVars : [
		'orbit',
		'dragPosition'
	],
	#category : 'PharoVulkan-Examples-Scenes',
	#package : 'PharoVulkan-Examples',
	#tag : 'Scenes'
}

{ #category : 'constants' }
PVCameraMouseWatcher class >> leftButton [
	"The number SDL2 gives it, which OSWindow passes on as it is."

	^ 1
]

{ #category : 'initialization' }
PVCameraMouseWatcher >> initialize [
	super initialize.
	orbit := PVCameraOrbit new
]

{ #category : 'inspector' }
PVCameraMouseWatcher >> inspectorOrbit: aBuilder [
	"Where the mouse has put the camera. Only reads."

	<inspectorPresentationOrder: 5 title: 'Orbit'>
	^ orbit inspectorOrbit: aBuilder
]

{ #category : 'accessing' }
PVCameraMouseWatcher >> orbit [
	^ orbit
]

{ #category : 'visiting' }
PVCameraMouseWatcher >> visitMouseButtonPressEvent: anEvent [
	"A drag is the time between a press of the left button and its release, and dragPosition
	 holds a point only during one."

	anEvent button = self class leftButton ifTrue: [ dragPosition := anEvent position ]
]

{ #category : 'visiting' }
PVCameraMouseWatcher >> visitMouseButtonReleaseEvent: anEvent [
	anEvent button = self class leftButton ifTrue: [ dragPosition := nil ]
]

{ #category : 'visiting' }
PVCameraMouseWatcher >> visitMouseMoveEvent: anEvent [
	dragPosition ifNil: [ ^ self ].
	orbit dragBy: anEvent position - dragPosition.
	dragPosition := anEvent position
]

{ #category : 'visiting' }
PVCameraMouseWatcher >> visitMouseWheelEvent: anEvent [
	orbit zoomBy: anEvent scrollVertical
]
