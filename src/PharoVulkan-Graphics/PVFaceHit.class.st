"
One face of the letter F a pixel of a render looks at: the face, its place in the order the faces are recorded, the depth Vulkan compares at that pixel, and the texture coordinate the pixel's centre falls on. A PVProjectedLetterF answers these, and the textured gate predicts each probe's colour from the one that wins the pixel. Key methods: face, recordingIndex, depth, textureCoordinates, and hitRows, which inspectorHit: shows.
"
Class {
	#name : 'PVFaceHit',
	#superclass : 'Object',
	#instVars : [
		'face',
		'recordingIndex',
		'depth',
		'textureCoordinates'
	],
	#category : 'PharoVulkan-Graphics-Geometry',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Geometry'
}

{ #category : 'instance creation' }
PVFaceHit class >> face: aFace recordingIndex: anInteger depth: aNumber textureCoordinates: aPoint [
	^ self new setFace: aFace recordingIndex: anInteger depth: aNumber textureCoordinates: aPoint
]

{ #category : 'accessing' }
PVFaceHit >> depth [
	^ depth
]

{ #category : 'accessing' }
PVFaceHit >> face [
	^ face
]

{ #category : 'reporting' }
PVFaceHit >> hitRows [
	^ {
		  (PVFactRow name: 'Face' value: face printString).
		  (PVFactRow name: 'Recorded' value: recordingIndex printString).
		  (PVFactRow name: 'Depth' value: depth printString).
		  (PVFactRow
			   name: 'Texture coordinates'
			   value: textureCoordinates printString) }
]

{ #category : 'inspector' }
PVFaceHit >> inspectorHit: aBuilder [
	"Which face, in which place of the recording, at what depth and where on the texture. The
	 rows come from hitRows, which only reads."

	<inspectorPresentationOrder: 10 title: 'Hit'>
	^ PVFactRow
		  tableOf: self hitRows
		  nameColumn: 'Fact'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'printing' }
PVFaceHit >> printOn: aStream [
	aStream
		nextPutAll: self class name;
		nextPutAll: ' face ';
		print: recordingIndex;
		nextPutAll: ' at ';
		print: textureCoordinates
]

{ #category : 'accessing' }
PVFaceHit >> recordingIndex [
	^ recordingIndex
]

{ #category : 'initialization' }
PVFaceHit >> setFace: aFace recordingIndex: anInteger depth: aNumber textureCoordinates: aPoint [
	face := aFace.
	recordingIndex := anInteger.
	depth := aNumber.
	textureCoordinates := aPoint
]

{ #category : 'accessing' }
PVFaceHit >> textureCoordinates [
	^ textureCoordinates
]
