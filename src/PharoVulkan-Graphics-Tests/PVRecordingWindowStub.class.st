"
Stands in for the OSWindow an OS event names, where a test needs to know whether the event's default action ran: destroy, the close default, and renderer, the resize default, only count, so a test can state that a close request left the window standing and that any other event still ran its default. Key methods: destroyCount, rendererAskCount.
"
Class {
	#name : 'PVRecordingWindowStub',
	#superclass : 'Object',
	#instVars : [
		'destroyCount',
		'rendererAskCount'
	],
	#category : 'PharoVulkan-Graphics-Tests-Fixtures',
	#package : 'PharoVulkan-Graphics-Tests',
	#tag : 'Fixtures'
}

{ #category : 'actions' }
PVRecordingWindowStub >> destroy [
	destroyCount := self destroyCount + 1
]

{ #category : 'accessing' }
PVRecordingWindowStub >> destroyCount [
	^ destroyCount ifNil: [ 0 ]
]

{ #category : 'accessing' }
PVRecordingWindowStub >> renderer [
	rendererAskCount := self rendererAskCount + 1.
	^ nil
]

{ #category : 'accessing' }
PVRecordingWindowStub >> rendererAskCount [
	^ rendererAskCount ifNil: [ 0 ]
]
