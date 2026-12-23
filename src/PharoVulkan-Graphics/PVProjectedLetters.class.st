"
Several letters F as one camera sees them: one PVProjectedLetterF for each placement, its matrix the camera's after the placement's own. visibleHitAt:testingDepth: asks each of them what the pixel shows and picks among the answers: every letter is asked along the ray of the same pixel, from the near plane to the far one, so their depths compare directly. Its answer pairs the place of the letter in the drawing order with the PVFaceHit.

faceProbesTestingDepth:, overlapProbesTestingDepth: and gapProbes are the pixels the gate of the circle looks at: the middle of a face that shows, the middle of a face another letter hides, and the point halfway between two neighbours with nothing behind it. The first two are answered as PVLetterProbe objects, the third as bare pixels. A probe next to an edge is left out, because there the rounding of the rasteriser decides.
"
Class {
	#name : 'PVProjectedLetters',
	#superclass : 'Object',
	#instVars : [
		'letters',
		'placements'
	],
	#category : 'PharoVulkan-Graphics-Geometry',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Geometry'
}

{ #category : 'instance creation' }
PVProjectedLetters class >> camera: aCamera placements: somePlacements extent: aPoint [
	^ self new setCamera: aCamera placements: somePlacements extent: aPoint
]

{ #category : 'probing' }
PVProjectedLetters >> faceProbesTestingDepth: aBoolean [
	"The pixels at the middle of a face that shows there."

	^ self probesTestingDepth: aBoolean where: [ :letterIndex :faceIndex :found |
		  found key = letterIndex and: [ found value recordingIndex = faceIndex ] ]
]

{ #category : 'private' }
PVProjectedLetters >> faceShownAt: aPixel testingDepth: aBoolean [
	"What tells one shown face from another: the letter and the face's place in the recording,
	 since a letter builds its faces anew on every ask. Nil where nothing shows."

	^ (self visibleHitAt: aPixel testingDepth: aBoolean) ifNotNil: [ :found |
		  found key @ found value recordingIndex ]
]

{ #category : 'probing' }
PVProjectedLetters >> gapProbes [
	"The pixels halfway between two neighbours where no letter is hit. Depth has no say in it:
	 nothing is there to win."

	^ Array streamContents: [ :stream |
		  letters withIndexDo: [ :each :index |
			  | pixel |
			  pixel := self pixelBetween: index and: index \\ letters size + 1.
			  ((self faceShownAt: pixel testingDepth: true) isNil and: [
				   self isAwayFromEdges: pixel testingDepth: true ]) ifTrue: [
				  stream nextPut: pixel ] ] ]
]

{ #category : 'inspector' }
PVProjectedLetters >> inspectorProbes: aBuilder [
	"What the gate of the circle can look at from this camera. Only reads."

	<inspectorPresentationOrder: 10 title: 'Probes'>
	^ PVFactRow
		  tableOf: self probeRows
		  nameColumn: 'Probe'
		  valueColumn: 'Found'
		  in: aBuilder
]

{ #category : 'private' }
PVProjectedLetters >> isAwayFromEdges: aPixel testingDepth: aBoolean [
	"Whether the four pixels beside this one show what it shows."

	| shown |
	shown := self faceShownAt: aPixel testingDepth: aBoolean.
	^ aPixel fourNeighbors allSatisfy: [ :each |
		  (self faceShownAt: each testingDepth: aBoolean) = shown ]
]

{ #category : 'accessing' }
PVProjectedLetters >> letters [
	"One projection for each letter, in the order they are drawn."

	^ letters
]

{ #category : 'probing' }
PVProjectedLetters >> overlapProbesTestingDepth: aBoolean [
	"The pixels at the middle of a face of one letter where another letter shows instead."

	^ self
		  probesTestingDepth: aBoolean
		  where: [ :letterIndex :faceIndex :found | found key ~= letterIndex ]
]

{ #category : 'private' }
PVProjectedLetters >> pixelBetween: anIndex and: anotherIndex [
	"Where the point halfway between the places of two letters lands. The point is of the world,
	 so it goes back through the placement of the first before that letter's projection sends
	 it on."

	| middle local |
	middle := (placements at: anIndex) place
		          with: (placements at: anotherIndex) place
		          collect: [ :one :other | one + other / 2.0 ].
	local := (placements at: anIndex) matrix inverse
		         transformX: middle first
		         y: middle second
		         z: middle third.
	^ (letters at: anIndex) pixelOf: local
]

{ #category : 'accessing' }
PVProjectedLetters >> placements [
	"Where each letter stands, in the order of letters. A rule reads the turn of a letter here, so
	 it cannot be predicted for another circle than the one projected."

	^ placements
]

{ #category : 'reporting' }
PVProjectedLetters >> probeRows [
	"For each letter, how many of its faces show their middle; then the pixels where one letter
	 hides another and those between two, all asked of the projection itself."

	| faces |
	faces := self faceProbesTestingDepth: true.
	^ (letters withIndexCollect: [ :each :index |
		   PVFactRow
			   name: 'Letter ' , index printString , ' shows'
			   value: (faces count: [ :probe | probe letterIndex = index ]) printString , ' faces' ])
	  , {
		  (PVFactRow
			   name: 'One hides another at'
			   value: ((self overlapProbesTestingDepth: true) collect: [ :each | each pixel ])
					   printString).
		  (PVFactRow name: 'Nothing between two at' value: self gapProbes printString) }
]

{ #category : 'private' }
PVProjectedLetters >> probesTestingDepth: aBoolean where: aBlock [
	"The middle of every face of every letter, as a probe of what shows there, where the block
	 accepts the letter, the face's place in the recording and what was found."

	^ Array streamContents: [ :stream |
		  letters withIndexDo: [ :each :letterIndex |
			  each letter faces withIndexDo: [ :face :faceIndex |
				  | pixel |
				  pixel := each pixelOf: (face pointAtTextureCoordinates: 0.5 @ 0.5).
				  (self visibleHitAt: pixel testingDepth: aBoolean) ifNotNil: [ :found |
					  ((aBlock value: letterIndex value: faceIndex value: found) and: [
						   self isAwayFromEdges: pixel testingDepth: aBoolean ]) ifTrue: [
						  stream nextPut: (PVLetterProbe
								pixel: pixel
								letterIndex: found key
								face: found value face) ] ] ] ] ]
]

{ #category : 'initialization' }
PVProjectedLetters >> setCamera: aCamera placements: somePlacements extent: aPoint [
	| viewProjection |
	viewProjection := aCamera viewProjection.
	placements := somePlacements.
	letters := somePlacements collect: [ :each |
		           PVProjectedLetterF
			           letter: PVLetterF new
			           matrix: viewProjection * each matrix
			           extent: aPoint ]
]

{ #category : 'projecting' }
PVProjectedLetters >> visibleHitAt: aPixel testingDepth: aBoolean [
	"The place of the letter that wins aPixel paired with the face of it that shows, or nil where
	 no letter is hit. With depth tested the nearest wins, without it the last one drawn."

	| hits |
	hits := Array streamContents: [ :stream |
		        letters withIndexDo: [ :each :index |
			        (each visibleHitAt: aPixel testingDepth: aBoolean) ifNotNil: [ :hit |
				        stream nextPut: index -> hit ] ] ].
	hits ifEmpty: [ ^ nil ].
	^ aBoolean
		  ifTrue: [ hits detectMin: [ :each | each value depth ] ]
		  ifFalse: [ hits last ]
]
