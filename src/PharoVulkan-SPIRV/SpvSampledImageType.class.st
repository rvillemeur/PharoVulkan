"
SPIR-V sampled image type, OpTypeSampledImage: an image paired with a sampler, which is what a combined image sampler descriptor binds and what OpImageSampleImplicitLod reads. It names one operand, the image type. Key methods: imageType, instruction.
"
Class {
	#name : 'SpvSampledImageType',
	#superclass : 'SpvType',
	#instVars : [
		'imageType'
	],
	#category : 'PharoVulkan-SPIRV-Types',
	#package : 'PharoVulkan-SPIRV',
	#tag : 'Types'
}

{ #category : 'accessing' }
SpvSampledImageType >> imageType [
	"The image I pair with a sampler. A combined image sampler of a shader is a variable of my
	 type, and a sample reads through it."

	<archRelation: #one to: #SpvImageType>
	^ imageType
]

{ #category : 'accessing' }
SpvSampledImageType >> imageType: aType [
	imageType := aType
]

{ #category : 'inspector' }
SpvSampledImageType >> inspectorInstruction: aBuilder [
	"The one operand of the OpTypeSampledImage this type emits: the id of the image it pairs with
	 a sampler."

	<inspectorPresentationOrder: 10 title: 'Instruction'>
	^ PVFactRow
		  tableOf: { (PVFactRow
				   name: 'Image type'
				   value: self instruction operands first printString) }
		  nameColumn: 'Operand'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'encoding' }
SpvSampledImageType >> instruction [
	^ SpvInstruction
		  opcode: SpvOpcode opTypeSampledImage
		  resultType: nil
		  resultId: id
		  operands: { imageType id }
]

{ #category : 'accessing' }
SpvSampledImageType >> key [
	^ Array with: #sampledImage with: imageType id
]
