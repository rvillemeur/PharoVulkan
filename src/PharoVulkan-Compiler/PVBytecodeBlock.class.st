"
A contiguous range of Sista bytecodes forming one CFG block. Holds start PC, end PC, successor PCs, and the list of decoded PVBytecodeOp instructions. Produced by PVCFGBuilder.
"
Class {
	#name : 'PVBytecodeBlock',
	#superclass : 'Object',
	#instVars : [
		'id',
		'ops',
		'successors',
		'predecessors'
	],
	#category : 'PharoVulkan-Compiler-Bytecode',
	#package : 'PharoVulkan-Compiler',
	#tag : 'Bytecode'
}

{ #category : 'accessing' }
PVBytecodeBlock >> id [
^ id
]

{ #category : 'accessing' }
PVBytecodeBlock >> id: n [
	id := n
]

{ #category : 'initialization' }
PVBytecodeBlock >> initialize [

	super initialize.
	ops := OrderedCollection new.
	successors := OrderedCollection new.
	predecessors := OrderedCollection new
]

{ #category : 'testing' }
PVBytecodeBlock >> isFallThrough [
	^ self terminator isNil
]

{ #category : 'accessing' }
PVBytecodeBlock >> ops [
	"The bytecode operations of this block, in order: everything between the jump that reaches it
	 and the jump that leaves it."

	<archRelation: #many to: #PVBytecodeOp>
	^ ops
]

{ #category : 'accessing' }
PVBytecodeBlock >> predecessors [
	"The blocks control reaches this one from. The entry block has none, and a block with more
	 than one is where a branch merges."

	<archRelation: #many to: #PVBytecodeBlock opposite: #successors>
	^ predecessors
]

{ #category : 'accessing' }
PVBytecodeBlock >> predecessors: c [
	predecessors := c
]

{ #category : 'accessing' }
PVBytecodeBlock >> successors [
	"The blocks control can reach from this one: the fall-through, the jump target, or both at a
	 branch. The builder wires both sides at once, so a block in here holds me as a predecessor."

	<archRelation: #many to: #PVBytecodeBlock opposite: #predecessors>
	^ successors
]

{ #category : 'accessing' }
PVBytecodeBlock >> successors: c [
	successors := c
]

{ #category : 'accessing' }
PVBytecodeBlock >> terminator [

	| last |
	ops isEmpty ifTrue: [ ^ nil ].
	last := ops last.
	^ (#( #jump #jumpIf #returnTop #returnSelf ) includes: last opcode)
		  ifTrue: [ last ]
]
