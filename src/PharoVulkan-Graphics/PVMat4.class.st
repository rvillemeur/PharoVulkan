"
PVMat4 is a four-by-four matrix of floats, stored column by column, which is the order SPIR-V's ColMajor decoration, a Vulkan push constant and a uniform block expect. Key methods: the class-side identity, translationX:y:z:, rotationX:, rotationY:, rotationZ:, orthographicLeft:right:bottom:top:near:far:, perspectiveFieldOfView:aspectRatio:near:far: and lookAtFrom:to:up:, the instance-side * whose right-hand operand maps a point first, transformX:y:z:, which answers the four homogeneous coordinates a vertex shader would compute, and writeInto:at:, which writes the sixty-four bytes the driver reads. The class-side dot:with:, cross:with: and unit: work on plain arrays of three coordinates.

Both projections write Vulkan's clip space, not WebGL's: depth spans 0 to 1 rather than -1 to 1, and no y flip is applied, because Vulkan's y already points down the screen. The rotations are right-handed, each sending one axis towards the next. Sixteen elements are required, since a shorter array would be read past its end and would write fewer than sixty-four bytes without raising anything.
"
Class {
	#name : 'PVMat4',
	#superclass : 'Object',
	#instVars : [
		'elements'
	],
	#category : 'PharoVulkan-Graphics-Geometry',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Geometry'
}

{ #category : 'constants' }
PVMat4 class >> byteCount [
	"How many bytes a matrix occupies where a driver or a shader reads it: sixteen
	 single-precision floats, which is the size of the push constant range the letter F
	 declares."

	^ self elementCount * self bytesPerElement
]

{ #category : 'constants' }
PVMat4 class >> bytesPerElement [
	"An element is a 32-bit float, which is what a shader reads a matrix as and what the
	 push constant block holds."

	^ 4
]

{ #category : 'arithmetic' }
PVMat4 class >> cross: aVector with: anotherVector [
	"The vector square to both, right-handed: x crossed with y is z."

	^ {
		  ((aVector at: 2) * (anotherVector at: 3)) - ((aVector at: 3) * (anotherVector at: 2)).
		  ((aVector at: 3) * (anotherVector at: 1)) - ((aVector at: 1) * (anotherVector at: 3)).
		  ((aVector at: 1) * (anotherVector at: 2)) - ((aVector at: 2) * (anotherVector at: 1)) }
]

{ #category : 'arithmetic' }
PVMat4 class >> dot: aVector with: anotherVector [
	"The dot product of two vectors of three coordinates. A vector is a plain array in this
	 package, so the sum stands beside the matrix that turns such vectors."

	^ (1 to: 3) inject: 0.0 into: [ :sum :axis |
		  sum + ((aVector at: axis) * (anotherVector at: axis)) ]
]

{ #category : 'constants' }
PVMat4 class >> elementCount [
	"Four columns of four, so sixteen floats and sixty-four push-constant bytes."

	^ 16
]

{ #category : 'instance creation' }
PVMat4 class >> elements: anArray [
	"anArray holds the sixteen elements column by column, which is the order SPIR-V's ColMajor
	 decoration and Vulkan's push constants expect."

	^ self new setElements: anArray
]

{ #category : 'instance creation' }
PVMat4 class >> identity [
	^ self elements: #( 1.0 0.0 0.0 0.0
		    0.0 1.0 0.0 0.0
		    0.0 0.0 1.0 0.0
		    0.0 0.0 0.0 1.0 )
]

{ #category : 'instance creation' }
PVMat4 class >> lookAtFrom: eye to: target up: up [
	"The matrix that moves the world in front of an eye standing at one point and looking at
	 another: the target lies straight ahead along z, and up points to the top of the picture,
	 which is negative y. The rows are the axes of the picture as the world sees them, and the
	 fourth column brings the eye to the origin."

	| ahead across down |
	ahead := self unit: (target with: eye collect: [ :to :from | to - from ]).
	across := self unit: (self cross: (up collect: [ :each | each negated ]) with: ahead).
	down := self cross: ahead with: across.
	^ self elements: { across first. down first. ahead first. 0.0.
			across second. down second. ahead second. 0.0.
			across third. down third. ahead third. 0.0.
			(self dot: across with: eye) negated.
			(self dot: down with: eye) negated.
			(self dot: ahead with: eye) negated.
			1.0 }
]

{ #category : 'instance creation' }
PVMat4 class >> orthographicLeft: left right: right bottom: bottom top: top near: near far: far [
	"The box in world units that fills Vulkan's clip space: x and y span -1 to 1 and z spans 0
	 to 1, which is where Vulkan puts depth and where the WebGL lesson this F comes from puts
	 -1 to 1 instead. Vulkan's y already points down the screen, so the -1 edge of the cube is
	 at top, not at bottom, and no flip is applied on top of that."

	| width height depth |
	width := right - left.
	height := bottom - top.
	depth := far - near.
	^ self elements: { 2.0 / width. 0.0. 0.0. 0.0.
			0.0. 2.0 / height. 0.0. 0.0.
			0.0. 0.0. 1.0 / depth. 0.0.
			(right + left) / width * -1.0.
			(bottom + top) / height * -1.0.
			near / depth * -1.0.
			1.0 }
]

{ #category : 'instance creation' }
PVMat4 class >> perspectiveFieldOfView: radians aspectRatio: aRatio near: near far: far [
	"What an eye at the origin sees along z, squeezed into Vulkan's clip space: the fourth
	 coordinate is the distance ahead, so what the hardware divides by it shrinks with it, and
	 depth runs from 0 on the near plane to 1 on the far one. The field of view is the vertical
	 one, and the ratio is the width of the picture over its height. As in the orthographic
	 matrix, y points down on both sides and nothing is flipped."

	| scale depth |
	scale := 1.0 / (radians / 2.0) tan.
	depth := far / (far - near).
	^ self elements: { scale / aRatio. 0.0. 0.0. 0.0.
			0.0. scale. 0.0. 0.0.
			0.0. 0.0. depth. 1.0.
			0.0. 0.0. near * depth * -1.0. 0.0 }
]

{ #category : 'instance creation' }
PVMat4 class >> rotationX: radians [
	"A right-handed turn about x: it sends y towards z."

	| c s |
	c := radians cos.
	s := radians sin.
	^ self elements: { 1.0. 0.0. 0.0. 0.0.
			0.0. c. s. 0.0.
			0.0. s negated. c. 0.0.
			0.0. 0.0. 0.0. 1.0 }
]

{ #category : 'instance creation' }
PVMat4 class >> rotationY: radians [
	"A right-handed turn about y: it sends z towards x. This is the turn the window scene
	 applies to the F."

	| c s |
	c := radians cos.
	s := radians sin.
	^ self elements: { c. 0.0. s negated. 0.0.
			0.0. 1.0. 0.0. 0.0.
			s. 0.0. c. 0.0.
			0.0. 0.0. 0.0. 1.0 }
]

{ #category : 'instance creation' }
PVMat4 class >> rotationZ: radians [
	"A right-handed turn about z: it sends x towards y."

	| c s |
	c := radians cos.
	s := radians sin.
	^ self elements: { c. s. 0.0. 0.0.
			s negated. c. 0.0. 0.0.
			0.0. 0.0. 1.0. 0.0.
			0.0. 0.0. 0.0. 1.0 }
]

{ #category : 'constants' }
PVMat4 class >> singularPivot [
	"A pivot this close to zero after partial pivoting means the rows are dependent: the
	 matrix flattens space onto a plane and no point can be sent back."

	^ 1.0e-12
]

{ #category : 'instance creation' }
PVMat4 class >> translationX: x y: y z: z [
	^ self elements: { 1.0. 0.0. 0.0. 0.0.
			0.0. 1.0. 0.0. 0.0.
			0.0. 0.0. 1.0. 0.0.
			x asFloat. y asFloat. z asFloat. 1.0 }
]

{ #category : 'arithmetic' }
PVMat4 class >> unit: aVector [
	"The vector of length one that points the same way. One of no length points nowhere, which
	 is what a view along its own up or onto its own eye comes down to."

	| length |
	length := (self dot: aVector with: aVector) sqrt.
	length < self singularPivot ifTrue: [
		^ self error: 'A vector of no length has no direction' ].
	^ aVector collect: [ :each | each / length ]
]

{ #category : 'arithmetic' }
PVMat4 >> * aMatrix [
	"The matrix product, in the order the shader reads: in a * b, b maps the point first."

	| product |
	product := Array new: self class elementCount.
	1 to: 4 do: [ :column |
		1 to: 4 do: [ :row |
			product
				at: column - 1 * 4 + row
				put: ((1 to: 4) inject: 0.0 into: [ :sum :each |
							 sum
							 + ((self atRow: row column: each)
								  * (aMatrix atRow: each column: column)) ]) ] ].
	^ self class elements: product
]

{ #category : 'accessing' }
PVMat4 >> atRow: aRow column: aColumn [
	"Row and column both count from one. The elements are stored column by column, so a column
	 is four contiguous floats."

	^ elements at: aColumn - 1 * 4 + aRow
]

{ #category : 'private' }
PVMat4 >> augmentedRows [
	"Each row of this matrix followed by the same row of the identity."

	^ (1 to: 4) collect: [ :row |
		  ((1 to: 4) collect: [ :column | self atRow: row column: column ])
		  , ((1 to: 4) collect: [ :column |
				   row = column
					   ifTrue: [ 1.0 ]
					   ifFalse: [ 0.0 ] ]) ]
]

{ #category : 'accessing' }
PVMat4 >> elements [
	"The sixteen floats, column by column."

	^ elements
]

{ #category : 'private' }
PVMat4 >> eliminateColumn: pivotColumn in: rows [
	"Bring the largest remaining entry of the column up as the pivot, scale its row to a one
	 there, and clear the column from every other row."

	| pivotRow pivot |
	pivotRow := (pivotColumn to: 4) detectMax: [ :row |
		            ((rows at: row) at: pivotColumn) abs ].
	rows swap: pivotColumn with: pivotRow.
	pivot := (rows at: pivotColumn) at: pivotColumn.
	pivot abs < self class singularPivot ifTrue: [
		^ self error: 'A singular matrix has no inverse' ].
	rows at: pivotColumn put: ((rows at: pivotColumn) collect: [ :each | each / pivot ]).
	1 to: 4 do: [ :row |
		row = pivotColumn ifFalse: [
			| factor |
			factor := (rows at: row) at: pivotColumn.
			rows
				at: row
				put: ((rows at: row) with: (rows at: pivotColumn) collect: [ :each :pivotEach |
						 each - (factor * pivotEach) ]) ] ]
]

{ #category : 'inspector' }
PVMat4 >> inspectorMatrix: aBuilder [
	"The matrix as rows, with where it sends the origin and the three unit points. Only reads,
	 and the rows come from matrixRows, which asks the matrix's own methods."

	<inspectorPresentationOrder: 10 title: 'Matrix'>
	^ PVFactRow
		  tableOf: self matrixRows
		  nameColumn: 'Fact'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'arithmetic' }
PVMat4 >> inverse [
	"The matrix that undoes this one, by Gauss-Jordan elimination with partial pivoting on the
	 rows of the matrix beside the identity. Only the textured gate asks for it, to follow a
	 pixel back into the letter, so plain elimination over sixteen floats is enough."

	| rows |
	rows := self augmentedRows.
	1 to: 4 do: [ :pivotColumn | self eliminateColumn: pivotColumn in: rows ].
	^ self class elements: ((1 to: 4) inject: #(  ) into: [ :all :column |
			   all , ((1 to: 4) collect: [ :row | (rows at: row) at: column + 4 ]) ])
]

{ #category : 'reporting' }
PVMat4 >> matrixRows [
	"What a reader can ask of a matrix: its four rows as the arithmetic writes them, where it
	 sends the origin and the three unit points, and how many push-constant bytes it writes.
	 The derived rows ask the real methods rather than restating them, so a change to the
	 storage order shows here."

	| rows |
	rows := (1 to: 4) collect: [ :row |
		        PVFactRow
			        name: 'Row ' , row printString
			        value: ((1 to: 4) collect: [ :column |
					         self atRow: row column: column ]) printString ].
	^ rows , {
		  (PVFactRow
			   name: 'Origin maps to'
			   value: (self transformX: 0.0 y: 0.0 z: 0.0) printString).
		  (PVFactRow
			   name: 'Unit x maps to'
			   value: (self transformX: 1.0 y: 0.0 z: 0.0) printString).
		  (PVFactRow
			   name: 'Unit y maps to'
			   value: (self transformX: 0.0 y: 1.0 z: 0.0) printString).
		  (PVFactRow
			   name: 'Unit z maps to'
			   value: (self transformX: 0.0 y: 0.0 z: 1.0) printString).
		  (PVFactRow
			   name: 'Push-constant bytes'
			   value: self pushConstantByteCount printString) }
]

{ #category : 'printing' }
PVMat4 >> printOn: aStream [
	"The four rows, so a printed matrix reads as the arithmetic rather than as a flat run of
	 sixteen floats in a column order nobody reads that way."

	aStream nextPutAll: self class name.
	1 to: 4 do: [ :row |
		aStream nextPutAll: ' ('.
		1 to: 4 do: [ :column |
			column = 1 ifFalse: [ aStream space ].
			(self atRow: row column: column) printOn: aStream ].
		aStream nextPut: $) ]
]

{ #category : 'writing' }
PVMat4 >> pushConstantByteCount [
	"Sixteen 32-bit floats, which is the size of the one push-constant range the F scenes
	 declare."

	^ self class elementCount * 4
]

{ #category : 'writing' }
PVMat4 >> pushConstantBytes [
	"The bytes a frame hands vkCmdPushConstants: this matrix alone, in a block of its own."

	| bytes |
	bytes := ByteArray new: self pushConstantByteCount.
	self writeInto: bytes at: 1.
	^ bytes
]

{ #category : 'initialization' }
PVMat4 >> setElements: anArray [
	anArray size = self class elementCount ifFalse: [
		^ self error: 'A four-by-four matrix holds sixteen elements' ].
	elements := anArray collect: [ :each | each asFloat ]
]

{ #category : 'transforming' }
PVMat4 >> transformX: x y: y z: z [
	"Answers the four homogeneous coordinates this matrix maps the point to, which is what the
	 vertex shader computes for one vertex."

	| point |
	point := Array with: x asFloat with: y asFloat with: z asFloat with: 1.0.
	^ (1 to: 4) collect: [ :row |
		  ((1 to: 4) inject: 0.0 into: [ :sum :column |
			   sum + ((self atRow: row column: column) * (point at: column)) ]) ]
]

{ #category : 'writing' }
PVMat4 >> writeInto: aByteArray at: offset [
	"The sixty-four bytes vkCmdPushConstants reads: sixteen IEEE 32-bit floats, column by
	 column, little-endian. ByteArray writes the word itself, so the byte order is named rather
	 than spelled out as masks and shifts."

	elements doWithIndex: [ :each :index |
		aByteArray
			unsignedLongAt: offset + (index - 1 * 4)
			put: each asIEEE32BitWord
			bigEndian: false ]
]
