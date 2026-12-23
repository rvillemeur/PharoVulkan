"
A camera: where the eye stands, what it looks at, and the lens it looks through. viewProjection answers the one matrix the shaders place every vertex with, the perspective of the lens times the view from the eye, and is the only thing a render or a prediction asks of it. circlingAt:radius:height:aspectRatio: puts the eye on a level circle about the origin, looking at the origin; the angle turns the way PVMat4 class >> rotationY: does, so at no angle the eye stands before the scene, where negative z points. A camera does not move: a scene that moves asks for another.

The world is the one the letter F is drawn in: y points down, so a height above the ground is a negative y, and z points away from a viewer standing at no angle.
"
Class {
	#name : 'PVCamera',
	#superclass : 'Object',
	#instVars : [
		'eye',
		'target',
		'aspectRatio'
	],
	#category : 'PharoVulkan-Graphics-Geometry',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Geometry'
}

{ #category : 'instance creation' }
PVCamera class >> circlingAt: radians radius: aRadius height: aHeight aspectRatio: aRatio [
	"An eye on a circle about the origin and looking at it. Up is negative y, so a height is
	 taken away from it."

	| eye |
	eye := (PVMat4 rotationY: radians)
		       transformX: 0.0
		       y: aHeight negated
		       z: aRadius negated.
	^ self eye: (eye first: 3) target: #( 0.0 0.0 0.0 ) aspectRatio: aRatio
]

{ #category : 'instance creation' }
PVCamera class >> eye: aPoint target: anotherPoint aspectRatio: aRatio [
	^ self new setEye: aPoint target: anotherPoint aspectRatio: aRatio
]

{ #category : 'constants' }
PVCamera class >> farDistance [
	"Nothing further than this is drawn: well past the far side of the circle of letters."

	^ 2000.0
]

{ #category : 'constants' }
PVCamera class >> fieldOfView [
	"Sixty degrees from the top of the picture to the bottom, the angle the WebGL lesson on
	 cameras opens."

	^ Float pi / 3.0
]

{ #category : 'constants' }
PVCamera class >> nearDistance [
	"Nothing nearer than this is drawn. Far enough from nought that depth keeps its precision
	 across the scene, near enough that no letter is cut."

	^ 10.0
]

{ #category : 'constants' }
PVCamera class >> upDirection [
	"The way the top of the picture points. World y points down the screen."

	^ #( 0.0 -1.0 0.0 )
]

{ #category : 'reporting' }
PVCamera >> cameraRows [
	"Where the eye stands and what it looks at, then the lens, then where the target lands once
	 divided by its fourth coordinate, which the matrix itself is asked."

	| mapped |
	mapped := self viewProjection
		          transformX: target first
		          y: target second
		          z: target third.
	^ {
		  (PVFactRow name: 'Eye' value: eye printString).
		  (PVFactRow name: 'Target' value: target printString).
		  (PVFactRow
			   name: 'Field of view'
			   value: self class fieldOfView radiansToDegrees rounded printString , ' degrees').
		  (PVFactRow name: 'Aspect ratio' value: aspectRatio printString).
		  (PVFactRow
			   name: 'Near and far'
			   value: self class nearDistance printString , ' to ' , self class farDistance printString).
		  (PVFactRow
			   name: 'Target lands at'
			   value: ((mapped first: 3) collect: [ :each | (each / mapped fourth) roundTo: 0.0001 ])
					   printString) }
]

{ #category : 'accessing' }
PVCamera >> eye [
	^ eye
]

{ #category : 'inspector' }
PVCamera >> inspectorCamera: aBuilder [
	"The camera and where its target lands in the picture. Only reads."

	<inspectorPresentationOrder: 10 title: 'Camera'>
	^ PVFactRow
		  tableOf: self cameraRows
		  nameColumn: 'Fact'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'initialization' }
PVCamera >> setEye: aPoint target: anotherPoint aspectRatio: aRatio [
	eye := aPoint.
	target := anotherPoint.
	aspectRatio := aRatio
]

{ #category : 'accessing' }
PVCamera >> target [
	^ target
]

{ #category : 'geometry' }
PVCamera >> viewProjection [
	"World to clip space: the view from the eye maps a point first, then the lens."

	^ (PVMat4
		   perspectiveFieldOfView: self class fieldOfView
		   aspectRatio: aspectRatio
		   near: self class nearDistance
		   far: self class farDistance) * (PVMat4
		     lookAtFrom: eye
		     to: target
		     up: self class upDirection)
]
