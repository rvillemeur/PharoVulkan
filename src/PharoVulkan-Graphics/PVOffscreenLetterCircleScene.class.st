"
The five lit letters on their circle, rendered offscreen and held to rules predicted through PVProjectedLetters. The turn is the camera's angle on its own circle. The rules are the middle of every face that shows, the middle of a face another letter hides, which must show the letter in front, and the point between two neighbours where nothing stands, which must be cleared.

Rendered with no depth attachment, the scene is the control: the last letter drawn then wins, and a rule of the depth test breaks.
"
Class {
	#name : 'PVOffscreenLetterCircleScene',
	#superclass : 'PVOffscreenLitFScene',
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Scenes'
}

{ #category : 'hooks' }
PVOffscreenLetterCircleScene class >> drawingClass [
	^ PVLetterCircleDrawing
]

{ #category : 'constants' }
PVOffscreenLetterCircleScene class >> exampleExtent [
	"Wider than the single letters are rendered, because a letter at the back of the circle is a
	 fifth of the picture tall, and in the proportion of the window examples."

	^ 320 @ 240
]

{ #category : 'constants' }
PVOffscreenLetterCircleScene class >> gateTurns [
	"Two places of the camera: in front of the first letter, and a sixth of a turn round, where
	 no letter faces it squarely."

	^ {
		  0.0.
		  (Float pi / 3.0) }
]

{ #category : 'probes' }
PVOffscreenLetterCircleScene >> cameraOn: anExtent [
	"The camera at my turn, for a picture of this extent."

	^ self drawing cameraAtTurn: self turn aspectRatio: anExtent x / anExtent y
]

{ #category : 'probes' }
PVOffscreenLetterCircleScene >> predictedRulesOn: anExtent testingDepth: aBoolean [
	| projected placements shown |
	projected := self projectedOn: anExtent.
	placements := self drawing placementsAtTurn: self turn.
	shown := (projected faceProbesTestingDepth: aBoolean)
	         , (projected overlapProbesTestingDepth: aBoolean).
	^ (shown collect: [ :probe |
		   self
			   ruleAt: probe key
			   showing: probe value value face
			   turned: (placements at: probe value key) turn ])
	  , (projected gapProbes collect: [ :pixel | self clearedRuleAt: pixel ])
]

{ #category : 'probes' }
PVOffscreenLetterCircleScene >> projectedOn: anExtent [
	"The letters as the camera at my turn sees them on a picture of this extent."

	^ PVProjectedLetters
		  camera: (self cameraOn: anExtent)
		  placements: (self drawing placementsAtTurn: self turn)
		  extent: anExtent
]

{ #category : 'rendering' }
PVOffscreenLetterCircleScene >> writeFrameData [
	self drawing
		writeFrameInto: descriptors
		camera: (self cameraOn: target extent)
		atTurn: self turn
]
