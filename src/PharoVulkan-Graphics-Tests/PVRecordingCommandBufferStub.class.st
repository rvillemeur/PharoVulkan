"
Stands in for a VkCommandBuffer where a test asks what a PVDrawing records, with no device: draw: and pushConstants:layout: add their selector and arguments to recorded, in order, and record nothing else.
"
Class {
	#name : 'PVRecordingCommandBufferStub',
	#superclass : 'Object',
	#instVars : [
		'recorded'
	],
	#category : 'PharoVulkan-Graphics-Tests-Fixtures',
	#package : 'PharoVulkan-Graphics-Tests',
	#tag : 'Fixtures'
}

{ #category : 'recording' }
PVRecordingCommandBufferStub >> draw: aCount [
	recorded add: #draw: -> aCount
]

{ #category : 'initialization' }
PVRecordingCommandBufferStub >> initialize [
	super initialize.
	recorded := OrderedCollection new
]

{ #category : 'recording' }
PVRecordingCommandBufferStub >> pushConstants: aByteArray layout: aLayout [
	recorded add: #pushConstants:layout: -> { aByteArray. aLayout }
]

{ #category : 'accessing' }
PVRecordingCommandBufferStub >> recorded [
	"Each command recorded so far, as its selector paired with its arguments, in order."

	^ recorded asArray
]
