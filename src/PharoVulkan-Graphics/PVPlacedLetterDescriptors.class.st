"
What the circle of letters reads besides its vertices: the camera, inherited with its uniform buffer and its set, and a second vertex buffer that holds the five floats of each letter. writePlacements: fills that buffer from PVLetterPlacement objects, which a frame does with writeCamera: before it records; recordBindInto:layout: binds the set and the buffer.
"
Class {
	#name : 'PVPlacedLetterDescriptors',
	#superclass : 'PVCameraDescriptors',
	#instVars : [
		'placementBuffer'
	],
	#category : 'PharoVulkan-Graphics-Pipeline',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Pipeline'
}

{ #category : 'constants' }
PVPlacedLetterDescriptors class >> bytesPerLetter [
	"Read from the pair that declares the attributes, so the buffer and the stride are one figure."

	^ PVPlacedLitFShaders instanceComponents sum * PVMat4 bytesPerElement
]

{ #category : 'instance creation' }
PVPlacedLetterDescriptors class >> on: aVkContext letters: aCount [
	^ self new initializeOn: aVkContext letters: aCount
]

{ #category : 'releasing' }
PVPlacedLetterDescriptors >> destroy [
	placementBuffer ifNotNil: [
		placementBuffer destroy.
		placementBuffer := nil ].
	super destroy
]

{ #category : 'initialization' }
PVPlacedLetterDescriptors >> initializeOn: aVkContext letters: aCount [
	self initializeOn: aVkContext.
	placementBuffer := VkBuffer
		                   on: aVkContext device
		                   size: aCount * self class bytesPerLetter
		                   usage: VkBufferUsage vertexBufferBit
]

{ #category : 'accessing' }
PVPlacedLetterDescriptors >> placementBuffer [
	^ placementBuffer
]

{ #category : 'recording' }
PVPlacedLetterDescriptors >> recordBindInto: aCommandBuffer layout: aPipelineLayout [
	super recordBindInto: aCommandBuffer layout: aPipelineLayout.
	aCommandBuffer
		bindVertexBuffer: placementBuffer
		atBinding: VkGraphicsPipeline instanceBufferBinding
]

{ #category : 'writing' }
PVPlacedLetterDescriptors >> writePlacements: somePlacements [
	"The floats of every letter, one after the other, in the order the letters are drawn."

	| floats bytes |
	floats := somePlacements flatCollect: [ :each | each floats ].
	bytes := ByteArray new: floats size * PVMat4 bytesPerElement.
	floats withIndexDo: [ :each :index |
		bytes
			unsignedLongAt: index - 1 * PVMat4 bytesPerElement + 1
			put: each asIEEE32BitWord
			bigEndian: false ].
	placementBuffer copyFromByteArray: bytes
]
