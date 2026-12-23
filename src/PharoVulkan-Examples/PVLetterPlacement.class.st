"
Where one letter F of several stands: the point its middle is put on, place, and its own turn about the y axis through that middle, turn. matrix answers the two as one matrix from the letter's units to the world's, which the pixel rules predict through; floats answers them as the five floats the vertex half reads for each letter. A test holds the two answers to each other.
"
Class {
	#name : 'PVLetterPlacement',
	#superclass : 'Object',
	#instVars : [
		'place',
		'turn'
	],
	#category : 'PharoVulkan-Examples-Geometry',
	#package : 'PharoVulkan-Examples',
	#tag : 'Geometry'
}

{ #category : 'instance creation' }
PVLetterPlacement class >> at: aPoint turn: radians [
	^ self new setPlace: aPoint turn: radians
]

{ #category : 'instance creation' }
PVLetterPlacement class >> onACircleAt: radians radius: aRadius [
	"On a level circle about the origin, facing away from it. The angle runs as a camera's does,
	 so a letter and a camera at one angle look at each other."

	^ self
		  at: (((PVMat4 rotationY: radians) transformX: 0.0 y: 0.0 z: aRadius negated) first: 3)
		  turn: radians
]

{ #category : 'geometry' }
PVLetterPlacement >> floats [
	"What the vertex half reads: where the letter's own origin lands, which lets the shader turn a
	 vertex first and only add afterwards, then the cosine and the sine of the turn."

	^ ((self matrix transformX: 0.0 y: 0.0 z: 0.0) first: 3) , {
		  turn cos.
		  turn sin }
]

{ #category : 'inspector' }
PVLetterPlacement >> inspectorPlacement: aBuilder [
	"Where the letter stands and the floats the shader is given for it. Only reads."

	<inspectorPresentationOrder: 10 title: 'Placement'>
	^ PVFactRow
		  tableOf: self placementRows
		  nameColumn: 'Fact'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'geometry' }
PVLetterPlacement >> matrix [
	"From the letter's units to the world's: its middle to the origin, the turn, then the place."

	| extent |
	extent := PVLetterF new extent.
	^ (PVMat4 translationX: place first y: place second z: place third)
	  * ((PVLetterF turnMatrixFor: turn)
		   * (PVMat4
			    translationX: extent x / -2.0
			    y: extent y / -2.0
			    z: PVLetterF thickness / -2.0))
]

{ #category : 'accessing' }
PVLetterPlacement >> place [
	^ place
]

{ #category : 'reporting' }
PVLetterPlacement >> placementRows [
	^ {
		  (PVFactRow name: 'Place' value: (place collect: [ :each | each roundTo: 0.01 ]) printString).
		  (PVFactRow
			   name: 'Turn'
			   value: (turn radiansToDegrees roundTo: 0.01) printString , ' degrees').
		  (PVFactRow
			   name: 'Floats'
			   value: (self floats collect: [ :each | each roundTo: 0.0001 ]) printString) }
]

{ #category : 'initialization' }
PVLetterPlacement >> setPlace: aPoint turn: radians [
	place := aPoint.
	turn := radians
]

{ #category : 'accessing' }
PVLetterPlacement >> turn [
	^ turn
]

{ #category : 'geometry' }
PVLetterPlacement >> turnedFurtherBy: radians [
	"Another placement on the same spot, so what holds this one keeps it as it is."

	^ self class at: place turn: turn + radians
]
