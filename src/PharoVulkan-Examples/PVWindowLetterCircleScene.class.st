"
Five lit letters F on a circle in a window, with a camera that goes round them once every exampleFrameCount frames. The letters and the light stand still, so what changes is which letter is in front, which one hides which, and the side each is seen from.

The depth image, the turn and the frame cycle are inherited from the turning F; the turn is read here as the camera's angle. camera answers the camera of the next frame, and writeFrameData puts it and the placements into the buffers before the frame is recorded. showTheCircle runs until the OS close button.
"
Class {
	#name : 'PVWindowLetterCircleScene',
	#superclass : 'PVWindowColouredFScene',
	#category : 'PharoVulkan-Examples-Scenes',
	#package : 'PharoVulkan-Examples',
	#tag : 'Scenes'
}

{ #category : 'hooks' }
PVWindowLetterCircleScene class >> drawingClass [
	^ PVLetterCircleDrawing
]

{ #category : 'running' }
PVWindowLetterCircleScene class >> showTheCircle [
	"The circle's own name for run, which the scenes below it share. The one-click examples are
	 those of PVSceneExamples that send this."

	^ self run
]

{ #category : 'constants' }
PVWindowLetterCircleScene class >> windowTitle [
	^ 'Circle of letters, camera going round'
]

{ #category : 'geometry' }
PVWindowLetterCircleScene >> aspectRatio [
	"Of the picture the driver gave, or of the one that is asked for while there is none."

	| extent |
	extent := swapchain
		          ifNil: [ self class exampleExtent ]
		          ifNotNil: [ swapchain extent ].
	^ extent x / extent y
]

{ #category : 'geometry' }
PVWindowLetterCircleScene >> camera [
	"The camera of the next frame, as far round its circle as that frame stands."

	^ self drawing cameraAtTurn: self turn aspectRatio: self aspectRatio
]

{ #category : 'accessing' }
PVWindowLetterCircleScene >> descriptors [
	^ descriptors
]

{ #category : 'inspector' }
PVWindowLetterCircleScene >> inspectorCamera: aBuilder [
	"The camera the next frame is seen from. Only reads: it draws no frame."

	<inspectorPresentationOrder: 12 title: 'Camera'>
	^ PVFactRow
		  tableOf: self camera cameraRows
		  nameColumn: 'Fact'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'rendering' }
PVWindowLetterCircleScene >> writeFrameData [
	self drawing writeFrameInto: descriptors camera: self camera atTurn: self turn
]
