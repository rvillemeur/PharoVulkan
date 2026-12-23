"
The circle of lit letters with each letter turning on its own spot. letterSpeeds says how many times each goes round while the camera goes round once, and startingTurnOf: sets each off from its own angle; the places, the camera and the draw are those of PVLetterCircleDrawing. Only the floats of the letters change, which is what the second vertex buffer is for.
"
Class {
	#name : 'PVTurningLetterCircleDrawing',
	#superclass : 'PVLetterCircleDrawing',
	#category : 'PharoVulkan-Graphics-Drawings',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Drawings'
}

{ #category : 'constants' }
PVTurningLetterCircleDrawing class >> letterSpeeds [
	"Turns of each letter for one of the camera, no two alike and none still. Whole numbers, so
	 the run ends on the picture it began with."

	^ #( 1 -2 2 -1 3 )
]

{ #category : 'constants' }
PVTurningLetterCircleDrawing class >> startingTurnOf: anIndex [
	"How far from facing outwards a letter starts: each a tenth of a turn beyond the one before."

	^ anIndex - 1 * Float twoPi / 10
]

{ #category : 'geometry' }
PVTurningLetterCircleDrawing >> placementsAtTurn: radians [
	^ (super placementsAtTurn: radians) withIndexCollect: [ :each :index |
		  each turnedFurtherBy: (self class startingTurnOf: index)
			  + ((self class letterSpeeds at: index) * radians) ]
]
