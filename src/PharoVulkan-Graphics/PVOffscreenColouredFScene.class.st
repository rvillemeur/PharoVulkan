"
I draw the solid letter F, each face in its own colour, into an image of my own and read the pixels back, so a test can assert what a person would see without a window being opened. I am a `PVOffscreenScene` drawing a `PVColouredFDrawing`, turned by `exampleTurn`.
`testsDepth` decides whether my target carries a depth attachment at all. With one, the pass tests depth and the nearest face wins a pixel. Without one, the faces land in the order they are recorded, which is the control the depth tests read: at `overlapFrontPosition`, the one point where the turn puts the column's front face straight in front of its back face, the two renders differ, and a depth attachment that was never read would paint the same picture twice.
`pixelRules` is the list both the tests and my inspector view read: a colour at the middle of each front face, the clear colour in each notch of the letter, and the near face's colour at the overlap. Every colour in it is read out of `PVLetterF`, never restated.
"
Class {
	#name : 'PVOffscreenColouredFScene',
	#superclass : 'PVOffscreenScene',
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Scenes'
}

{ #category : 'constants' }
PVOffscreenColouredFScene class >> channelTolerance [
	"How far a channel read back may stand from the channel the face carries. The fragment
	 half paints the face's colour with nothing mixed in and nothing lit, and the attachment is
	 unsigned normalised, so the only difference left is the rounding of one byte."

	^ 2
]

{ #category : 'hooks' }
PVOffscreenColouredFScene class >> drawingClass [
	^ PVColouredFDrawing
]

{ #category : 'constants' }
PVOffscreenColouredFScene class >> exampleExtent [
	"The extent the gate renders at. The letter is a hundred and fifty units tall and its
	 narrowest part thirty across, so a target this size still puts several pixels inside every
	 face the pixel rules name, and reads back in a few milliseconds."

	^ 64 @ 64
]

{ #category : 'constants' }
PVOffscreenColouredFScene class >> exampleTurn [
	"How far round the y axis the gate turns the F, in radians. A turn is wanted at all because
	 the F seen square on hides its depth: every side face is edge on and every back face sits
	 exactly behind its front one. A sixth of a turn shows the sides and still leaves the
	 notches of the F empty, which is what the pixel rules state."

	^ Float pi / 6.0
]

{ #category : 'testing' }
PVOffscreenColouredFScene class >> isPixel: aPixel theColour: anArray [
	"True when the pixel carries a face's own colour, opaque. The colour is given in the
	 channels of nought to two hundred and fifty-five the letter states its faces in."

	^ (self isOpaque: aPixel) and: [
		  (1 to: anArray size) allSatisfy: [ :channel |
			  ((aPixel at: channel) - (anArray at: channel)) abs
			  <= self channelTolerance ] ]
]

{ #category : 'geometry' }
PVOffscreenColouredFScene >> frontFaceProbePositions [
	"One point at the middle of each front face, in the letter's own units: the centre of the
	 column, of the top rung and of the middle rung, all at the face's own depth of nought."

	^ PVLetterF rectangles collect: [ :each |
		  {
			  each center x asFloat.
			  each center y asFloat.
			  0.0 } ]
]

{ #category : 'accessing' }
PVOffscreenColouredFScene >> letterF [
	^ self drawing letterF
]

{ #category : 'geometry' }
PVOffscreenColouredFScene >> matrix [
	"The matrix this render pushes: the letter turned as far as the gate turns it."

	^ self drawing matrixForTurn: self turn
]

{ #category : 'geometry' }
PVOffscreenColouredFScene >> notchProbePositions [
	"One point at the middle of each notch of the letter, at the depth of the front faces.
	 Nothing of the solid stands at that depth there, and the turn is small enough that nothing
	 behind it swings across either, so the clear colour shows through."

	^ PVLetterF notchRectangles collect: [ :each |
		  {
			  each center x asFloat.
			  each center y asFloat.
			  0.0 } ]
]

{ #category : 'geometry' }
PVOffscreenColouredFScene >> overlapBackPosition [
	"The point of the column's back face that lands on the same pixel as overlapFrontPosition.
	 It is the farther of the two, so a pass that tests depth never shows its colour, and a
	 pass that does not shows it instead: the back faces are recorded after the front ones."

	| column |
	column := PVLetterF columnRectangle.
	^ {
		  (column center x - self overlapSideways) asFloat.
		  self overlapHeight asFloat.
		  PVLetterF thickness asFloat }
]

{ #category : 'geometry' }
PVOffscreenColouredFScene >> overlapFrontPosition [
	"The point of the column's front face the turn puts straight in front of the column's back
	 face. Both lie on the middle row of the column, one step across either side of its middle,
	 so each stays well inside a column thirty units wide."

	| column |
	column := PVLetterF columnRectangle.
	^ {
		  (column center x + self overlapSideways) asFloat.
		  self overlapHeight asFloat.
		  0.0 }
]

{ #category : 'geometry' }
PVOffscreenColouredFScene >> overlapHeight [
	"The height, in the letter's units, of the row of the column the overlap probe reads: its
	 middle, where both faces carry one colour each."

	^ PVLetterF columnRectangle center y
]

{ #category : 'geometry' }
PVOffscreenColouredFScene >> overlapSideways [
	"How far the turn moves a point sideways when it moves back by half the solid's thickness.
	 Two points of the column that far either side of its middle, one on the front face and one
	 on the back, therefore land on the same pixel: the turn sends z towards x, so a step back
	 is a step across of the thickness times the tangent of the turn."

	^ PVLetterF thickness * self class exampleTurn tan / 2.0
]

{ #category : 'geometry' }
PVOffscreenColouredFScene >> pixelCoordinateOfWorldPosition: anArray [
	"The pixel a point of the letter, in the letter's own units, lands in. The point goes
	 through the same matrix the render pushes, so a probe cannot disagree with what was
	 drawn, and clip space then runs from -1 to 1 across the whole target in both axes with y
	 pointing down. A point on the far edge would index one past the last pixel, so the result
	 is clamped."

	| clip sizes coordinates |
	clip := self matrix
		        transformX: (anArray at: 1)
		        y: (anArray at: 2)
		        z: (anArray at: 3).
	sizes := {
		         target extent x.
		         target extent y }.
	coordinates := (1 to: 2) collect: [ :axis |
		               | size |
		               size := sizes at: axis.
		               ((((clip at: axis) + 1) / 2 * size) floor max: 0) min:
			               size - 1 ].
	^ coordinates first @ coordinates second
]

{ #category : 'testing' }
PVOffscreenColouredFScene >> pixelRules [
	"One PVPixelRule per sampled point: where it looks, the rule the render must satisfy there,
	 and the predicate that asks that rule of a pixel. The pixel tests assert the same rules
	 through the same class-side predicates, so a view built from this cannot claim a verdict
	 the suite would not reach. Every colour expected is read out of the letter, not restated
	 here."

	| rules |
	rules := OrderedCollection new.
	self frontFaceProbePositions
		with: PVLetterF frontColours
		do: [ :probe :colour |
			rules add: (PVPixelRule
					 at: (self pixelCoordinateOfWorldPosition: probe)
					 saying: 'the front colour ' , colour printString
					 satisfiedBy: [ :pixel |
					 self class isPixel: pixel theColour: colour ]) ].
	self notchProbePositions do: [ :probe |
		rules add: (PVPixelRule
				 at: (self pixelCoordinateOfWorldPosition: probe)
				 saying: 'cleared'
				 satisfiedBy: [ :pixel | self class isCleared: pixel ]) ].
	rules add: (PVPixelRule
			 at: (self pixelCoordinateOfWorldPosition: self overlapFrontPosition)
			 saying: 'the near face of the column, not the far one'
			 satisfiedBy: [ :pixel |
			 self class isPixel: pixel theColour: PVLetterF frontColumnColour ]).
	^ rules asArray
]

{ #category : 'accessing' }
PVOffscreenColouredFScene >> turn [
	"The angle the gate turns the letter by: far enough that a side face shows."

	^ self class exampleTurn
]
