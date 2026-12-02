"
A SPIR-V basic block. Owns an ordered list of non-terminator instructions plus
exactly one terminator. Every block must be terminated before the function is serialized.
Key methods: addInstruction:, terminate:, isTerminated.
"
Class {
	#name : 'SpvBlock',
	#superclass : 'Object',
	#instVars : [
		'id',
		'function',
		'instructions',
		'terminator'
	],
	#category : 'PharoVulkan-SPIRV-Builder',
	#package : 'PharoVulkan-SPIRV',
	#tag : 'Builder'
}

{ #category : 'building' }
SpvBlock >> addInstruction: anInstruction [
    "Append a non-terminator instruction. Raises if block is already terminated."
    self isTerminated ifTrue: [ Error signal: 'Block already terminated' ].
    instructions add: anInstruction
]

{ #category : 'accessing' }
SpvBlock >> function [
	"The function I am a block of. My id comes from its module, and my place among its blocks is
	 what a branch to me names."

	<archRelation: #one to: #SpvFunction opposite: #blocks>
	^ function
]

{ #category : 'accessing' }
SpvBlock >> function: f [   function := f
]

{ #category : 'accessing' }
SpvBlock >> id [            ^ id
]

{ #category : 'accessing' }
SpvBlock >> id: x [         id := x
]

{ #category : 'initialization' }
SpvBlock >> initialize [

	super initialize.
	instructions := OrderedCollection new
]

{ #category : 'accessing' }
SpvBlock >> instructions [
	"What I do, in order, up to but not including the instruction that leaves me. A phi belongs
	 at my head; a merge instruction belongs immediately before my terminator."

	<archRelation: #many to: #SpvInstruction>
	^ instructions
]

{ #category : 'testing' }
SpvBlock >> isTerminated [  ^ terminator notNil
]

{ #category : 'building' }
SpvBlock >> prependInstruction: anInstruction [
	instructions addFirst: anInstruction
]

{ #category : 'building' }
SpvBlock >> terminate: anInstruction [
    "Set the terminator. Raises if block is already terminated."
    self isTerminated ifTrue: [ Error signal: 'Block already has a terminator' ].
    terminator := anInstruction
]

{ #category : 'accessing' }
SpvBlock >> terminator [
	"The one instruction that leaves me: a branch, a conditional branch, a return or a kill. A
	 block without one is a module no driver accepts, which is why I keep it apart from the rest."

	<archRelation: #one to: #SpvInstruction>
	^ terminator
]
