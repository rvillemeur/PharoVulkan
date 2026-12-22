"
The letter F as one render sees it: the letter, the matrix the render pushes and the extent of the target, which together say where a point of the letter lands and which faces a pixel looks at. pixelOf: sends a point forward through the matrix; hitsAt: sends the centre of a pixel back through its inverse as a ray from the near plane to the far one and answers a PVFaceHit for every face the ray crosses inside its rectangle, in the order the faces are recorded; visibleHitAt:testingDepth: picks the one that wins the pixel, the nearest with the depth test and the last recorded without it. It is how the textured gate predicts what a probe shows from the geometry rather than from a table.
"
Class {
	#name : 'PVProjectedLetterF',
	#superclass : 'Object',
	#instVars : [
		'letter',
		'matrix',
		'inverse',
		'extent'
	],
	#category : 'PharoVulkan-Graphics-Geometry',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Geometry'
}

{ #category : 'constants' }
PVProjectedLetterF class >> edgeTolerance [
	"How far outside its unit square a texture coordinate may round and still count as on the
	 face: a point on an edge shared by two faces is on both."

	^ 1.0e-9
]

{ #category : 'instance creation' }
PVProjectedLetterF class >> letter: aLetterF matrix: aMatrix extent: aPoint [
	^ self new setLetter: aLetterF matrix: aMatrix extent: aPoint
]

{ #category : 'constants' }
PVProjectedLetterF class >> parallelRayCeiling [
	"Below this, a ray runs along the face's plane rather than through it: the face is seen
	 edge on, covers no pixel's centre, and is never the one a pixel shows."

	^ 1.0e-9
]

{ #category : 'private' }
PVProjectedLetterF >> dot: aVector with: anotherVector [
	^ (1 to: 3) inject: 0.0 into: [ :sum :axis |
		  sum + ((aVector at: axis) * (anotherVector at: axis)) ]
]

{ #category : 'accessing' }
PVProjectedLetterF >> extent [
	^ extent
]

{ #category : 'private' }
PVProjectedLetterF >> hitOf: aFace recordedAt: anIndex from: aPoint along: aRay [
	"The hit of one face by the ray, or nil where the ray runs along its plane, crosses it
	 outside the near and far planes, or crosses it outside the face's rectangle."

	| normal across depth point uv |
	normal := aFace normal.
	across := self dot: normal with: aRay.
	across abs < self class parallelRayCeiling ifTrue: [ ^ nil ].
	depth := (self
		          dot: normal
		          with: (aFace corners first with: aPoint collect: [ :corner :from |
				           corner - from ])) / across.
	(depth between: 0.0 and: 1.0) ifFalse: [ ^ nil ].
	point := aPoint with: aRay collect: [ :from :step | from + (depth * step) ].
	uv := aFace textureCoordinatesOf: point.
	((self isOnTheFace: uv x) and: [ self isOnTheFace: uv y ]) ifFalse: [ ^ nil ].
	^ PVFaceHit
		  face: aFace
		  recordingIndex: anIndex
		  depth: depth
		  textureCoordinates: uv
]

{ #category : 'projecting' }
PVProjectedLetterF >> hitsAt: aPixel [
	"Every face the centre of aPixel looks at, in the order the faces are recorded. The ray
	 runs from the near plane to the far; a face is hit where the ray crosses its plane inside
	 its rectangle and between the two planes."

	| near far ray |
	near := self pointAtDepth: 0.0 under: aPixel.
	far := self pointAtDepth: 1.0 under: aPixel.
	ray := far with: near collect: [ :to :from | to - from ].
	^ Array streamContents: [ :stream |
		  letter faces withIndexDo: [ :face :index |
			  (self hitOf: face recordedAt: index from: near along: ray)
				  ifNotNil: [ :hit | stream nextPut: hit ] ] ]
]

{ #category : 'inspector' }
PVProjectedLetterF >> inspectorProjection: aBuilder [
	"Where the front faces land, and which face wins each with depth tested and without. Only
	 reads."

	<inspectorPresentationOrder: 10 title: 'Projection'>
	^ PVFactRow
		  tableOf: self projectionRows
		  nameColumn: 'Probe'
		  valueColumn: 'Depth tested / not'
		  in: aBuilder
]

{ #category : 'private' }
PVProjectedLetterF >> isOnTheFace: aCoordinate [
	^ aCoordinate
		  between: self class edgeTolerance negated
		  and: 1 + self class edgeTolerance
]

{ #category : 'accessing' }
PVProjectedLetterF >> letter [
	^ letter
]

{ #category : 'accessing' }
PVProjectedLetterF >> matrix [
	^ matrix
]

{ #category : 'projecting' }
PVProjectedLetterF >> pixelOf: aPoint [
	"The pixel a point of the letter, in its own units, lands in: clip space runs from -1 to 1
	 across the whole target in both axes with y pointing down. A point on the far edge would
	 index one past the last pixel, so the result is clamped."

	| clip coordinates |
	clip := matrix transformX: (aPoint at: 1) y: (aPoint at: 2) z: (aPoint at: 3).
	coordinates := (1 to: 2) collect: [ :axis |
		               | size |
		               size := axis = 1
			                       ifTrue: [ extent x ]
			                       ifFalse: [ extent y ].
		               ((((clip at: axis) + 1) / 2 * size) floor max: 0) min: size - 1 ].
	^ coordinates first @ coordinates second
]

{ #category : 'projecting' }
PVProjectedLetterF >> pointAtDepth: aDepth under: aPixel [
	"The point of the letter's space the centre of aPixel sees at a depth of clip space, from
	 nought at the near plane to one at the far."

	| clipX clipY point |
	clipX := aPixel x + 0.5 / extent x * 2 - 1.
	clipY := aPixel y + 0.5 / extent y * 2 - 1.
	point := inverse transformX: clipX y: clipY z: aDepth.
	^ (point first: 3) collect: [ :each | each / point fourth ]
]

{ #category : 'reporting' }
PVProjectedLetterF >> projectionRows [
	"The extent, then for the middle of each front face the pixel it lands in and the face that
	 wins that pixel with depth tested and without, all asked of the projection itself."

	^ {
		  (PVFactRow name: 'Extent' value: extent printString).
		  (PVFactRow name: 'Faces' value: letter faces size printString) }
	  , (letter frontFaces withIndexCollect: [ :face :index |
			   | pixel |
			   pixel := self pixelOf: (face pointAtTextureCoordinates: 0.5 @ 0.5).
			   PVFactRow
				   name: 'Front face ' , index printString , ' at ' , pixel printString
				   value: (self visibleHitAt: pixel testingDepth: true) printString , ' / '
					   , (self visibleHitAt: pixel testingDepth: false) printString ])
]

{ #category : 'initialization' }
PVProjectedLetterF >> setLetter: aLetterF matrix: aMatrix extent: aPoint [
	letter := aLetterF.
	matrix := aMatrix.
	inverse := aMatrix inverse.
	extent := aPoint
]

{ #category : 'projecting' }
PVProjectedLetterF >> visibleHitAt: aPixel testingDepth: aBoolean [
	"The face that wins aPixel, or nil where none is hit. A pass that tests depth keeps the
	 nearest, since the pipeline passes a fragment of a smaller depth; one that does not keeps
	 the last face recorded over the pixel, since each draws over the one before."

	| hits |
	hits := self hitsAt: aPixel.
	hits ifEmpty: [ ^ nil ].
	^ aBoolean
		  ifTrue: [ hits detectMin: [ :each | each depth ] ]
		  ifFalse: [ hits last ]
]
