"
PVLetterF is the solid letter F the two Vulkan examples draw, computed from the flat outline of the WebGL fundamentals lesson on 3D orthographic projection rather than transcribed: the lesson's page prints the eighteen-vertex flat F and one colour, not the ninety-six-vertex solid.

The flat letter is three rectangles — columnRectangle, topRungRectangle and middleRungRectangle — in the lesson's units, with the origin at the top left and y increasing down the screen, which is the direction Vulkan's y already points. Extruded by thickness, that is a front and a back face for each rectangle and one face for each of the ten edges of outlinePoints, so sixteen quads, thirty-two triangles and ninety-six vertices. Key methods: faces, which builds them all; vertexFloats, the whole vertex buffer as a position and a colour per vertex; and quadCount, vertexCount and triangleCount, counted from the outline and from the faces so the two can be held against each other.

Each face carries its own colour and no two are alike, which is what lets a probe in the offscreen gate say which face it hit. No shadow is painted into a colour: a light darkens a face, so the front and the back are as bright as the sides.
"
Class {
	#name : 'PVLetterF',
	#superclass : 'Object',
	#category : 'PharoVulkan-Graphics-Geometry',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Geometry'
}

{ #category : 'colours - back' }
PVLetterF class >> backColours [
	"One colour per rectangle, in the order rectangles answers them."

	^ {
		  self backColumnColour.
		  self backTopRungColour.
		  self backMiddleRungColour }
]

{ #category : 'colours - back' }
PVLetterF class >> backColumnColour [
	"Orange, the back of the column. Channels count from 0 to 255."

	^ #( 250 120 20 )
]

{ #category : 'colours - back' }
PVLetterF class >> backMiddleRungColour [
	"Hot pink, the back of the middle rung. Channels count from 0 to 255."

	^ #( 240 60 180 )
]

{ #category : 'colours - back' }
PVLetterF class >> backTopRungColour [
	"Cyan, the back of the top rung. Channels count from 0 to 255."

	^ #( 30 230 230 )
]

{ #category : 'constants' }
PVLetterF class >> byteCountAt: floatsPerVertex [
	"How many bytes the solid's vertices take when each holds this many four-byte floats."

	^ self new vertexCount * floatsPerVertex * PVMat4 bytesPerElement
]

{ #category : 'constants - outline' }
PVLetterF class >> columnRectangle [
	"The upright of the F, in the lesson's own units: a hundred and fifty tall and thirty wide,
	 with the origin at its top left and y increasing down the screen."

	^ 0 @ 0 corner: 30 @ 150
]

{ #category : 'colours - sides' }
PVLetterF class >> eighthSideColour [
	"The front of the column below the middle rung, facing right into the lower notch. Channels count from 0 to 255."

	^ #( 120 60 160 )
]

{ #category : 'colours - sides' }
PVLetterF class >> fifthSideColour [
	"The top edge of the middle rung. Channels count from 0 to 255."

	^ #( 240 240 120 )
]

{ #category : 'colours - sides' }
PVLetterF class >> firstSideColour [
	"The top edge of the F, the first face of the walk around its outline. Channels count from 0 to 255."

	^ #( 240 180 60 )
]

{ #category : 'constants' }
PVLetterF class >> floatsPerVertex [
	"Three floats of position and three of colour. The triangle scene writes five, since its
	 position is two-dimensional; this solid is drawn in three."

	^ 6
]

{ #category : 'colours - sides' }
PVLetterF class >> fourthSideColour [
	"The front of the column between the two rungs, facing right into the upper notch. Channels count from 0 to 255."

	^ #( 220 120 220 )
]

{ #category : 'colours - front' }
PVLetterF class >> frontColours [
	"One colour per rectangle, in the order rectangles answers them."

	^ {
		  self frontColumnColour.
		  self frontTopRungColour.
		  self frontMiddleRungColour }
]

{ #category : 'colours - front' }
PVLetterF class >> frontColumnColour [
	"Red, the front of the column. Channels count from 0 to 255."

	^ #( 230 50 60 )
]

{ #category : 'colours - front' }
PVLetterF class >> frontMiddleRungColour [
	"Indigo, the front of the middle rung. Channels count from 0 to 255."

	^ #( 80 60 240 )
]

{ #category : 'colours - front' }
PVLetterF class >> frontTopRungColour [
	"Lime, the front of the top rung. Channels count from 0 to 255."

	^ #( 170 230 40 )
]

{ #category : 'constants' }
PVLetterF class >> litFloatsPerVertex [
	"Three floats of position, three of normal and three of colour, which is what the lit pair
	 reads."

	^ PVLitFShaders attributeComponents sum
]

{ #category : 'constants' }
PVLetterF class >> litVertexByteCount [
	"How many bytes the lit solid's vertices take in a vertex buffer."

	^ self byteCountAt: self litFloatsPerVertex
]

{ #category : 'geometry' }
PVLetterF class >> marginAroundTheSolid [
	"How much wider than the letter itself the projected box is. The turned solid reaches
	 further across than the flat letter does, because its depth swings into the width, and a
	 corner outside the box would be clipped away rather than drawn."

	^ 1.2
]

{ #category : 'geometry' }
PVLetterF class >> matrixForTurn: aNumber [
	"The matrix a scene pushes to show the letter turned this far: move the solid's centre to
	 the origin, turn it about the y axis, and project the box the turned solid fits in onto
	 Vulkan's clip space. Both scenes of the F send this, so the window shows what the suite
	 asserts."

	| letterF centre |
	letterF := self new.
	centre := letterF extent / 2.0.
	^ (self projectionFor: letterF)
	  * ((self turnMatrixFor: aNumber)
		   *
		   (PVMat4
			    translationX: centre x negated
			    y: centre y negated
			    z: self thickness / -2.0))
]

{ #category : 'constants - outline' }
PVLetterF class >> middleRungRectangle [
	"The lower arm of the F, shorter than the upper one, which is what makes the letter an F
	 rather than an E or an H and what makes a turned F readable."

	^ 30 @ 60 corner: 67 @ 90
]

{ #category : 'colours - sides' }
PVLetterF class >> ninthSideColour [
	"The foot of the column. Channels count from 0 to 255."

	^ #( 240 140 100 )
]

{ #category : 'constants - outline' }
PVLetterF class >> notchRectangles [
	"The two parts of the letter's bounding box the F does not fill: the gap between the top
	 rung and the middle rung, and the gap below the middle rung. Both are read off the three
	 rectangles of the solid, so they follow the outline rather than restate it, and a render
	 can probe them to see the clear colour where the letter is absent."

	| right |
	right := self topRungRectangle right.
	^ {
		  (self columnRectangle right @ self topRungRectangle bottom
		   corner: right @ self middleRungRectangle top).
		  (self columnRectangle right @ self middleRungRectangle bottom
		   corner: right @ self columnRectangle bottom) }
]

{ #category : 'constants - outline' }
PVLetterF class >> outlinePoints [
	"The corners of the letter's outline, in the order a walk around it meets them, starting at
	 the top left. Ten points, so ten edges and ten faces around the side of the solid. The walk
	 keeps the letter's inside on its right, which is what makes the side faces' outward
	 normals point away from the solid."

	^ {
		  (0 @ 0).
		  (100 @ 0).
		  (100 @ 30).
		  (30 @ 30).
		  (30 @ 60).
		  (67 @ 60).
		  (67 @ 90).
		  (30 @ 90).
		  (30 @ 150).
		  (0 @ 150) }
]

{ #category : 'geometry' }
PVLetterF class >> projectionFor: aLetterF [
	"The box in world units the projection maps onto clip space: square, wide enough that the
	 solid stays inside it at any turn about the y axis, and deep enough on both sides of the
	 centre that no corner leaves Vulkan's nought to one depth range. The half extent is read
	 from the letter's own size, so the F fills the picture whatever the outline says."

	| half |
	half := (aLetterF extent x max: aLetterF extent y) / 2.0
	        * self marginAroundTheSolid.
	^ PVMat4
		  orthographicLeft: half negated
		  right: half
		  bottom: half
		  top: half negated
		  near: half negated
		  far: half
]

{ #category : 'constants - outline' }
PVLetterF class >> rectangles [
	"The three rectangles the flat F is made of, each of which becomes a front face and a back
	 face when the letter is extruded."

	^ {
		  self columnRectangle.
		  self topRungRectangle.
		  self middleRungRectangle }
]

{ #category : 'colours - sides' }
PVLetterF class >> secondSideColour [
	"The right edge of the top rung. Channels count from 0 to 255."

	^ #( 60 180 240 )
]

{ #category : 'colours - sides' }
PVLetterF class >> seventhSideColour [
	"The underside of the middle rung. Channels count from 0 to 255."

	^ #( 200 240 200 )
]

{ #category : 'colours - sides' }
PVLetterF class >> sideColours [
	"One colour per edge of the outline, in the order the walk meets them."

	^ {
		  self firstSideColour.
		  self secondSideColour.
		  self thirdSideColour.
		  self fourthSideColour.
		  self fifthSideColour.
		  self sixthSideColour.
		  self seventhSideColour.
		  self eighthSideColour.
		  self ninthSideColour.
		  self tenthSideColour }
]

{ #category : 'colours - sides' }
PVLetterF class >> sixthSideColour [
	"The right edge of the middle rung. Channels count from 0 to 255."

	^ #( 60 120 200 )
]

{ #category : 'colours - sides' }
PVLetterF class >> tenthSideColour [
	"The left edge of the column, the last face of the walk around the outline. Channels count from 0 to 255."

	^ #( 100 200 180 )
]

{ #category : 'constants' }
PVLetterF class >> texturedFloatsPerVertex [
	"Three floats of position and two of texture coordinate, which is what the textured pair
	 reads."

	^ PVTexturedFShaders positionComponents
	  + PVTexturedFShaders textureCoordinateComponents
]

{ #category : 'constants' }
PVLetterF class >> texturedVertexByteCount [
	"How many bytes the textured solid's vertices take in a vertex buffer."

	^ self byteCountAt: self texturedFloatsPerVertex
]

{ #category : 'constants - outline' }
PVLetterF class >> thickness [
	"How far the flat letter is extruded along z, in the same units as its outline."

	^ 30.0
]

{ #category : 'colours - sides' }
PVLetterF class >> thirdSideColour [
	"The underside of the top rung. Channels count from 0 to 255."

	^ #( 120 220 120 )
]

{ #category : 'constants - outline' }
PVLetterF class >> topRungRectangle [
	"The upper arm of the F, reaching right from the column."

	^ 30 @ 0 corner: 100 @ 30
]

{ #category : 'geometry' }
PVLetterF class >> turnMatrixFor: aNumber [
	"The turn about the y axis alone, which is what a direction such as a normal goes through:
	 it has no place to move from and nothing to project."

	^ PVMat4 rotationY: aNumber
]

{ #category : 'geometry' }
PVLetterF class >> vertexByteCount [
	"How many bytes the solid's vertices take in a vertex buffer. A scene sizes its buffer from
	 this rather than from a figure of its own."

	^ self byteCountAt: self floatsPerVertex
]

{ #category : 'constants' }
PVLetterF class >> verticesPerTriangle [
	^ 3
]

{ #category : 'geometry' }
PVLetterF >> backFaces [
	"The three faces at the far z, wound the other way round, so that their normals point away
	 from the viewer."

	^ self class rectangles withIndexCollect: [ :rectangle :index |
		  PVLetterFFace
			  corners: {
					  (self cornerAt: rectangle origin z: self class thickness).
					  (self cornerAt: rectangle topRight z: self class thickness).
					  (self cornerAt: rectangle corner z: self class thickness).
					  (self cornerAt: rectangle bottomLeft z: self class thickness) }
			  colour: (self class backColours at: index) ]
]

{ #category : 'private' }
PVLetterF >> bytesOfFloats: someFloats [
	"A float run as a vertex buffer is filled with it: four bytes a float, little endian,
	 which is the order every Vulkan implementation this project runs on reads."

	| bytes |
	bytes := ByteArray new: someFloats size * PVMat4 bytesPerElement.
	someFloats doWithIndex: [ :each :index |
		bytes
			unsignedLongAt: index - 1 * PVMat4 bytesPerElement + 1
			put: each asIEEE32BitWord
			bigEndian: false ].
	^ bytes
]

{ #category : 'private' }
PVLetterF >> cornerAt: aPoint z: aNumber [
	"One corner of the solid, from a point of the flat outline and a depth."

	^ {
		  aPoint x asFloat.
		  aPoint y asFloat.
		  aNumber asFloat }
]

{ #category : 'accessing' }
PVLetterF >> extent [
	"How wide and how tall the flat letter is, read from the outline itself."

	^ (self class outlinePoints inject: 0 @ 0 into: [ :largest :each |
		   (largest x max: each x) @ (largest y max: each y) ])
]

{ #category : 'geometry' }
PVLetterF >> faces [
	"The sixteen quads of the solid: a front and a back for each of the three rectangles, then
	 one for each edge of the outline. Built on every ask, since nothing here is mutated."

	^ self frontFaces , self backFaces , self sideFaces
]

{ #category : 'private' }
PVLetterF >> floatsOfFaces: aBlock [
	"What aBlock answers for each face, end to end in the order the faces are drawn."

	^ Array streamContents: [ :stream |
		  self faces do: [ :each | stream nextPutAll: (aBlock value: each) ] ]
]

{ #category : 'geometry' }
PVLetterF >> frontFaces [
	"The three faces at z = 0, which face the viewer: the near plane is at the smaller z, so
	 the front of the solid is the side the projection puts nearest. Wound so that the cross
	 product of the first two edges points back towards the viewer, along negative z."

	^ self class rectangles withIndexCollect: [ :rectangle :index |
		  PVLetterFFace
			  corners: {
					  (self cornerAt: rectangle origin z: 0.0).
					  (self cornerAt: rectangle bottomLeft z: 0.0).
					  (self cornerAt: rectangle corner z: 0.0).
					  (self cornerAt: rectangle topRight z: 0.0) }
			  colour: (self class frontColours at: index) ]
]

{ #category : 'inspector' }
PVLetterF >> inspectorFaces: aBuilder [
	"One row per face, with the normal its winding gives and the colour it carries, so a reader
	 sees which way each of the sixteen looks. Only reads."

	<inspectorPresentationOrder: 20 title: 'Faces'>
	^ aBuilder newTable
		  addColumn: ((SpStringTableColumn
				    title: 'Normal'
				    evaluated: [ :each | each normal printString ]) width: 220);
		  addColumn: (SpStringTableColumn
				   title: 'Colour'
				   evaluated: [ :each | each colour printString ]);
		  items: self faces;
		  yourself
]

{ #category : 'inspector' }
PVLetterF >> inspectorSolid: aBuilder [
	"The counts and the box the solid fills. The rows come from solidRows, which asks the
	 geometry's own methods and mutates nothing."

	<inspectorPresentationOrder: 10 title: 'Solid'>
	^ PVFactRow
		  tableOf: self solidRows
		  nameColumn: 'Fact'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'geometry' }
PVLetterF >> litVertexBytes [
	"The lit float run as a vertex buffer is filled with it."

	^ self bytesOfFloats: self litVertexFloats
]

{ #category : 'geometry' }
PVLetterF >> litVertexFloats [
	"The lit vertex buffer as floats: every face's six vertices, each a position, a normal and a
	 colour."

	^ self floatsOfFaces: [ :each | each litVertexFloats ]
]

{ #category : 'printing' }
PVLetterF >> printOn: aStream [
	"The counts, since every solid F is the same shape and only the counts say whether it was
	 built whole."

	aStream
		nextPutAll: self class name;
		nextPutAll: ' of ';
		print: self quadCount;
		nextPutAll: ' quads, ';
		print: self vertexCount;
		nextPutAll: ' vertices'
]

{ #category : 'accessing' }
PVLetterF >> quadCount [
	"Two faces for each rectangle of the flat letter and one for each edge of its outline,
	 counted from the outline itself rather than from the faces, so that the two can be held
	 against each other."

	^ self class rectangles size * 2 + self class outlinePoints size
]

{ #category : 'geometry' }
PVLetterF >> sideFaces [
	"One face per edge of the outline, each spanning the thickness of the solid. The walk keeps
	 the letter's inside on its right, so taking the edge first and the thickness second puts
	 each normal out of the solid."

	| points |
	points := self class outlinePoints.
	^ points withIndexCollect: [ :point :index |
		  | next |
		  next := points at: index \\ points size + 1.
		  PVLetterFFace
			  corners: {
					  (self cornerAt: point z: 0.0).
					  (self cornerAt: next z: 0.0).
					  (self cornerAt: next z: self class thickness).
					  (self cornerAt: point z: self class thickness) }
			  colour: (self class sideColours at: index) ]
]

{ #category : 'reporting' }
PVLetterF >> solidRows [
	"What a reader can ask of the solid: how many faces, triangles and vertices it draws, how
	 far it reaches in each axis, and how large its vertex buffer is. Every row asks the real
	 method, so none of them can drift from the geometry."

	^ {
		  (PVFactRow name: 'Quads' value: self quadCount printString).
		  (PVFactRow name: 'Triangles' value: self triangleCount printString).
		  (PVFactRow name: 'Vertices' value: self vertexCount printString).
		  (PVFactRow
			   name: 'Floats'
			   value: self vertexFloats size printString).
		  (PVFactRow name: 'Width' value: self extent x printString).
		  (PVFactRow name: 'Height' value: self extent y printString).
		  (PVFactRow
			   name: 'Thickness'
			   value: self class thickness printString).
		  (PVFactRow
			   name: 'Colours'
			   value: (self faces collect: [ :each | each colour ]) asSet size
					   printString) }
]

{ #category : 'geometry' }
PVLetterF >> texturedVertexBytes [
	"The textured float run as a vertex buffer is filled with it."

	^ self bytesOfFloats: self texturedVertexFloats
]

{ #category : 'geometry' }
PVLetterF >> texturedVertexFloats [
	"The textured vertex buffer as floats: every face's six vertices, each a position and a
	 texture coordinate."

	^ self floatsOfFaces: [ :each | each texturedVertexFloats ]
]

{ #category : 'accessing' }
PVLetterF >> triangleCount [
	"How many triangles the solid is drawn as, read from the vertex count rather than counted
	 again."

	^ self vertexCount / self class verticesPerTriangle
]

{ #category : 'geometry' }
PVLetterF >> vertexBytes [
	"The coloured float run as a vertex buffer is filled with it, written once here rather than
	 by each scene that uploads it."

	^ self bytesOfFloats: self vertexFloats
]

{ #category : 'accessing' }
PVLetterF >> vertexCount [
	"How many vertices the draw call is given, counted from the faces themselves."

	^ self faces inject: 0 into: [ :sum :each | sum + each vertexCount ]
]

{ #category : 'geometry' }
PVLetterF >> vertexFloats [
	"The whole vertex buffer as floats: every face's six vertices, each a position and a
	 colour, in the order the vertex attributes are declared."

	^ self floatsOfFaces: [ :each | each vertexFloats ]
]
