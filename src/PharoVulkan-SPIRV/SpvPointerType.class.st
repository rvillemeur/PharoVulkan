"
SPIR-V pointer type. storageClass is a SpvStorageClass integer.
"
Class {
	#name : 'SpvPointerType',
	#superclass : 'SpvType',
	#instVars : [
		'storageClass',
		'baseType'
	],
	#category : 'PharoVulkan-SPIRV-Types',
	#package : 'PharoVulkan-SPIRV',
	#tag : 'Types'
}

{ #category : 'declaring' }
SpvPointerType class >> archRelations [
	"What an instance of me holds in a slot no accessor of mine exposes. Each row is the role,
	 the multiplicity, the target and the opposite; nil names no opposite.

	 baseType is what I point at. storageClass is left undeclared: it is the integer SPIR-V uses
	 for the memory a pointer of mine reaches into, and two pointers to one base type in
	 different storage classes are different types."

	^ #( #( #baseType #one #SpvType nil ) )
]

{ #category : 'accessing' }
SpvPointerType >> baseType: t [     baseType := t
]

{ #category : 'encoding' }
SpvPointerType >> instruction [
    ^ SpvInstruction
        opcode: SpvOpcode opTypePointer
        resultType: nil
        resultId: id
        operands: { storageClass. baseType id }
]

{ #category : 'accessing' }
SpvPointerType >> key [ ^ Array with: #pointer with: storageClass with: baseType id
]

{ #category : 'accessing' }
SpvPointerType >> storageClass: s [ storageClass := s
]
