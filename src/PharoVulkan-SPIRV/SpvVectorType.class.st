"
SPIR-V vector type (e.g. vec3f = float32 x 3).
"
Class {
	#name : 'SpvVectorType',
	#superclass : 'SpvType',
	#instVars : [
		'componentType',
		'count'
	],
	#category : 'PharoVulkan-SPIRV-Types',
	#package : 'PharoVulkan-SPIRV',
	#tag : 'Types'
}

{ #category : 'accessing' }
SpvVectorType >> componentType [
	"The scalar type my components are. My count is an integer, and SPIR-V allows it to be two,
	 three or four."

	<archRelation: #one to: #SpvType>
	^ componentType
]

{ #category : 'accessing' }
SpvVectorType >> componentType: t [ componentType := t
]

{ #category : 'accessing' }
SpvVectorType >> count [           ^ count
]

{ #category : 'accessing' }
SpvVectorType >> count: n [        count := n
]

{ #category : 'encoding' }
SpvVectorType >> instruction [
    ^ SpvInstruction
        opcode: SpvOpcode opTypeVector
        resultType: nil
        resultId: id
        operands: { componentType id. count }
]

{ #category : 'accessing' }
SpvVectorType >> key [ ^ Array with: #vector with: componentType id with: count
]
