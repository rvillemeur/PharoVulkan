"
Stands in for a window scene where a test needs the OS close button pressed in the middle of a frame loop, with no window and no driver: renderFrame only counts, and on the frame named by closeOnFrame:watcher: it hands that watcher an OSWindowCloseEvent, as the SDL2 event loop would. Key methods: framesDrawn, closeOnFrame:watcher:.
"
Class {
	#name : 'PVClosingSceneStub',
	#superclass : 'Object',
	#instVars : [
		'framesDrawn',
		'closingFrame',
		'watcher'
	],
	#category : 'PharoVulkan-Graphics-Tests-Fixtures',
	#package : 'PharoVulkan-Graphics-Tests',
	#tag : 'Fixtures'
}

{ #category : 'initialization' }
PVClosingSceneStub >> closeOnFrame: aFrameNumber watcher: aWatcher [
	closingFrame := aFrameNumber.
	watcher := aWatcher
]

{ #category : 'accessing' }
PVClosingSceneStub >> framesDrawn [
	^ framesDrawn ifNil: [ 0 ]
]

{ #category : 'rendering' }
PVClosingSceneStub >> renderFrame [
	framesDrawn := self framesDrawn + 1.
	framesDrawn = closingFrame ifTrue: [ watcher handleEvent: OSWindowCloseEvent new ]
]
