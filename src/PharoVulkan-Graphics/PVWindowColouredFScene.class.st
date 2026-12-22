"
I draw the solid letter F in a window and turn it about the y axis, one revolution every `exampleFrameCount` frames, which is what makes the extruded sides and the depth test visible: a still picture of the F seen square on shows neither.
I am a `PVWindowScene` drawing a `PVColouredFDrawing`. What I add is the one depth image every framebuffer shares, built by `buildDepthImageOfExtent:` and released by `destroyDepthImage`; one is enough because the fence lets only one frame be in flight at a time. `turn` asks `turnForFrame:ofCount:` where the frames drawn so far put the letter, and the drawing pushes the matrix of that turn, the same `PVLetterF class >> matrixForTurn:` the offscreen scene renders with, so the window shows the picture the suite asserts.
`turnTheF` is my name for `run`; `turnTheFWith:` is the bounded run. The one-click example is `PVSceneExamples class >> openTurningColouredF`.
"
Class {
	#name : 'PVWindowColouredFScene',
	#superclass : 'PVWindowScene',
	#instVars : [
		'depthImage'
	],
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Scenes'
}

{ #category : 'hooks' }
PVWindowColouredFScene class >> drawingClass [
	^ PVColouredFDrawing
]

{ #category : 'geometry' }
PVWindowColouredFScene class >> turnForFrame: anInteger ofCount: aCount [
	"How far round the y axis the F stands on one frame of a run of aCount frames. The first
	 frame shows it square on and the frame after the last would be back there, so the run is
	 one revolution however many frames it is cut into."

	^ Float twoPi * (anInteger - 1) / aCount
]

{ #category : 'running' }
PVWindowColouredFScene class >> turnTheF [
	"The F's own name for run. The one-click example is PVSceneExamples class >>
	 openTurningColouredF, and it sends this."

	^ self run
]

{ #category : 'running' }
PVWindowColouredFScene class >> turnTheFWith: aBlock [
	"The bounded run of the F: one revolution spread over exampleFrameCount frames, fewer if
	 the OS close button is pressed first, the block evaluated on the live scene before the
	 teardown. The loop stays written here rather than shared, because a gate holds each
	 bounded run to handing its own loop to the method that reads the watcher."	^ self
		  openWindowTitled: self windowTitle
		  extent: self exampleExtent
		  during: [ :context :backendWindow :watcher |
			  | scene |
			  scene := self prepare: context backendWindow: backendWindow.
			  [
			  self
				  renderFramesOf: scene
				  atMost: self exampleFrameCount
				  until: watcher.
			  aBlock value: scene ] ensure: [ scene destroy ] ]
]

{ #category : 'constants' }
PVWindowColouredFScene class >> windowTitle [
	^ 'Turning F'
]

{ #category : 'depth' }
PVWindowColouredFScene >> buildDepthImageOfExtent: aPoint [
	"The depth attachment the window path draws against, in a format the device accepts as a
	 depth-stencil attachment. A solid needs it so the nearest face wins each pixel."

	depthImage := VkImage
		              on: ctx device
		              format: ctx physicalDevice depthAttachmentFormat
		              extent: aPoint
		              usage: VkImageUsage depthStencilAttachmentBit.
	depthImage createView.
	^ depthImage
]

{ #category : 'depth' }
PVWindowColouredFScene >> depthImage [
	"The one depth attachment every framebuffer of this scene draws against."

	^ depthImage
]

{ #category : 'depth' }
PVWindowColouredFScene >> destroyDepthImage [
	depthImage ifNotNil: [
		depthImage destroy.
		depthImage := nil ]
]

{ #category : 'inspector' }
PVWindowColouredFScene >> inspectorTurn: aBuilder [
	"Where in the revolution the scene stands, read through turnReport, so the view cannot
	 drift from the turn renderFrame pushes. It reads slots only: opening it submits nothing
	 and draws no frame."

	<inspectorPresentationOrder: 10 title: 'Turn'>
	^ PVFactRow
		  tableOf: (self turnReport collect: [ :each |
				   PVFactRow name: each key value: each value ])
		  nameColumn: 'Property'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'geometry' }
PVWindowColouredFScene >> matrix [
	"The matrix the next frame pushes: the letter turned as far as this frame stands round the
	 revolution."

	^ self drawing matrixForTurn: self turn
]

{ #category : 'geometry' }
PVWindowColouredFScene >> turn [
	"How far round the y axis the next frame draws the F. The frames drawn so far decide it,
	 so every exampleFrameCount frames make one revolution, however long the window stays open."

	^ self class
		  turnForFrame: framesDrawn + 1
		  ofCount: self class exampleFrameCount
]

{ #category : 'reporting' }
PVWindowColouredFScene >> turnReport [
	"Name and value pairs for where in the revolution the scene stands: the frames already
	 drawn, the turn the next frame pushes, in degrees, and the frames one revolution takes.
	 Read from the slots and from the same class-side function renderFrame asks, so the report
	 cannot name a turn the next frame would not use."

	^ {
		  ('frames drawn' -> framesDrawn printString).
		  ('turn in degrees' -> (self turn radiansToDegrees roundTo: 0.01) printString).
		  ('frames in a revolution' -> self class exampleFrameCount printString) }
]
