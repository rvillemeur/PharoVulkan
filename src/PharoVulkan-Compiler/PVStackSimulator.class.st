"
Simulates the Sista stack machine symbolically to convert stack-based bytecode ops into register IR (PVRegisterOp). Assigns virtual register ids to each stack slot. Stage 3 of the pipeline.
"
Class {
	#name : 'PVStackSimulator',
	#superclass : 'Object',
	#instVars : [
		'stack',
		'nextReg',
		'tempDefs',
		'regOps',
		'handlers'
	],
	#category : 'PharoVulkan-Compiler-Pipeline',
	#package : 'PharoVulkan-Compiler',
	#tag : 'Pipeline'
}

{ #category : 'simulating' }
PVStackSimulator class >> simulate: aBytecodeOpArray [
	^ self new simulate: aBytecodeOpArray
]

{ #category : 'simulating' }
PVStackSimulator class >> simulate: aBytecodeOpArray paramCount: n [
	"Stage two: the register operations the bytecode leaves behind once the stack is simulated
	 away. The emission carries them, read by AlgoCurrentTracer for the same reason as stage one."

	| registerOps |
	registerOps := self new simulate: aBytecodeOpArray paramCount: n.
	AlgoCurrentTracer value phase: #registersSimulated data: registerOps.
	^ registerOps
]

{ #category : 'initialization' }
PVStackSimulator >> initialize [
super initialize.
stack := OrderedCollection new.
nextReg := 0.
tempDefs := Dictionary new.
regOps := OrderedCollection new.
self initializeHandlers
]

{ #category : 'initialization' }
PVStackSimulator >> initializeHandlers [
	"One block per bytecode operation, grouped by what the group does to the register file: the
	 stack alone, the temporaries, the instance variables, the values that come from outside the
	 register file, the returns and the send."

	handlers := Dictionary new.
	self initializeStackHandlers.
	self initializeTemporaryHandlers.
	self initializeInstanceVariableHandlers.
	self initializeLiteralHandlers.
	self initializeReturnHandlers.
	self initializeSendHandler
]

{ #category : 'initialization' }
PVStackSimulator >> initializeInstanceVariableHandlers [
	"A read defines a register from outside the register file; a write reads one and defines
	 nothing. The store and the pop differ only in whether the value stays on the stack."

	handlers at: #pushInstVar put: [ :op |
		stack addLast: (self
				 newRegisterFrom: #instVar
				 at: op pc
				 literal: op operands first) ].
	handlers at: #storeInstVar put: [ :op |
		regOps add: (PVRegisterOp
				 pc: op pc
				 opcode: #storeInstVar
				 result: nil
				 inputs: { stack last }
				 literal: op operands first) ].
	handlers at: #popInstVar put: [ :op |
		regOps add: (PVRegisterOp
				 pc: op pc
				 opcode: #storeInstVar
				 result: nil
				 inputs: { stack removeLast }
				 literal: op operands first) ]
]

{ #category : 'initialization' }
PVStackSimulator >> initializeLiteralHandlers [
	"A constant and the receiver each define a register and push it."

	handlers at: #pushConst put: [ :op |
		stack addLast: (self
				 newRegisterFrom: #const
				 at: op pc
				 literal: op operands first) ].
	handlers at: #pushSelf put: [ :op |
		stack addLast: (self newRegisterFrom: #self at: op pc literal: nil) ]
]

{ #category : 'initialization' }
PVStackSimulator >> initializeReturnHandlers [
	"Three ways out of the method. A return of a constant defines the register it returns first,
	 because the constant is not on the stack. A return of self carries no input at all."

	handlers at: #returnConst put: [ :op |
		| register |
		register := self
			            newRegisterFrom: #const
			            at: op pc
			            literal: op operands first.
		regOps add: (PVRegisterOp
				 pc: op pc
				 opcode: #return
				 result: nil
				 inputs: { register }
				 literal: nil) ].
	handlers at: #returnTop put: [ :op |
		regOps add: (PVRegisterOp
				 pc: op pc
				 opcode: #return
				 result: nil
				 inputs: { stack last }
				 literal: nil) ].
	handlers at: #returnSelf put: [ :op |
		regOps add: (PVRegisterOp
				 pc: op pc
				 opcode: #returnSelf
				 result: nil
				 inputs: #(  )
				 literal: nil) ]
]

{ #category : 'initialization' }
PVStackSimulator >> initializeSendHandler [
	"The arguments come off the stack in reverse, so they are reversed back: the inputs of a
	 send read receiver first and then the arguments in source order."

	handlers at: #send put: [ :op |
		| selector argumentRegisters receiverRegister register |
		selector := op operands first.
		argumentRegisters := (1 to: op operands third) collect: [ :each |
			                     stack removeLast ].
		receiverRegister := stack removeLast.
		register := self newReg.
		regOps add: (PVRegisterOp
				 pc: op pc
				 opcode: #send
				 result: register
				 inputs: { receiverRegister } , argumentRegisters reversed asArray
				 literal: selector).
		stack addLast: register ]
]

{ #category : 'initialization' }
PVStackSimulator >> initializeStackHandlers [
	"The two operations that only move the stack and define no register."

	handlers at: #dup put: [ :op | stack addLast: stack last ].
	handlers at: #pop put: [ :op | stack removeLast ]
]

{ #category : 'initialization' }
PVStackSimulator >> initializeTemporaryHandlers [
	"A temporary is a name for a register: tempDefs says which one. A read of a temporary never
	 written answers a fresh register, which is how an argument enters the simulation."

	handlers at: #pushTemp put: [ :op |
		| register |
		register := tempDefs at: op operands first ifAbsent: [ self newReg ].
		stack addLast: register ].
	handlers at: #popTemp put: [ :op |
		| register |
		register := stack removeLast.
		tempDefs at: op operands first put: register.
		regOps add: (PVRegisterOp
				 pc: op pc
				 opcode: #move
				 result: register
				 inputs: { register }
				 literal: nil) ].
	handlers at: #storeTemp put: [ :op | tempDefs at: op operands first put: stack last ]
]

{ #category : 'private' }
PVStackSimulator >> newReg [
	nextReg := nextReg + 1.
	^ nextReg
]

{ #category : 'simulating' }
PVStackSimulator >> newRegisterFrom: anOpcode at: aPc literal: aLiteral [
	"Answer a fresh register, defined by one operation that reads no register. An instance
	 variable read, a constant and the receiver all have this shape: the value comes from
	 outside the register file, so the operation carries a literal and no input."

	| register |
	register := self newReg.
	regOps add: (PVRegisterOp
			 pc: aPc
			 opcode: anOpcode
			 result: register
			 inputs: #(  )
			 literal: aLiteral).
	^ register
]

{ #category : 'accessing' }
PVStackSimulator >> nextReg [
^ nextReg
]

{ #category : 'accessing' }
PVStackSimulator >> nextReg: n [
	nextReg := n
]

{ #category : 'accessing' }
PVStackSimulator >> regOps [
	"The register operations I produced while walking the bytecode. I start with none and add
	 one per operation that writes, so an unrun simulator answers an empty collection."

	<archRelation: #many to: #PVRegisterOp>
	^ regOps
]

{ #category : 'simulating' }
PVStackSimulator >> simulate: aBytecodeOpArray [
	aBytecodeOpArray do: [ :op | self simulateOp: op ].
	^ regOps asArray
]

{ #category : 'simulating' }
PVStackSimulator >> simulate: aBytecodeOpArray paramCount: n [
0 to: n - 1 do: [ :i | tempDefs at: i put: i + 1 ].
nextReg := n.
aBytecodeOpArray do: [ :op | self simulateOp: op ].
^ regOps asArray
]

{ #category : 'simulating' }
PVStackSimulator >> simulateOp: op [
(handlers at: op opcode ifAbsent: [nil]) ifNotNil: [:blk | blk value: op]
]

{ #category : 'accessing' }
PVStackSimulator >> stack [
^ stack
]

{ #category : 'accessing' }
PVStackSimulator >> tempDefs [
^ tempDefs
]
