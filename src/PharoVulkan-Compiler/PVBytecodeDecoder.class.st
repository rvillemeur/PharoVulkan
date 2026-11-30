"
Decodes Sista bytecode from a CompiledMethod into a flat list of PVBytecodeOp records, each with opcode, operands, stack effect, and PC. Stage 2 of the compiler pipeline.
"
Class {
	#name : 'PVBytecodeDecoder',
	#superclass : 'InstructionClient',
	#instVars : [
		'ops',
		'currentPc',
		'startPc'
	],
	#category : 'PharoVulkan-Compiler-Pipeline',
	#package : 'PharoVulkan-Compiler',
	#tag : 'Pipeline'
}

{ #category : 'decoding' }
PVBytecodeDecoder class >> decode: aCompiledMethod [
	"Stage one of the route: the Pharo bytecode of the method as a flat array of PVBytecodeOp.

	 The emission names the moment a reader of a recorded compile wants to see, and carries what
	 this stage produced. Outside a recording AlgoCurrentTracer answers the null tracer, so the
	 emission costs one message send; the stage is sent class-side and holds no tracer of its own,
	 which is why the tracer is read from the dynamic variable rather than passed in."

	| client stream ops |
	client := self new.
	stream := InstructionStream on: aCompiledMethod.
	client currentPc: stream pc.
	[ stream atEnd ] whileFalse: [
		stream interpretNextInstructionFor: client ].
	ops := client ops asArray.
	AlgoCurrentTracer value phase: #bytecodeDecoded data: ops.
	^ ops
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> blockReturnConstant: aValue [

	ops add:
		(PVBytecodeOp pc: startPc opcode: #returnConst operands: { aValue })
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> blockReturnTop [

	ops add:
		(PVBytecodeOp pc: startPc opcode: #returnTop operands: #(  ))
]

{ #category : 'accessing' }
PVBytecodeDecoder >> currentPc: anInteger [
	currentPc := anInteger
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> doDup [

	ops add: (PVBytecodeOp pc: startPc opcode: #dup operands: #(  ))
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> doPop [

	ops add: (PVBytecodeOp pc: startPc opcode: #pop operands: #(  ))
]

{ #category : 'initialization' }
PVBytecodeDecoder >> initialize [
	super initialize .
	ops := OrderedCollection new.
	currentPc := 0.
	startPc := 0
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> jump: offset [

	ops add: (PVBytecodeOp
			 pc: startPc
			 opcode: #jump
			 operands: { (currentPc + offset) })
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> jump: offset if: cond [

	ops add: (PVBytecodeOp pc: startPc opcode: #jumpIf operands: {
				 (currentPc + offset).
				 cond })
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> methodReturnConstant: aValue [

	ops add:
		(PVBytecodeOp pc: startPc opcode: #returnConst operands: { aValue })
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> methodReturnReceiver [

	ops add:
		(PVBytecodeOp pc: startPc opcode: #returnSelf operands: #(  ))
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> methodReturnTop [

	ops add:
		(PVBytecodeOp pc: startPc opcode: #returnTop operands: #(  ))
]

{ #category : 'accessing' }
PVBytecodeDecoder >> ops [
	"The bytecode operations I decoded, in the order the method runs them. I collect them as
	 InstructionClient calls me back, so a decoder nobody has run answers an empty collection
	 rather than nothing."

	<archRelation: #many to: #PVBytecodeOp>
	^ ops
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> pc: n [
	startPc := currentPc.
	currentPc := n
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> popIntoReceiverVariable: anIndex [

	ops add:
		(PVBytecodeOp pc: startPc opcode: #popInstVar operands: { anIndex })
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> popIntoTemporaryVariable: anIndex [

	ops add:
		(PVBytecodeOp pc: startPc opcode: #popTemp operands: { anIndex })
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> pushConstant: aValue [

	ops add:
		(PVBytecodeOp pc: startPc opcode: #pushConst operands: { aValue })
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> pushReceiver [

	ops add: (PVBytecodeOp pc: startPc opcode: #pushSelf operands: #(  ))
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> pushReceiverVariable: anIndex [

	ops add:
		(PVBytecodeOp pc: startPc opcode: #pushInstVar operands: { anIndex })
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> pushTemporaryVariable: anIndex [

	ops add:
		(PVBytecodeOp pc: startPc opcode: #pushTemp operands: { anIndex })
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> send: selector super: isSuper numArgs: numArgs [

	ops add: (PVBytecodeOp pc: startPc opcode: #send operands: {
				 selector.
				 isSuper.
				 numArgs })
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> storeIntoReceiverVariable: anIndex [

	ops add:
		(PVBytecodeOp
			 pc: startPc
			 opcode: #storeInstVar
			 operands: { anIndex })
]

{ #category : 'instruction decoding' }
PVBytecodeDecoder >> storeIntoTemporaryVariable: anIndex [

	ops add:
		(PVBytecodeOp pc: startPc opcode: #storeTemp operands: { anIndex })
]
