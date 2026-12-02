"
SPIR-V struct type. memberTypes is an Array of SpvType.
"
Class {
	#name : 'SpvStructType',
	#superclass : 'SpvType',
	#instVars : [
		'memberTypes'
	],
	#category : 'PharoVulkan-SPIRV-Types',
	#package : 'PharoVulkan-SPIRV',
	#tag : 'Types'
}

{ #category : 'declaring' }
SpvStructType class >> archRelations [
	"What an instance of me holds in a slot no accessor of mine exposes. Each row is the role,
	 the multiplicity, the target and the opposite; nil names no opposite.

	 memberTypes are my members, in order. A member is reached by its index in a SPIR-V access
	 chain, so the order is the structure and not a detail."

	^ #( #( #memberTypes #many #SpvType nil ) )
]

{ #category : 'encoding' }
SpvStructType >> instruction [
    ^ SpvInstruction
        opcode: SpvOpcode opTypeStruct
        resultType: nil
        resultId: id
        operands: (memberTypes collect: [:t | t id]) asArray
]

{ #category : 'accessing' }
SpvStructType >> key [ ^ Array with: #struct with: (memberTypes collect: [:t | t id])
]

{ #category : 'accessing' }
SpvStructType >> memberTypes: a [  memberTypes := a
]
