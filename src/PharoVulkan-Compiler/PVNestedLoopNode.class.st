"
The one nesting shape PVStructuredCFGRecognizer matches: an outer loop whose body is an inner loop, which is the shape a tiled kernel needs — walk the tiles, and inside each tile walk the elements of the tile.

The outer loop's continue target is innerMergeBlock, the block the inner loop merges into: in the bytecode that block holds the outer loop's increment and jumps back to the outer header, so it is both the inner construct's merge block and the outer construct's latch. PVSPIRVEmitter emits the outer latch as a block of its own, because a block may not be the merge block of one construct and the continue target of another.

Key methods: coveredBlocks, which the recogniser's coverage check reads to refuse a graph holding anything beyond this shape.
"
Class {
	#name : 'PVNestedLoopNode',
	#superclass : 'PVStructuredNode',
	#instVars : [
		'preheaderBlock',
		'headerBlock',
		'innerPreheaderBlock',
		'innerHeaderBlock',
		'innerBodyBlocks',
		'innerMergeBlock',
		'exitBlock'
	],
	#category : 'PharoVulkan-Compiler-Graph',
	#package : 'PharoVulkan-Compiler',
	#tag : 'Graph'
}

{ #category : 'accessing' }
PVNestedLoopNode >> coveredBlocks [
	"Every bytecode block this node accounts for. See PVSelectionNode >> coveredBlocks."

	^ ({
		   preheaderBlock.
		   headerBlock.
		   innerPreheaderBlock.
		   innerHeaderBlock } , innerBodyBlocks , {
		   innerMergeBlock.
		   exitBlock }) reject: [ :each | each isNil ]
]

{ #category : 'emitting' }
PVNestedLoopNode >> emitComputeKernelWith: aCompiler [
	"Only the compute path emits this shape: it is what a tiled kernel needs."

	^ PVSPIRVEmitter
		  compileComputeKernelNestedLoop: self
		  annotation: aCompiler annotation
		  selectorTable: aCompiler selectorTable
]

{ #category : 'accessing' }
PVNestedLoopNode >> exitBlock [
	"The block control reaches when the outer condition fails."

	<archRelation: #one to: #PVBytecodeBlock>
	^ exitBlock
]

{ #category : 'accessing' }
PVNestedLoopNode >> exitBlock: aBlock [
	exitBlock := aBlock
]

{ #category : 'accessing' }
PVNestedLoopNode >> headerBlock [
	"The block that tests the outer condition."

	<archRelation: #one to: #PVBytecodeBlock>
	^ headerBlock
]

{ #category : 'accessing' }
PVNestedLoopNode >> headerBlock: aBlock [
	headerBlock := aBlock
]

{ #category : 'accessing' }
PVNestedLoopNode >> innerBodyBlocks [
	"The blocks the inner loop runs."

	<archRelation: #many to: #PVBytecodeBlock>
	^ innerBodyBlocks
]

{ #category : 'accessing' }
PVNestedLoopNode >> innerBodyBlocks: aBlock [
	innerBodyBlocks := aBlock
]

{ #category : 'accessing' }
PVNestedLoopNode >> innerHeaderBlock [
	"The block that tests the inner condition."

	<archRelation: #one to: #PVBytecodeBlock>
	^ innerHeaderBlock
]

{ #category : 'accessing' }
PVNestedLoopNode >> innerHeaderBlock: aBlock [
	innerHeaderBlock := aBlock
]

{ #category : 'accessing' }
PVNestedLoopNode >> innerMergeBlock [
	"The block the inner loop leaves to, inside the outer body."

	<archRelation: #one to: #PVBytecodeBlock>
	^ innerMergeBlock
]

{ #category : 'accessing' }
PVNestedLoopNode >> innerMergeBlock: aBlock [
	innerMergeBlock := aBlock
]

{ #category : 'accessing' }
PVNestedLoopNode >> innerPreheaderBlock [
	"The block that runs before the inner loop, once per outer iteration."

	<archRelation: #one to: #PVBytecodeBlock>
	^ innerPreheaderBlock
]

{ #category : 'accessing' }
PVNestedLoopNode >> innerPreheaderBlock: aBlock [
	innerPreheaderBlock := aBlock
]

{ #category : 'inspector' }
PVNestedLoopNode >> inspectorRoles: aBuilder [
	"Which bytecode block fills each role, read off the node's own slots rather than off a
	 list written here, so a role added to the class shows up without this view changing.
	 The successors column is what tells the inner merge apart from the outer latch: it
	 branches back to the outer header."

	<inspectorPresentationOrder: 10 title: 'Roles'>
	^ aBuilder newTable
		  addColumn: (SpStringTableColumn title: 'Role' evaluated: [ :each |
					   each at: #role ]);
		  addColumn: (SpStringTableColumn title: 'Block' evaluated: [ :each |
					   each at: #block ]);
		  addColumn: (SpStringTableColumn title: 'Ops' evaluated: [ :each |
					   each at: #ops ]);
		  addColumn: (SpStringTableColumn title: 'Branches to' evaluated: [ :each |
					   each at: #successors ]);
		  items: self roleRows;
		  yourself
]

{ #category : 'accessing' }
PVNestedLoopNode >> preheaderBlock [
	"The block that runs before the outer loop."

	<archRelation: #one to: #PVBytecodeBlock>
	^ preheaderBlock
]

{ #category : 'accessing' }
PVNestedLoopNode >> preheaderBlock: aBlock [
	preheaderBlock := aBlock
]

{ #category : 'inspector' }
PVNestedLoopNode >> roleRowNamed: aRoleName for: aBlockOrNil [
	"A row reads the block, it never moves or renumbers it: the node is shown as the
	 recogniser left it."

	^ Dictionary newFrom: {
			  (#role -> aRoleName).
			  (#block -> (aBlockOrNil
				    ifNil: [ 'none' ]
				    ifNotNil: [ :blk | blk id printString ])).
			  (#ops -> (aBlockOrNil
				    ifNil: [ '' ]
				    ifNotNil: [ :blk | blk ops size printString ])).
			  (#successors -> (aBlockOrNil
				    ifNil: [ '' ]
				    ifNotNil: [ :blk |
					    ', ' join:
							    (blk successors collect: [ :each | each id printString ]) ])) }
]

{ #category : 'inspector' }
PVNestedLoopNode >> roleRows [
	"One row per slot of this class, in slot order. A slot holding a collection of blocks
	 contributes one row per block, so innerBodyBlocks does not print as a collection."

	| rows |
	rows := OrderedCollection new.
	self class slotNames do: [ :slotName |
		| value |
		value := self instVarNamed: slotName.
		(value isCollection and: [ value isString not ])
			ifTrue: [
				value doWithIndex: [ :each :i |
					rows add: (self
							 roleRowNamed: slotName , ' ' , i printString
							 for: each) ] ]
			ifFalse: [ rows add: (self roleRowNamed: slotName for: value) ] ].
	^ rows
]

{ #category : 'simulating' }
PVNestedLoopNode >> simulationsWith: ann selectorTable: st [
	"Simulate my seven blocks with one shared register numbering, and infer the types over
	 that numbering. A header is simulated from the definitions its loop is entered with,
	 because those registers are the ones the emitter redirects onto the phi results. The
	 blocks a header leads to are simulated from the definitions it leaves, because its
	 condition may assign a temporary. The inner loop takes over no register the outer header
	 assigned, because the exit block reads those after the inner loop. The exit block inherits the
	 preheader's stack residue, because the preheader may leave a value the code after the
	 loop pops."

	| preheaderSim outerHeaderSim innerPreSim innerHeaderSim innerBodySim innerMergeSim exitSim |
	preheaderSim := (PVBlockSimulator new
		                 simulateBlock: self preheaderBlock
		                 initialTempDefs: ann paramTempDefs
		                 startingNextReg: ann params size + 1)
		                withOneRegisterPerTemporary.
	outerHeaderSim := PVBlockSimulator new
		                  simulateBlock: self headerBlock
		                  initialTempDefs: preheaderSim tempDefs
		                  startingNextReg: preheaderSim nextReg.
	innerPreSim := (PVBlockSimulator new
		                simulateBlock: self innerPreheaderBlock
		                initialTempDefs: outerHeaderSim tempDefs
		                startingNextReg: outerHeaderSim nextReg)
		               withOneRegisterPerTemporaryKeeping:
			               (outerHeaderSim registersAssignedSince: preheaderSim).
	innerHeaderSim := PVBlockSimulator new
		                  simulateBlock: self innerHeaderBlock
		                  initialTempDefs: innerPreSim tempDefs
		                  startingNextReg: innerPreSim nextReg.
	innerBodySim := PVBlockSimulator new
		                simulateBlock: self innerBodyBlocks first
		                initialTempDefs: innerHeaderSim tempDefs
		                startingNextReg: innerHeaderSim nextReg.
	innerMergeSim := PVBlockSimulator new
		                 simulateBlock: self innerMergeBlock
		                 initialTempDefs: innerHeaderSim tempDefs
		                 startingNextReg: innerBodySim nextReg.
	exitSim := PVBlockSimulator new
		           simulateBlock: self exitBlock
		           initialTempDefs: outerHeaderSim tempDefs
		           startingNextReg: innerMergeSim nextReg
		           initialStack: preheaderSim stack.
	^ Dictionary newFrom: {
			  (#preheader -> preheaderSim).
			  (#outerHeader -> outerHeaderSim).
			  (#innerPreheader -> innerPreSim).
			  (#innerHeader -> innerHeaderSim).
			  (#innerBody -> innerBodySim).
			  (#innerMerge -> innerMergeSim).
			  (#exit -> exitSim).
			  (#typeMap -> (PVBlockSimulation
				    typesOver: {
						    preheaderSim.
						    outerHeaderSim.
						    innerPreSim.
						    innerHeaderSim.
						    innerBodySim.
						    innerMergeSim.
						    exitSim }
				    annotation: ann
				    selectorTable: st) second) }
]
