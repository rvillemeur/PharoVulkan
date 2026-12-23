"
PVLetterFFace is one quad of the solid letter: four corners and the colour every one of its vertices carries. Key methods: normal, the unit vector out of the solid, read from the cross product of the first two edges rather than stored; triangleCorners, the six corners of the two triangles the quad is drawn as, both keeping its winding; and vertexFloats, the thirty-six floats it contributes to the vertex buffer.

The winding is the whole of the convention: the corners are ordered so the cross product of the first two edges points away from the solid, which is what normal then answers and what the geometry test holds by stepping along it. The colour is given in channels from 0 to 255, as the constants of PVLetterF write them, and kept as the 0 to 1 the shader reads.
"
Class {
	#name : 'PVLetterFFace',
	#superclass : 'Object',
	#instVars : [
		'corners',
		'colour'
	],
	#category : 'PharoVulkan-Graphics-Geometry',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Geometry'
}

{ #category : 'constants' }
PVLetterFFace class >> cornerCount [
	"A face of this solid is a quad: four corners, drawn as two triangles."

	^ 4
]

{ #category : 'constants' }
PVLetterFFace class >> cornerTextureCoordinates [
	"Where each corner, in winding order, falls on the texture: every face maps to the whole of
	 it. A front face is wound the other way round from a side, which turns its picture by a
	 quarter and mirrors it; the checkerboard is the same picture under that, so one table
	 serves every face."

	^ #( #( 0.0 0.0 ) #( 1.0 0.0 ) #( 1.0 1.0 ) #( 0.0 1.0 ) )
]

{ #category : 'instance creation' }
PVLetterFFace class >> corners: anArrayOfCorners colour: anArrayOfChannels [
	"anArrayOfCorners holds four points, each an array of three numbers, wound so that the
	 cross product of the first two edges points out of the solid. anArrayOfChannels holds
	 three channels counting from 0 to 255, as the colour constants of PVLetterF write them."

	^ self new setCorners: anArrayOfCorners colour: anArrayOfChannels
]

{ #category : 'constants' }
PVLetterFFace class >> fullChannel [
	"A colour channel of 255 is the full one, which is how the colour constants of
	 PVLetterF are written and what the shader's 0 to 1 is reached by dividing by."

	^ 255.0
]

{ #category : 'constants' }
PVLetterFFace class >> triangleCornerIndices [
	"Which corner each of the six vertices is, for the two triangles a quad is drawn as. Both
	 keep the winding of the quad, so a face's triangles face the way the face does."

	^ #( 1 2 3 1 3 4 )
]

{ #category : 'constants' }
PVLetterFFace class >> verticesPerFace [
	"Two triangles of three vertices, since nothing here uses an index buffer."

	^ 6
]

{ #category : 'accessing' }
PVLetterFFace >> colour [
	"The three channels the shader reads, each from 0.0 to 1.0."

	^ colour
]

{ #category : 'accessing' }
PVLetterFFace >> corners [
	"The four corners, wound so that the cross product of the first two edges points out of the
	 solid."

	^ corners
]

{ #category : 'private' }
PVLetterFFace >> dot: aVector with: anotherVector [
	^ (1 to: 3) inject: 0.0 into: [ :sum :axis |
		  sum + ((aVector at: axis) * (anotherVector at: axis)) ]
]

{ #category : 'geometry' }
PVLetterFFace >> edgeFrom: aCornerIndex to: anotherCornerIndex [
	"The vector between two corners, which the normal is built from."

	| from to |
	from := corners at: aCornerIndex.
	to := corners at: anotherCornerIndex.
	^ (1 to: 3) collect: [ :each | (to at: each) - (from at: each) ]
]

{ #category : 'reporting' }
PVLetterFFace >> faceRows [
	"What a reader can ask of one face: its four corners in the order they are wound, the
	 normal that winding gives, the colour the shader reads and how much of the vertex buffer
	 it fills. Only reads."

	| rows |
	rows := corners withIndexCollect: [ :corner :index |
		        PVFactRow
			        name: 'Corner ' , index printString
			        value: corner printString ].
	^ rows , {
		  (PVFactRow name: 'Normal' value: self normal printString).
		  (PVFactRow name: 'Colour' value: colour printString).
		  (PVFactRow name: 'Vertices' value: self vertexCount printString).
		  (PVFactRow name: 'Floats' value: self vertexFloats size printString) }
]

{ #category : 'private' }
PVLetterFFace >> fractionOf: anOffset along: anEdge [
	"How far along anEdge the offset reaches, as a fraction of the edge's length."

	^ (self dot: anOffset with: anEdge) / (self dot: anEdge with: anEdge)
]

{ #category : 'inspector' }
PVLetterFFace >> inspectorFace: aBuilder [
	"The corners, the normal the winding gives and the colour. The rows come from faceRows,
	 which asks the face's own methods and mutates nothing."

	<inspectorPresentationOrder: 10 title: 'Face'>
	^ PVFactRow
		  tableOf: self faceRows
		  nameColumn: 'Fact'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'geometry' }
PVLetterFFace >> litVertexFloats [
	"The floats one face contributes to the lit vertex buffer: six vertices, each a position, the
	 normal every vertex of the face shares, and the colour."

	^ Array streamContents: [ :stream |
		  self triangleCorners do: [ :corner |
			  stream
				  nextPutAll: corner;
				  nextPutAll: self normal;
				  nextPutAll: colour ] ]
]

{ #category : 'geometry' }
PVLetterFFace >> normal [
	"The unit vector out of the solid, from the cross product of the first two edges. The
	 winding is what says which way is out, so this is read rather than stored."

	| first second cross length |
	first := self edgeFrom: 1 to: 2.
	second := self edgeFrom: 1 to: 3.
	cross := {
		         ((first at: 2) * (second at: 3)
		          - ((first at: 3) * (second at: 2))).
		         ((first at: 3) * (second at: 1)
		          - ((first at: 1) * (second at: 3))).
		         ((first at: 1) * (second at: 2)
		          - ((first at: 2) * (second at: 1))) }.
	length := (cross inject: 0.0 into: [ :sum :each | sum + (each * each) ])
		          sqrt.
	^ cross collect: [ :each | each / length ]
]

{ #category : 'texture' }
PVLetterFFace >> pointAtTextureCoordinates: aPoint [
	"The point of the face the texture coordinate aPoint falls on. Every face is a rectangle,
	 so the mapping is affine and the two edges from the first corner span it."

	| u v |
	u := self uEdge.
	v := self vEdge.
	^ (1 to: 3) collect: [ :axis |
		  (corners first at: axis) + (aPoint x * (u at: axis))
		  + (aPoint y * (v at: axis)) ]
]

{ #category : 'printing' }
PVLetterFFace >> printOn: aStream [
	"The normal and the colour, which is what tells one face of the solid from another in a
	 failure message."

	aStream
		nextPutAll: self class name;
		nextPutAll: ' normal ';
		print: self normal;
		nextPutAll: ' colour ';
		print: colour
]

{ #category : 'initialization' }
PVLetterFFace >> setCorners: anArrayOfCorners colour: anArrayOfChannels [
	anArrayOfCorners size = self class cornerCount ifFalse: [
		^ self error: 'A face of this solid is a quad of four corners' ].
	corners := anArrayOfCorners collect: [ :each |
		           each collect: [ :coordinate | coordinate asFloat ] ].
	colour := anArrayOfChannels collect: [ :each |
		          each / self class fullChannel ]
]

{ #category : 'texture' }
PVLetterFFace >> textureCoordinatesOf: aPoint [
	"The texture coordinate of a point on the face's plane: how far along each edge it lies.
	 The two edges of a rectangle are at right angles, so each coordinate is a projection
	 onto its edge alone."

	| offset |
	offset := (1 to: 3) collect: [ :axis |
		          (aPoint at: axis) - (corners first at: axis) ].
	^ (self fractionOf: offset along: self uEdge)
	  @ (self fractionOf: offset along: self vEdge)
]

{ #category : 'geometry' }
PVLetterFFace >> texturedVertexFloats [
	"The floats one face contributes to the textured vertex buffer: six vertices, each a
	 position and the point of the texture its corner falls on."

	^ Array streamContents: [ :stream |
		  self class triangleCornerIndices do: [ :index |
			  stream nextPutAll: (corners at: index).
			  stream nextPutAll:
				  (self class cornerTextureCoordinates at: index) ] ]
]

{ #category : 'geometry' }
PVLetterFFace >> triangleCorners [
	"The six corners the two triangles are drawn from, both wound the way the face is."

	^ self class triangleCornerIndices collect: [ :each | corners at: each ]
]

{ #category : 'texture' }
PVLetterFFace >> uEdge [
	"The edge the texture's u runs along: from the corner at (0, 0) to the corner at (1, 0),
	 as cornerTextureCoordinates places them."

	^ self edgeFrom: 1 to: 2
]

{ #category : 'texture' }
PVLetterFFace >> vEdge [
	"The edge the texture's v runs along: from the corner at (0, 0) to the corner at (0, 1)."

	^ self edgeFrom: 1 to: 4
]

{ #category : 'accessing' }
PVLetterFFace >> vertexCount [
	"Six, as two triangles with no index buffer."

	^ self triangleCorners size
]

{ #category : 'geometry' }
PVLetterFFace >> vertexFloats [
	"The floats one face contributes to the vertex buffer: six vertices of position and
	 colour, in the order the vertex attributes are declared."

	^ Array streamContents: [ :stream |
		  self triangleCorners do: [ :corner |
			  stream nextPutAll: corner.
			  stream nextPutAll: colour ] ]
]
