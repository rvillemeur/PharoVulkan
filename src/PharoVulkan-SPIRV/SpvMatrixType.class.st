"
SPIR-V matrix type (mat4 = vec4f x 4 columns). Used by PVSPIRVEmitter for mat4 type declarations.
"
Class {
	#name : 'SpvMatrixType',
	#superclass : 'SpvType',
	#instVars : [
		'columnType',
		'columns'
	],
	#category : 'PharoVulkan-SPIRV-Types',
	#package : 'PharoVulkan-SPIRV',
	#tag : 'Types'
}

{ #category : 'declaring' }
SpvMatrixType class >> archRelations [
	"What an instance of me holds in a slot no accessor of mine exposes. Each row is the role,
	 the multiplicity, the target and the opposite; nil names no opposite.

	 columnType is a vector type, and that is the whole of a SPIR-V matrix: a count of columns,
	 each column a vector. My own column count is an integer and is left undeclared."

	^ #( #( #columnType #one #SpvVectorType nil ) )
]

{ #category : 'accessing' }
SpvMatrixType >> columnType: x [ columnType := x
]

{ #category : 'accessing' }
SpvMatrixType >> columns [ ^ columns
]

{ #category : 'accessing' }
SpvMatrixType >> columns: x [ columns := x
]

{ #category : 'encoding' }
SpvMatrixType >> instruction [
    ^ SpvInstruction
        opcode: SpvOpcode opTypeMatrix
        resultType: nil
        resultId: id
        operands: { columnType id. columns }
]

{ #category : 'accessing' }
SpvMatrixType >> key [ ^ Array with: #matrix with: columnType id with: columns
]
