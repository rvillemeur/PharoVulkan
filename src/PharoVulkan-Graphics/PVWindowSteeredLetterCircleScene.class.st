"
The circle of letters in a window, seen from where the mouse puts the camera: a drag with the left button goes round the letters and up or down, the wheel comes nearer or goes farther. The letters stand still. The window delivers its events to a PVCameraMouseWatcher, which followWatcher: hands to the scene; camera reads the orbit that watcher moves.
"
Class {
	#name : 'PVWindowSteeredLetterCircleScene',
	#superclass : 'PVWindowLetterCircleScene',
	#instVars : [
		'orbit'
	],
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Scenes'
}

{ #category : 'hooks' }
PVWindowSteeredLetterCircleScene class >> newWatcher [
	^ PVCameraMouseWatcher new
]

{ #category : 'constants' }
PVWindowSteeredLetterCircleScene class >> unownedSlotNames [
	"The orbit is three numbers: nothing of the device is held by it."

	^ super unownedSlotNames , #( #orbit )
]

{ #category : 'constants' }
PVWindowSteeredLetterCircleScene class >> windowTitle [
	^ 'Circle of letters, drag to go round, wheel to come nearer'
]

{ #category : 'geometry' }
PVWindowSteeredLetterCircleScene >> camera [
	^ orbit cameraOfAspectRatio: self aspectRatio
]

{ #category : 'initialization' }
PVWindowSteeredLetterCircleScene >> followWatcher: aWatcher [
	orbit := aWatcher orbit
]

{ #category : 'initialization' }
PVWindowSteeredLetterCircleScene >> initialize [
	"An orbit nobody moves, until a watcher brings its own."

	super initialize.
	orbit := PVCameraOrbit new
]
