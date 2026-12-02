"
SPIR-V runtime array type (unsized, used for storage buffers).
"
Class {
	#name : 'SpvRuntimeArrayType',
	#superclass : 'SpvType',
	#instVars : [
		'elementType'
	],
	#category : 'PharoVulkan-SPIRV-Types',
	#package : 'PharoVulkan-SPIRV',
	#tag : 'Types'
}

{ #category : 'accessing' }
SpvRuntimeArrayType >> elementType [
	"What I am a run of. I have no length: a runtime array is as long as the buffer bound to it,
	 which is how a kernel reads a parameter whose size it is not told."

	<archRelation: #one to: #SpvType>
	^ elementType
]

{ #category : 'accessing' }
SpvRuntimeArrayType >> elementType: t [  elementType := t
]

{ #category : 'encoding' }
SpvRuntimeArrayType >> instruction [
    ^ SpvInstruction
        opcode: SpvOpcode opTypeRuntimeArray
        resultType: nil
        resultId: id
        operands: { elementType id }
]

{ #category : 'accessing' }
SpvRuntimeArrayType >> key [ ^ Array with: #runtimeArray with: elementType id
]
