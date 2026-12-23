"
The lit letter F, rendered offscreen and held to rules predicted from the geometry and the light. For the middle of every face, a PVProjectedLetterF says whether the turned letter shows it there; the rule for one that shows is the colour PVLitFDrawing predicts for that face at that turn. The two notches are probed too, and must be cleared unless the turn swings a face across.

The angle can be set with turn:, so one scene renders the letter at every one of gateTurns: square on, facing the light, turned away from it and showing its back. Without one it stands at exampleTurn, where the front is almost fully lit and the side beside it is in shade.
"
Class {
	#name : 'PVOffscreenLitFScene',
	#superclass : 'PVOffscreenColouredFScene',
	#instVars : [
		'turn'
	],
	#category : 'PharoVulkan-Examples-Scenes',
	#package : 'PharoVulkan-Examples',
	#tag : 'Scenes'
}

{ #category : 'hooks' }
PVOffscreenLitFScene class >> drawingClass [
	^ PVLitFDrawing
]

{ #category : 'constants' }
PVOffscreenLitFScene class >> gateTurns [
	"The turns the suite renders: square on, facing the light, away from it, and the back."

	^ {
		  0.0.
		  self turnTowardsTheLight.
		  self turnAwayFromTheLight.
		  Float pi }
]

{ #category : 'constants' }
PVOffscreenLitFScene class >> turnAwayFromTheLight [
	"Sixty degrees the other way: the front still faces the viewer and no longer faces the
	 light."

	^ Float pi / -3.0
]

{ #category : 'constants' }
PVOffscreenLitFScene class >> turnTowardsTheLight [
	"The turn that points the front of the letter straight at the light. Seen square on the front
	 looks along negative z, and a turn sends that towards negative x."

	^ PVLitFShaders lightDirection first negated arcSin
]

{ #category : 'constants' }
PVOffscreenLitFScene class >> unownedSlotNames [
	"The turn is an angle: nothing of the device is held by it."

	^ super unownedSlotNames , #( #turn )
]

{ #category : 'private' }
PVOffscreenLitFScene >> faceRulesOn: aProjectedLetterF testingDepth: aBoolean [
	"A rule for the middle of every face a viewer sees. A face whose middle is hidden, or seen
	 edge on, has none. The letter builds its faces on every ask, so the face that wins a pixel
	 is known by its place in the recording and not by its identity."

	^ Array streamContents: [ :rules |
		  self letterF faces withIndexDo: [ :face :index |
			  | pixel |
			  pixel := aProjectedLetterF pixelOf:
				           (face pointAtTextureCoordinates: 0.5 @ 0.5).
			  (aProjectedLetterF visibleHitAt: pixel testingDepth: aBoolean)
				  ifNotNil: [ :hit |
					  hit recordingIndex = index ifTrue: [
						  rules nextPut: (self ruleAt: pixel showing: face) ] ] ] ]
]

{ #category : 'private' }
PVOffscreenLitFScene >> notchRulesOn: aProjectedLetterF testingDepth: aBoolean [
	"A rule for the middle of each notch: cleared, or the colour of the face the turn has swung
	 across it."

	^ self notchProbePositions collect: [ :position |
		  | pixel |
		  pixel := aProjectedLetterF pixelOf: position.
		  (aProjectedLetterF visibleHitAt: pixel testingDepth: aBoolean)
			  ifNil: [ self clearedRuleAt: pixel ]
			  ifNotNil: [ :hit | self ruleAt: pixel showing: hit face ] ]
]

{ #category : 'testing' }
PVOffscreenLitFScene >> pixelRules [
	^ self predictedRulesOn: target extent testingDepth: testsDepth
]

{ #category : 'probes' }
PVOffscreenLitFScene >> predictedRulesOn: anExtent testingDepth: aBoolean [
	"The rules a render of this extent must keep at the turn I stand at: the faces first, then
	 the notches."

	| projected |
	projected := PVProjectedLetterF
		             letter: self letterF
		             matrix: self matrix
		             extent: anExtent.
	^ (self faceRulesOn: projected testingDepth: aBoolean)
	  , (self notchRulesOn: projected testingDepth: aBoolean)
]

{ #category : 'private' }
PVOffscreenLitFScene >> ruleAt: aPixel showing: aFace [
	^ self ruleAt: aPixel showing: aFace turned: self turn
]

{ #category : 'private' }
PVOffscreenLitFScene >> ruleAt: aPixel showing: aFace turned: radians [
	| brightness colour |
	brightness := self drawing brightnessOf: aFace atTurn: radians.
	colour := self drawing litColourOf: aFace atTurn: radians.
	^ PVPixelRule
		  at: aPixel
		  saying:
			  'lit ' , (brightness roundTo: 0.01) printString , ' of its colour, ' , colour printString
		  satisfiedBy: [ :pixel | self class isPixel: pixel theColour: colour ]
]

{ #category : 'accessing' }
PVOffscreenLitFScene >> turn [
	"The angle the letter stands at: the one asked for, or the one every offscreen F shows."

	^ turn ifNil: [ super turn ]
]

{ #category : 'accessing' }
PVOffscreenLitFScene >> turn: aNumber [
	"Turn the letter this far, in radians, from the next render on."

	turn := aNumber
]
