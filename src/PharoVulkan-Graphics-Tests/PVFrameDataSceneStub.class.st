"
An offscreen coloured F that writes down the order in which a render writes its frame data and records its draw: steps holds #write and #record, in the order they came. It is how a test sees that the hook of a frame runs before the recording that depends on it.
"
Class {
	#name : 'PVFrameDataSceneStub',
	#superclass : 'PVOffscreenColouredFScene',
	#instVars : [
		'steps'
	],
	#category : 'PharoVulkan-Graphics-Tests-Fixtures',
	#package : 'PharoVulkan-Graphics-Tests',
	#tag : 'Fixtures'
}

{ #category : 'constants' }
PVFrameDataSceneStub class >> unownedSlotNames [
	^ super unownedSlotNames , #( #steps )
]

{ #category : 'accessing' }
PVFrameDataSceneStub >> steps [
	^ steps ifNil: [ steps := OrderedCollection new ]
]

{ #category : 'accessing' }
PVFrameDataSceneStub >> turn [
	"A render asks for the turn at the draw it records, which is what makes this the moment the
	 recording is seen."

	self steps add: #record.
	^ super turn
]

{ #category : 'rendering' }
PVFrameDataSceneStub >> writeFrameData [
	self steps add: #write
]
