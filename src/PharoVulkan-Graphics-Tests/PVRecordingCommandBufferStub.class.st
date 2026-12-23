"
Stands in for a VkCommandBuffer where a test asks what was recorded, with no command buffer behind it: draw:, draw:instances: and pushConstants:layout: for what a PVDrawing records, recordImageBarrier: and recordBlitWithin:region:filter: for the mip chain of a VkImage. Each adds its selector and the arguments that matter to recorded, in order, reading a structure at once because its owner frees it after the call; nothing else is recorded.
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

{ #category : 'recording' }
PVRecordingCommandBufferStub >> draw: aCount instances: anInstanceCount [
	recorded add: #draw:instances: -> { aCount. anInstanceCount }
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

{ #category : 'recording' }
PVRecordingCommandBufferStub >> recordBlitWithin: anImage region: aBlit filter: aFilter [
	"Read now, because the image frees the region once this call returns."

	recorded add: #recordBlitWithin:region:filter: -> {
			aBlit srcSubresource mipLevel.
			aBlit dstSubresource mipLevel.
			aFilter }
]

{ #category : 'recording' }
PVRecordingCommandBufferStub >> recordImageBarrier: anImageBarrier [
	"Read now, because the image frees the barrier once this call returns."

	recorded add: #recordImageBarrier: -> {
			anImageBarrier subresourceRange baseMipLevel.
			anImageBarrier oldLayout.
			anImageBarrier newLayout }
]

{ #category : 'accessing' }
PVRecordingCommandBufferStub >> recorded [
	"Each command recorded so far, as its selector paired with its arguments, in order."

	^ recorded asArray
]
