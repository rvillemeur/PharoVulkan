"
Five lit letters F on a circle, facing outwards, drawn with one instanced draw of the PVPlacedLitFShaders pair. placementsAtTurn: says where the letters stand when the scene has turned that far, which for this drawing is always the same; cameraAtTurn:aspectRatio: says where the camera that circles them stands. A scene writes both into the PVPlacedLetterDescriptors that descriptorsOn: builds, before it records a frame, so nothing is pushed.
"
Class {
	#name : 'PVLetterCircleDrawing',
	#superclass : 'PVLitFDrawing',
	#category : 'PharoVulkan-Graphics-Drawings',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Drawings'
}

{ #category : 'constants' }
PVLetterCircleDrawing class >> cameraHeight [
	"Above the letters, which are a hundred and fifty tall, so their tops show."

	^ 150.0
]

{ #category : 'constants' }
PVLetterCircleDrawing class >> cameraRadius [
	"Outside the circle, with every letter in the picture."

	^ 500.0
]

{ #category : 'constants' }
PVLetterCircleDrawing class >> circleRadius [
	"Far enough apart that two neighbours leave a gap between them, near enough that a camera
	 outside the circle sees one letter hide part of another."

	^ 200.0
]

{ #category : 'constants' }
PVLetterCircleDrawing class >> letterCount [
	^ 5
]

{ #category : 'hooks' }
PVLetterCircleDrawing class >> shaders [
	^ PVPlacedLitFShaders
]

{ #category : 'geometry' }
PVLetterCircleDrawing >> cameraAtTurn: radians aspectRatio: aRatio [
	"The camera that far round its own circle, looking at the middle of the letters'."

	^ PVCamera
		  circlingAt: radians
		  radius: self class cameraRadius
		  height: self class cameraHeight
		  aspectRatio: aRatio
]

{ #category : 'descriptors' }
PVLetterCircleDrawing >> descriptorsOn: aVkContext [
	^ PVPlacedLetterDescriptors on: aVkContext letters: self class letterCount
]

{ #category : 'reporting' }
PVLetterCircleDrawing >> drawingReport [
	^ super drawingReport , { ('letters' -> self class letterCount printString) }
]

{ #category : 'inspector' }
PVLetterCircleDrawing >> inspectorCircle: aBuilder [
	"Where each letter stands at no turn. Only reads."

	<inspectorPresentationOrder: 15 title: 'Circle'>
	^ PVFactRow
		  tableOf: ((self placementsAtTurn: 0) withIndexCollect: [ :each :index |
				   PVFactRow
					   name: 'Letter ' , index printString
					   value: (each place collect: [ :one | one roundTo: 0.01 ]) printString , ' turned '
						   , (each turn radiansToDegrees roundTo: 0.01) printString ])
		  nameColumn: 'Letter'
		  valueColumn: 'Stands at'
		  in: aBuilder
]

{ #category : 'geometry' }
PVLetterCircleDrawing >> placementsAtTurn: radians [
	"The letters stand still while the camera moves, so every turn gives the same five."

	^ (1 to: self class letterCount) collect: [ :index |
		  PVLetterPlacement
			  onACircleAt: index - 1 * Float twoPi / self class letterCount
			  radius: self class circleRadius ]
]

{ #category : 'recording' }
PVLetterCircleDrawing >> recordDrawInto: aCommandBuffer layout: aPipelineLayout turn: anAngle [
	"One draw for every letter. What moves was written into the buffers before the recording, so
	 the push of the single letters is left out."

	aCommandBuffer draw: self vertexCount instances: self class letterCount
]

{ #category : 'recording' }
PVLetterCircleDrawing >> writeFrameInto: someDescriptors atTurn: radians aspectRatio: aRatio [
	"What moves in a frame: the camera's matrix and the floats of the letters."

	someDescriptors
		writeCamera: (self cameraAtTurn: radians aspectRatio: aRatio);
		writePlacements: (self placementsAtTurn: radians)
]
