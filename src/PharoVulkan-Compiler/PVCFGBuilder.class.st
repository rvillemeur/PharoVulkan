"
Builds the control-flow graph from a flat list of PVBytecodeOp instructions. Identifies basic block boundaries at jump targets, wires successor edges, and returns an array of PVBytecodeBlock. Stage 4 of the pipeline.
"
Class {
	#name : 'PVCFGBuilder',
	#superclass : 'Object',
	#category : 'PharoVulkan-Compiler-Pipeline',
	#package : 'PharoVulkan-Compiler',
	#tag : 'Pipeline'
}

{ #category : 'building' }
PVCFGBuilder class >> blocksAtLeaders: sortedLeaders [
	"One empty block per leader, numbered from one in the order the leaders run, answered as a
	 dictionary from the leader's program counter to its block."

	| blockMap |
	blockMap := Dictionary new.
	sortedLeaders doWithIndex: [ :pc :index |
		| block |
		block := PVBytecodeBlock new initialize.
		block id: index.
		blockMap at: pc put: block ].
	^ blockMap
]

{ #category : 'building' }
PVCFGBuilder class >> buildBytecodeBlocks: bytecodeOps [
	"Stage four: split flat bytecodeOps into PVBytecodeBlocks, wired to their successors and
	 predecessors.

	 The emission carries the blocks, and it is emitted on the degenerate path too: a reader of
	 a recording has to see that the stage ran and found nothing, rather than see the stage
	 missing."

	| leaders blockMap blocks |
	bytecodeOps isEmpty ifTrue: [
		AlgoCurrentTracer value phase: #blocksBuilt data: #(  ).
		^ #(  ) ].
	leaders := self leaderPcsIn: bytecodeOps.
	blockMap := self blocksAtLeaders: leaders.
	self fill: blockMap atLeaders: leaders from: bytecodeOps.
	blocks := (leaders collect: [ :pc | blockMap at: pc ]) asArray.
	self wire: blocks through: blockMap.
	AlgoCurrentTracer value phase: #blocksBuilt data: blocks.
	^ blocks
]

{ #category : 'building' }
PVCFGBuilder class >> fill: blockMap atLeaders: sortedLeaders from: bytecodeOps [
	"Each operation belongs to the block whose leader is the highest program counter at or below
	 it, which is how a jump into the middle of a straight run cuts that run in two."

	bytecodeOps do: [ :op |
		| leader |
		leader := (sortedLeaders select: [ :pc | pc <= op pc ]) last.
		(blockMap at: leader) ops add: op ]
]

{ #category : 'building' }
PVCFGBuilder class >> leaderPcsIn: bytecodeOps [
	"The program counters a basic block can start at: the first operation, every jump target, and
	 whatever follows a jump. Answered sorted, because the blocks are numbered in that order and
	 an operation belongs to the last leader at or before it."

	| leaders |
	leaders := Set new.
	leaders add: bytecodeOps first pc.
	bytecodeOps doWithIndex: [ :op :index |
		(#( #jump #jumpIf ) includes: op opcode) ifTrue: [
			leaders add: op operands first.
			index < bytecodeOps size ifTrue: [
				leaders add: (bytecodeOps at: index + 1) pc ] ] ].
	^ leaders asSortedCollection
]

{ #category : 'building' }
PVCFGBuilder class >> link: aBlock to: aBlockOrNil [
	"Nothing to link when the target is not a leader: such a jump leaves the method, and the
	 block it ends has no successor inside the graph."

	aBlockOrNil ifNil: [ ^ self ].
	aBlock successors add: aBlockOrNil.
	aBlockOrNil predecessors add: aBlock
]

{ #category : 'building' }
PVCFGBuilder class >> wire: blocks through: blockMap [
	"Successors and predecessors, from the terminator of each block. A block ending in no jump
	 falls through to the next one; a jump reaches its target alone; a conditional jump reaches
	 the next block first and then its target, which is the order the successors are read back
	 in. A block ending in a return reaches nothing."

	blocks doWithIndex: [ :block :index |
		| terminator next |
		terminator := block terminator.
		next := index < blocks size
			        ifTrue: [ blocks at: index + 1 ]
			        ifFalse: [ nil ].
		(terminator isNil or: [ terminator opcode = #jumpIf ]) ifTrue: [
			self link: block to: next ].
		(terminator notNil and: [ #( #jump #jumpIf ) includes: terminator opcode ]) ifTrue: [
			self link: block to: (blockMap at: terminator operands first ifAbsent: [ nil ]) ] ]
]
