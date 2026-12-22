"
What a drawing whose shaders read no descriptor set hands its scene: no set layout for the pipeline, nothing to bind before the draw and nothing to release, so a scene treats the coloured drawings and the textured one alike. Key methods: setLayouts, recordBindInto:layout:, hasMipChain, destroy and lifecycleReport.
"
Class {
	#name : 'PVNoDescriptors',
	#superclass : 'Object',
	#category : 'PharoVulkan-Graphics-Textures',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Textures'
}

{ #category : 'releasing' }
PVNoDescriptors >> destroy [
]

{ #category : 'testing' }
PVNoDescriptors >> hasMipChain [
	"Nothing is sampled, so nothing can be sampled from a chain shorter than the texture's."

	^ true
]

{ #category : 'inspector' }
PVNoDescriptors >> inspectorDescriptors: aBuilder [
	"What this null object hands a scene: nothing. Read from its own answers."

	<inspectorPresentationOrder: 10 title: 'Descriptors'>
	^ PVFactRow
		  tableOf: {
				  (PVFactRow name: 'Set layouts' value: self setLayouts size printString).
				  (PVFactRow name: 'Held' value: self lifecycleReport size printString) }
		  nameColumn: 'Fact'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'reporting' }
PVNoDescriptors >> lifecycleReport [
	^ #(  )
]

{ #category : 'recording' }
PVNoDescriptors >> recordBindInto: aCommandBuffer layout: aPipelineLayout [
]

{ #category : 'accessing' }
PVNoDescriptors >> setLayouts [
	^ #(  )
]
