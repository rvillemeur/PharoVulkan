"
The hello triangle rendered into a `PVOffscreenTarget` instead of a window, so the picture can be asserted pixel by pixel: a `PVOffscreenScene` drawing a `PVTriangleDrawing`, with the same shaders, vertex data, pipeline and draw sequence as `PVHelloTriangleScene`, because a separate offscreen copy of that setup would prove only that the copy works.
Build one with `on:extent:`, send `renderOnce`, then ask `pixelAtX:y:`. `pixelRules` holds the picture to a dominant channel near each vertex, an even mix at the centroid, the clear colour in the corners and opacity everywhere.
"
Class {
	#name : 'PVOffscreenTriangleScene',
	#superclass : 'PVOffscreenScene',
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Scenes'
}

{ #category : 'constants' }
PVOffscreenTriangleScene class >> dominanceRatio [
	"How far above the other two channels a channel must be before the pixel counts as that
	 colour. Measured near a vertex: 203 against 28 and 24, so the factor has wide margin."

	^ 2
]

{ #category : 'testing' }
PVOffscreenTriangleScene class >> dominantChannelOf: aPixel [
	^ self dominantChannelOfColour: (aPixel first: 3)
]

{ #category : 'testing' }
PVOffscreenTriangleScene class >> dominantChannelOfColour: aColour [
	"Answer #red, #green or #blue when one channel of the three stands out by at least
	 dominanceRatio, and nil when none does. The rule is a ratio, so it reads a pixel's bytes
	 and a vertex's 0.0 to 1.0 floats alike, and the tests can compare the two."

	| names strongest index |
	names := #( #red #green #blue ).
	strongest := aColour inject: aColour first into: [ :best :each |
		             best max: each ].
	strongest > 0 ifFalse: [ ^ nil ].
	index := aColour indexOf: strongest.
	^ ((1 to: names size) allSatisfy: [ :other |
		   other = index or: [
			   strongest >= ((aColour at: other) * self dominanceRatio) ] ])
		  ifTrue: [ names at: index ]
		  ifFalse: [ nil ]
]

{ #category : 'hooks' }
PVOffscreenTriangleScene class >> drawingClass [
	^ PVTriangleDrawing
]

{ #category : 'constants' }
PVOffscreenTriangleScene class >> exampleExtent [
	"Big enough that a probe a quarter of the way in from a vertex lands two pixels clear of
	 the edge, small enough that reading every pixel in a test stays quick."

	^ 32 @ 32
]

{ #category : 'testing' }
PVOffscreenTriangleScene class >> isEvenlyMixed: aPixel [
	"True when all three channels carry colour and none of them dominates, which is what
	 barycentric interpolation of three different vertex colours gives at the centroid."

	^ ((aPixel first: 3) allSatisfy: [ :channel |
		   channel >= self mixedChannelFloor ]) and: [
		  (self dominantChannelOf: aPixel) isNil ]
]

{ #category : 'constants' }
PVOffscreenTriangleScene class >> mixedChannelFloor [
	"How much of each channel an evenly mixed pixel must carry. The centroid measured 76, 92
	 and 88 of 255, so a third of full brightness each; the floor sits well below that and
	 still excludes a pixel showing one pure vertex colour."

	^ 32
]

{ #category : 'constants' }
PVOffscreenTriangleScene class >> vertexProbeFraction [
	"How far from a vertex towards the centroid to probe. The vertex's own pixel lies on the
	 triangle's edge, where the rasteriser's fill rule may leave it cleared, so asking for the
	 colour there proves nothing; a quarter of the way in is unambiguously inside and still
	 close enough that one vertex colour dominates."

	^ 0.25
]

{ #category : 'measuring' }
PVOffscreenTriangleScene >> centroidPixel [
	^ self pixelAtPosition: self centroidPosition
]

{ #category : 'geometry' }
PVOffscreenTriangleScene >> centroidPosition [
	^ self drawing centroidPosition
]

{ #category : 'geometry' }
PVOffscreenTriangleScene >> cornerCoordinates [
	"The four corners of the render, which this triangle never reaches."

	| last |
	last := target extent - (1 @ 1).
	^ {
		  (0 @ 0).
		  (last x @ 0).
		  (0 @ last y).
		  last }
]

{ #category : 'measuring' }
PVOffscreenTriangleScene >> cornerPixels [
	^ self cornerCoordinates collect: [ :corner | self pixelAt: corner ]
]

{ #category : 'measuring' }
PVOffscreenTriangleScene >> coveredPixelCoordinates [
	"The coordinates of every pixel the draw reached, which is the shape of the picture
	 without its colours. Two renders that cover the same pixels rasterised the same triangle."

	| found |
	found := OrderedCollection new.
	self pixelsDo: [ :pixel :coordinate |
		(self class isCleared: pixel) ifFalse: [ found add: coordinate ] ].
	^ found asArray
]

{ #category : 'measuring' }
PVOffscreenTriangleScene >> dominantChannelNearVertex: anIndex [
	"Which of the three colours the render actually shows near one vertex. Compare it with the
	 colour the vertex data gives that vertex: if they agree, the picture has the orientation
	 the data asks for."

	^ self class dominantChannelOf: (self pixelNearVertex: anIndex)
]

{ #category : 'measuring' }
PVOffscreenTriangleScene >> nonOpaquePixelCoordinates [
	"The coordinates of every pixel that is not fully opaque, so a failing test can name them
	 rather than only report a count."

	| found |
	found := OrderedCollection new.
	self pixelsDo: [ :pixel :coordinate |
		(self class isOpaque: pixel) ifFalse: [ found add: coordinate ] ].
	^ found asArray
]

{ #category : 'geometry' }
PVOffscreenTriangleScene >> pixelAtPosition: aPosition [
	^ self pixelAt: (self pixelCoordinateOfPosition: aPosition)
]

{ #category : 'accessing' }
PVOffscreenTriangleScene >> pixelAtX: x y: y [
	^ target pixelAtX: x y: y
]

{ #category : 'geometry' }
PVOffscreenTriangleScene >> pixelCoordinateOfPosition: aPosition [
	"The pixel a clip space position falls in. Clip space runs from -1 to 1 across the whole
	 target in both axes, with y pointing down, so the arithmetic is the same for both. A
	 position on the far edge would index one past the last pixel, so the result is clamped."

	| sizes coordinates |
	sizes := {
		         target extent x.
		         target extent y }.
	coordinates := (1 to: 2) collect: [ :axis |
		               | size |
		               size := sizes at: axis.
		               ((((aPosition at: axis) + 1) / 2 * size) floor max: 0) min:
			               size - 1 ].
	^ coordinates first @ coordinates second
]

{ #category : 'measuring' }
PVOffscreenTriangleScene >> pixelNearVertex: anIndex [
	^ self pixelAtPosition: (self probePositionNearVertex: anIndex)
]

{ #category : 'testing' }
PVOffscreenTriangleScene >> pixelRules [
	"One PVPixelRule per sampled point: where it looks, the rule the render must satisfy there,
	 and the predicate that asks that rule of a pixel. The pixel tests assert the same rules
	 through the same class-side predicates, so a view built from this cannot claim a verdict
	 the suite would not reach. The colour expected near a vertex is read out of the vertex
	 data, not restated here."

	| rules |
	rules := OrderedCollection new.
	self cornerCoordinates do: [ :corner |
		rules add: (PVPixelRule
				 at: corner
				 saying: 'cleared'
				 satisfiedBy: [ :pixel | self class isCleared: pixel ]) ].
	rules add: (PVPixelRule
			 at: (self pixelCoordinateOfPosition: self centroidPosition)
			 saying: 'all three vertex colours, none dominant'
			 satisfiedBy: [ :pixel | self class isEvenlyMixed: pixel ]).
	1 to: self drawing vertexCount do: [ :vertex |
		| colour |
		colour := self class dominantChannelOfColour:
			          (self vertexColourAt: vertex).
		rules add: (PVPixelRule
				 at: (self pixelCoordinateOfPosition:
						  (self probePositionNearVertex: vertex))
				 saying: 'dominated by ' , colour
				 satisfiedBy: [ :pixel |
				 (self class dominantChannelOf: pixel) = colour ]) ].
	^ rules asArray
]

{ #category : 'measuring' }
PVOffscreenTriangleScene >> pixelsDo: aBlock [
	"Evaluate the block with every pixel of the render and its coordinates, row by row."

	0 to: target extent y - 1 do: [ :y |
		0 to: target extent x - 1 do: [ :x |
			aBlock
				value: (self pixelAtX: x y: y)
				value: x @ y ] ]
]

{ #category : 'geometry' }
PVOffscreenTriangleScene >> probePositionNearVertex: anIndex [
	"A clip space position vertexProbeFraction of the way from one vertex towards the
	 centroid, which is inside the triangle for any triangle and close to that one vertex."

	| vertex centroid fraction |
	vertex := self vertexPositionAt: anIndex.
	centroid := self centroidPosition.
	fraction := self class vertexProbeFraction.
	^ (1 to: 2) collect: [ :axis |
		  (vertex at: axis) + (((centroid at: axis) - (vertex at: axis)) * fraction) ]
]

{ #category : 'geometry' }
PVOffscreenTriangleScene >> vertexColourAt: anIndex [
	^ self drawing vertexColourAt: anIndex
]

{ #category : 'geometry' }
PVOffscreenTriangleScene >> vertexPositionAt: anIndex [
	^ self drawing vertexPositionAt: anIndex
]
