"
The camera as the device holds it: a uniform buffer of one matrix and the one descriptor set the vertex half reads it through. on: builds the buffer, the set layout the pipeline is created against, the pool and the set. writeCamera: puts the matrix of a PVCamera into the buffer, which a frame does before it records and after the fence of the frame before, so the device never reads a matrix half written. setLayouts, recordBindInto:layout:, hasMipChain and destroy are what a scene asks of any descriptors; lifecycleReport and inspectorLifecycle: show what is still held.
"
Class {
	#name : 'PVCameraDescriptors',
	#superclass : 'Object',
	#instVars : [
		'uniformBuffer',
		'setLayout',
		'pool',
		'set'
	],
	#category : 'PharoVulkan-Graphics-Pipeline',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Pipeline'
}

{ #category : 'constants' }
PVCameraDescriptors class >> buffersPerSet [
	"The set holds the camera's matrix alone: one uniform buffer."

	^ 1
]

{ #category : 'instance creation' }
PVCameraDescriptors class >> on: aVkContext [
	^ self new initializeOn: aVkContext
]

{ #category : 'constants' }
PVCameraDescriptors class >> setsPerDrawing [
	"One camera to a drawing, so its pool gives out one set."

	^ 1
]

{ #category : 'releasing' }
PVCameraDescriptors >> destroy [
	"Reverse creation order, each slot nilled so a second call is safe. The pool frees its set,
	 so the set is only let go of."

	set := nil.
	pool ifNotNil: [
		pool destroy.
		pool := nil ].
	setLayout ifNotNil: [
		setLayout destroy.
		setLayout := nil ].
	uniformBuffer ifNotNil: [
		uniformBuffer destroy.
		uniformBuffer := nil ]
]

{ #category : 'testing' }
PVCameraDescriptors >> hasMipChain [
	"Nothing is sampled, so nothing can be sampled from a chain shorter than the texture's."

	^ true
]

{ #category : 'initialization' }
PVCameraDescriptors >> initializeOn: aVkContext [
	| device |
	device := aVkContext device.
	uniformBuffer := VkBuffer
		                 on: device
		                 size: PVMat4 byteCount
		                 usage: VkBufferUsage uniformBufferBit.
	setLayout := VkDescriptorSetLayout on: device.
	setLayout
		addUniformBufferBinding: PVKernelExamples cameraBinding
		stageFlags: VkShaderStage vertexBit.
	setLayout create.
	pool := VkDescriptorPool
		        on: device
		        maxSets: self class setsPerDrawing
		        descriptorCount: self class buffersPerSet
		        type: VkDescriptorType uniformBuffer.
	set := pool allocateSet: setLayout.
	set updateUniformBuffer: uniformBuffer atBinding: PVKernelExamples cameraBinding
]

{ #category : 'inspector' }
PVCameraDescriptors >> inspectorLifecycle: aBuilder [
	"What the descriptors still hold of what the device gave out. Only reads."

	<inspectorPresentationOrder: 10 title: 'Lifecycle'>
	^ PVFactRow
		  tableOf: (self lifecycleReport collect: [ :each |
				   PVFactRow name: each key value: each value ])
		  nameColumn: 'Slot'
		  valueColumn: 'Held'
		  in: aBuilder
]

{ #category : 'reporting' }
PVCameraDescriptors >> lifecycleReport [
	"Each slot the device filled, paired with whether it is still held, read from the class's
	 own slots so one added later cannot be left out."

	^ self class allInstVarNames collect: [ :each |
		  each -> ((self instVarNamed: each)
			   ifNil: [ PVVertexScene releasedLabel ]
			   ifNotNil: [ PVVertexScene liveLabel ]) ]
]

{ #category : 'recording' }
PVCameraDescriptors >> recordBindInto: aCommandBuffer layout: aPipelineLayout [
	aCommandBuffer bindGraphicsDescriptorSets: { set } pipelineLayout: aPipelineLayout
]

{ #category : 'accessing' }
PVCameraDescriptors >> setLayouts [
	^ { setLayout }
]

{ #category : 'accessing' }
PVCameraDescriptors >> uniformBuffer [
	^ uniformBuffer
]

{ #category : 'writing' }
PVCameraDescriptors >> writeCamera: aCamera [
	"What the vertex half places every point of the world with, from the next submission on."

	uniformBuffer copyFromByteArray: aCamera viewProjection pushConstantBytes
]
