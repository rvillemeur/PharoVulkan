"
Where a hand has put the camera of the circle of letters: how far round, how high and how far out it stands. dragBy: takes a movement of the mouse in pixels, sideways for the angle and up or down for the height, so that the picture follows the hand; zoomBy: takes steps of the wheel. Both keep inside limits, so the camera never passes over the top, where up would have no meaning, nor in among the letters. cameraOfAspectRatio: answers the PVCamera that stands there.
"
Class {
	#name : 'PVCameraOrbit',
	#superclass : 'Object',
	#instVars : [
		'angle',
		'height',
		'radius'
	],
	#category : 'PharoVulkan-Examples-Geometry',
	#package : 'PharoVulkan-Examples',
	#tag : 'Geometry'
}

{ #category : 'constants' }
PVCameraOrbit class >> farthestRadius [
	"Near enough for the letter on the far side to stand before the far plane at any height."

	^ 1200.0
]

{ #category : 'constants' }
PVCameraOrbit class >> highestHeight [
	"As far above the letters as below them. The camera moves up and down a cylinder, not over a
	 sphere, so it cannot reach the point straight above the middle."

	^ 500.0
]

{ #category : 'constants' }
PVCameraOrbit class >> nearestRadius [
	"Outside the letters with room to spare, so none is cut by the near plane."

	^ 325.0
]

{ #category : 'constants' }
PVCameraOrbit class >> radiansPerPixel [
	"A drag right across a window eight hundred pixels wide goes about once round."

	^ 0.008
]

{ #category : 'constants' }
PVCameraOrbit class >> unitsPerPixel [
	"The rise of the camera for each pixel of a drag up or down."

	^ 1.5
]

{ #category : 'constants' }
PVCameraOrbit class >> unitsPerWheelStep [
	^ 25.0
]

{ #category : 'accessing' }
PVCameraOrbit >> angle [
	^ angle
]

{ #category : 'geometry' }
PVCameraOrbit >> cameraOfAspectRatio: aRatio [
	^ PVCamera circlingAt: angle radius: radius height: height aspectRatio: aRatio
]

{ #category : 'moving' }
PVCameraOrbit >> dragBy: aPoint [
	"To the right the camera goes round to the left, which carries the letters in front to the
	 right; downwards the camera rises, which carries them down."

	angle := angle + (aPoint x * self class radiansPerPixel).
	height := height + (aPoint y * self class unitsPerPixel)
		          min: self class highestHeight
		          max: self class highestHeight negated
]

{ #category : 'accessing' }
PVCameraOrbit >> height [
	^ height
]

{ #category : 'initialization' }
PVCameraOrbit >> initialize [
	"The place the circle is seen from when nothing moves the camera."

	super initialize.
	angle := 0.0.
	height := PVLetterCircleDrawing cameraHeight.
	radius := PVLetterCircleDrawing cameraRadius
]

{ #category : 'inspector' }
PVCameraOrbit >> inspectorOrbit: aBuilder [
	"Where the camera stands and how far it may go. Only reads."

	<inspectorPresentationOrder: 10 title: 'Orbit'>
	^ PVFactRow
		  tableOf: self orbitRows
		  nameColumn: 'Fact'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'reporting' }
PVCameraOrbit >> orbitRows [
	^ {
		  (PVFactRow
			   name: 'Angle'
			   value: (angle radiansToDegrees roundTo: 0.01) printString , ' degrees').
		  (PVFactRow
			   name: 'Height'
			   value: (self rangeOf: height from: self class highestHeight negated to: self class highestHeight)).
		  (PVFactRow
			   name: 'Radius'
			   value: (self rangeOf: radius from: self class nearestRadius to: self class farthestRadius)) }
]

{ #category : 'accessing' }
PVCameraOrbit >> radius [
	^ radius
]

{ #category : 'private' }
PVCameraOrbit >> rangeOf: aNumber from: aLimit to: anotherLimit [
	^ (aNumber roundTo: 0.01) printString , ' between ' , aLimit printString , ' and '
	  , anotherLimit printString
]

{ #category : 'moving' }
PVCameraOrbit >> zoomBy: aNumber [
	"A step of the wheel away from the hand is positive and brings the letters nearer."

	radius := radius - (aNumber * self class unitsPerWheelStep)
		          min: self class farthestRadius
		          max: self class nearestRadius
]
