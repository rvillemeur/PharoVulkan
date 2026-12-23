"
One pixel the gate of the circle of letters looks at, with what shows there: the place of the letter in the order of the draw, and the face of it that wins the pixel. PVProjectedLetters finds these in faceProbesTestingDepth: and overlapProbesTestingDepth:, and PVOffscreenLetterCircleScene turns each into a pixel rule. Key methods: pixel, letterIndex, face, and probeRows, which inspectorProbe: shows.
"
Class {
	#name : 'PVLetterProbe',
	#superclass : 'Object',
	#instVars : [
		'pixel',
		'letterIndex',
		'face'
	],
	#category : 'PharoVulkan-Graphics-Geometry',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Geometry'
}

{ #category : 'instance creation' }
PVLetterProbe class >> pixel: aPoint letterIndex: anInteger face: aFace [
	^ self new setPixel: aPoint letterIndex: anInteger face: aFace
]

{ #category : 'accessing' }
PVLetterProbe >> face [
	^ face
]

{ #category : 'inspector' }
PVLetterProbe >> inspectorProbe: aBuilder [
	"Where the gate looks and what it expects to see there. The rows come from probeRows, which
	 only reads."

	<inspectorPresentationOrder: 10 title: 'Probe'>
	^ PVFactRow
		  tableOf: self probeRows
		  nameColumn: 'Fact'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'accessing' }
PVLetterProbe >> letterIndex [
	"The place of the letter that shows, in the order the letters are drawn."

	^ letterIndex
]

{ #category : 'accessing' }
PVLetterProbe >> pixel [
	^ pixel
]

{ #category : 'reporting' }
PVLetterProbe >> probeRows [
	^ {
		  (PVFactRow name: 'Pixel' value: pixel printString).
		  (PVFactRow name: 'Letter' value: letterIndex printString).
		  (PVFactRow name: 'Face' value: face printString) }
]

{ #category : 'initialization' }
PVLetterProbe >> setPixel: aPoint letterIndex: anInteger face: aFace [
	pixel := aPoint.
	letterIndex := anInteger.
	face := aFace
]
