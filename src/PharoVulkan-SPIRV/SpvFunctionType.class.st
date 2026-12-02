"
SPIR-V function type. returnType and paramTypes are SpvType objects.
"
Class {
	#name : 'SpvFunctionType',
	#superclass : 'SpvType',
	#instVars : [
		'returnType',
		'paramTypes'
	],
	#category : 'PharoVulkan-SPIRV-Types',
	#package : 'PharoVulkan-SPIRV',
	#tag : 'Types'
}

{ #category : 'declaring' }
SpvFunctionType class >> archRelations [
	"What an instance of me holds in a slot no accessor of mine exposes. Each row is the role,
	 the multiplicity, the target and the opposite; nil names no opposite.

	 paramTypes are the types of the parameters, in declaration order. A signature of no
	 parameters holds none, which is a holding of many that is legitimately empty."

	^ #( #( #paramTypes #many #SpvType nil ) )
]

{ #category : 'encoding' }
SpvFunctionType >> instruction [
    | ops |
    ops := OrderedCollection with: returnType id.
    paramTypes do: [:t | ops add: t id].
    ^ SpvInstruction
        opcode: SpvOpcode opTypeFunction
        resultType: nil
        resultId: id
        operands: ops asArray
]

{ #category : 'accessing' }
SpvFunctionType >> key [
    ^ Array with: #function with: returnType id with: (paramTypes collect: [:t | t id])
]

{ #category : 'accessing' }
SpvFunctionType >> paramTypes: a [   paramTypes := a
]

{ #category : 'accessing' }
SpvFunctionType >> returnType [
	"What a function of my signature answers. My parameter types are held in a slot no accessor
	 exposes, and my class-side archRelations table declares them."

	<archRelation: #one to: #SpvType>
	^ returnType
]

{ #category : 'accessing' }
SpvFunctionType >> returnType: t [   returnType := t
]
