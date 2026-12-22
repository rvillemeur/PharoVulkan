"
SPIR-V image type, OpTypeImage: the picture a shader samples, without the sampler that reads it. Of its seven operands only the sampled type and the dimensionality vary in this project; the other five are fixed by the one use it has, a colour picture read through a sampler, and are named class-side (`notDepth`, `notArrayed`, `singleSampled`, `readThroughASampler`, `formatOfTheView`) so no number stands in `instruction`. A shader never holds a variable of this type itself: it holds an `SpvSampledImageType`, which pairs the image with a sampler. Key methods: sampledType, dim, instruction, dim2D.
"
Class {
	#name : 'SpvImageType',
	#superclass : 'SpvType',
	#instVars : [
		'sampledType',
		'dim'
	],
	#category : 'PharoVulkan-SPIRV-Types',
	#package : 'PharoVulkan-SPIRV',
	#tag : 'Types'
}

{ #category : 'constants' }
SpvImageType class >> dim2D [
	"Dim 2D = 1: a picture of rows and columns."

	^ 1
]

{ #category : 'constants' }
SpvImageType class >> formatOfTheView [
	"Image Format Unknown = 0. A sampled image takes its format from the view bound to it, so the
	 shader names none; only a storage image must."

	^ 0
]

{ #category : 'constants' }
SpvImageType class >> notArrayed [
	"Arrayed operand 0: one picture, not a stack of layers."

	^ 0
]

{ #category : 'constants' }
SpvImageType class >> notDepth [
	"Depth operand 0: not a depth image, so a sample answers colour rather than a comparison."

	^ 0
]

{ #category : 'inspector' }
SpvImageType class >> operandNames [
	"What each operand of OpTypeImage is, in the order the instruction carries them."

	^ #( 'Sampled type' 'Dimensionality' 'Depth' 'Arrayed' 'Multisampled' 'Sampled'
	     'Image format' )
]

{ #category : 'constants' }
SpvImageType class >> readThroughASampler [
	"Sampled operand 1: the image is read through a sampler, never written. A storage image would
	 carry 2."

	^ 1
]

{ #category : 'constants' }
SpvImageType class >> singleSampled [
	"MS operand 0: one sample per texel."

	^ 0
]

{ #category : 'accessing' }
SpvImageType >> dim [
	^ dim
]

{ #category : 'accessing' }
SpvImageType >> dim: anInteger [
	dim := anInteger
]

{ #category : 'inspector' }
SpvImageType >> inspectorInstruction: aBuilder [
	"The seven operands of the OpTypeImage this type emits, each named, the values read from the
	 instruction so a row cannot describe an operand the serialiser does not write."

	<inspectorPresentationOrder: 10 title: 'Instruction'>
	^ PVFactRow
		  tableOf: (self class operandNames
				   with: self instruction operands
				   collect: [ :name :operand |
				   PVFactRow name: name value: operand printString ])
		  nameColumn: 'Operand'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'encoding' }
SpvImageType >> instruction [
	"Only the sampled type and the dimensionality vary here: every image this project declares is
	 a colour picture read through a sampler, which fixes the other five operands."

	^ SpvInstruction
		  opcode: SpvOpcode opTypeImage
		  resultType: nil
		  resultId: id
		  operands: {
				  sampledType id.
				  dim.
				  self class notDepth.
				  self class notArrayed.
				  self class singleSampled.
				  self class readThroughASampler.
				  self class formatOfTheView }
]

{ #category : 'accessing' }
SpvImageType >> key [
	^ Array with: #image with: sampledType id with: dim
]

{ #category : 'accessing' }
SpvImageType >> sampledType [
	"The scalar type a sample answers the components of."

	<archRelation: #one to: #SpvType>
	^ sampledType
]

{ #category : 'accessing' }
SpvImageType >> sampledType: aType [
	sampledType := aType
]
