"
A SPIR-V function. Owns parameters and an ordered list of basic blocks.
The first block is the entry block. Allocated ids via module newId.
Key methods: addBlock, addParameter:, blocks, encodeInto:.
"
Class {
	#name : 'SpvFunction',
	#superclass : 'Object',
	#instVars : [
		'id',
		'module',
		'returnType',
		'functionType',
		'parameters',
		'blocks'
	],
	#category : 'PharoVulkan-SPIRV-Builder',
	#package : 'PharoVulkan-SPIRV',
	#tag : 'Builder'
}

{ #category : 'instance creation' }
SpvFunction class >> on: aModule returnType: rt functionType: ft [
    ^ self new
        module: aModule;
        id: aModule newId;
        returnType: rt;
        functionType: ft;
        yourself
]

{ #category : 'building' }
SpvFunction >> addBlock [
    "Append a new empty block with a fresh label id. Returns the block."
    | blk |
    blk := SpvBlock new
        id: module newId;
        function: self;
        initialize;
        yourself.
    blocks add: blk.
    ^ blk
]

{ #category : 'building' }
SpvFunction >> addBlockWithId: anId [
	"Append a block whose label id was reserved earlier. A structured builder names the
	 merge and continue targets in the header before it emits the body, and the blocks the
	 body adds have to precede them, so those two blocks are added last with ids taken first."

	| block |
	block := SpvBlock new
		         id: anId;
		         function: self;
		         initialize;
		         yourself.
	blocks add: block.
	^ block
]

{ #category : 'accessing' }
SpvFunction >> blocks [
	"My basic blocks, in the order they are serialized. The first one is where control enters;
	 every one of them ends in a terminator."

	<archRelation: #many to: #SpvBlock opposite: #function>
	^ blocks
]

{ #category : 'accessing' }
SpvFunction >> functionType [
	"My signature as a type of the module: the return type and the parameter types together,
	 interned like every other type so two functions of one shape name one id."

	<archRelation: #one to: #SpvFunctionType>
	^ functionType
]

{ #category : 'accessing' }
SpvFunction >> functionType: t [ functionType := t
]

{ #category : 'accessing' }
SpvFunction >> id [              ^ id
]

{ #category : 'accessing' }
SpvFunction >> id: x [           id := x
]

{ #category : 'initialization' }
SpvFunction >> initialize [

	super initialize.
	parameters := OrderedCollection new.
	blocks := OrderedCollection new
]

{ #category : 'accessing' }
SpvFunction >> module [
	"The module I belong to. I take my ids from it, so I am no use apart from it."

	<archRelation: #one to: #SpvModule opposite: #functions>
	^ module
]

{ #category : 'accessing' }
SpvFunction >> module: m [       module := m
]

{ #category : 'accessing' }
SpvFunction >> parameters [
	"My parameters, one OpFunctionParameter instruction each, in declaration order. They are
	 serialized between my header and my first block, which is where SPIR-V expects them."

	<archRelation: #many to: #SpvInstruction>
	^ parameters
]

{ #category : 'accessing' }
SpvFunction >> returnType [
	"What I answer. A compute entry point answers void; a kernel compiled as a value function
	 answers the type of its first parameter."

	<archRelation: #one to: #SpvType>
	^ returnType
]

{ #category : 'accessing' }
SpvFunction >> returnType: t [   returnType := t
]
