"
The letter F with the checkerboard on every face, rendered offscreen and held to rules predicted from the geometry rather than listed: each probe pixel is sent back through the inverse of the matrix the render pushes by a PVProjectedLetterF, which names the face that wins it and where on the texture the pixel's centre falls, and the colour of that square of the PVCheckerTexture is the rule. Two squares of each front face, one of each colour, the depth probe half a square below the column's middle, where the near and the far face carry opposite squares, and the two notches. The target is 512 pixels square, so a square of the texture covers several pixels and the linear filter reads its own colour at its middle. Key methods: predictedRulesOn:testingDepth:, pixelRules, overlapHeight, and the class-side channelTolerance and minimumSquareMargin.
"
Class {
	#name : 'PVOffscreenTexturedFScene',
	#superclass : 'PVOffscreenColouredFScene',
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Scenes'
}

{ #category : 'constants' }
PVOffscreenTexturedFScene class >> channelTolerance [
	"The byte of rounding the coloured scene allows, and the rounding of the filter on top,
	 which blends nothing at the middle of a square but carries the colour through the
	 levels it reads."

	^ 4
]

{ #category : 'hooks' }
PVOffscreenTexturedFScene class >> drawingClass [
	^ PVTexturedFDrawing
]

{ #category : 'constants' }
PVOffscreenTexturedFScene class >> exampleExtent [
	"Large enough that a square of the texture covers several pixels of every front face: at a
	 smaller target the squares fall below a pixel and the filter answers their mean instead."

	^ 512 @ 512
]

{ #category : 'constants' }
PVOffscreenTexturedFScene class >> minimumSquareMargin [
	"How far inside its square, as a fraction of the square, a probe's texture coordinate must
	 stand to be held to that square's colour. Nearer an edge the filter reads the neighbour
	 too, so a probe there says nothing either way and is left out."

	^ 0.25
]

{ #category : 'constants' }
PVOffscreenTexturedFScene class >> probeSquares [
	"The squares, in columns and rows of the texture, probed on every front face: one of each
	 colour, since a square's colour is the parity of its column and its row."

	^ { (2 @ 5). (5 @ 5) }
]

{ #category : 'private' }
PVOffscreenTexturedFScene >> isWellInsideItsSquare: aPoint [
	^ { aPoint x. aPoint y } allSatisfy: [ :coordinate |
		  | within |
		  within := (coordinate * PVCheckerTexture squaresPerSide) fractionPart.
		  (within min: 1 - within) >= self class minimumSquareMargin ]
]

{ #category : 'geometry' }
PVOffscreenTexturedFScene >> overlapHeight [
	"Half a square below the column's middle: at the middle itself both faces sit on the edge
	 between two rows, and the filter would blend them."

	^ super overlapHeight
	  + (PVLetterF columnRectangle height / PVCheckerTexture squaresPerSide / 2)
]

{ #category : 'testing' }
PVOffscreenTexturedFScene >> pixelRules [
	^ self predictedRulesOn: target extent testingDepth: testsDepth
]

{ #category : 'probes' }
PVOffscreenTexturedFScene >> predictedRulesOn: anExtent testingDepth: aBoolean [
	"The rules a render of this extent must keep, predicted pixel by pixel from the geometry.
	 A probe whose texture coordinate stands too near an edge of its square is left out, since
	 the filter blends the neighbour in there; a probe that sees no face must be cleared."

	| projected texture |
	projected := PVProjectedLetterF
		             letter: self letterF
		             matrix: self matrix
		             extent: anExtent.
	texture := PVCheckerTexture new.
	^ (self probePositions
		   collect: [ :each |
			   self
				   ruleAt: (projected pixelOf: each)
				   seeing: (projected visibleHitAt: (projected pixelOf: each) testingDepth: aBoolean)
				   on: texture ]
		   thenSelect: [ :each | each notNil ]) asArray
]

{ #category : 'probes' }
PVOffscreenTexturedFScene >> probePositions [
	"Every point probed, in the letter's own units: the squares of each front face, then the
	 depth probe, then the middle of each notch."

	^ (self letterF frontFaces flatCollect: [ :face |
		   self class probeSquares collect: [ :square |
			   face pointAtTextureCoordinates:
				   square + 0.5 / PVCheckerTexture squaresPerSide ] ])
	  , { self overlapFrontPosition } , self notchProbePositions
]

{ #category : 'private' }
PVOffscreenTexturedFScene >> ruleAt: aPixel seeing: aHit on: aTexture [
	"The rule for one probe, or nil where it says nothing: a pixel no face covers is cleared,
	 one whose texture coordinate is near an edge of its square is dropped, any other carries
	 the colour of its square."

	| colour |
	aHit ifNil: [
		^ PVPixelRule
			  at: aPixel
			  saying: 'cleared'
			  satisfiedBy: [ :pixel | self class isCleared: pixel ] ].
	(self isWellInsideItsSquare: aHit textureCoordinates) ifFalse: [ ^ nil ].
	colour := aTexture colourAtUV: aHit textureCoordinates.
	^ PVPixelRule
		  at: aPixel
		  saying: 'square ' , (aTexture squareAtUV: aHit textureCoordinates) printString
			  , ' of face ' , aHit recordingIndex printString , ' ' , colour printString
		  satisfiedBy: [ :pixel | self class isPixel: pixel theColour: colour ]
]
