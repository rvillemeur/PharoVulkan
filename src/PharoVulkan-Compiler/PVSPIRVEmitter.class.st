"
I emit a SPIR-V module from the register operations a kernel method decodes to. Stage 8 of the compiler pipeline, and the only class that writes SPIR-V instructions for compiled Pharo code.
I handle straight-line code, one ifTrue:ifFalse: (compileSelection:...), one whileTrue: (compileLoop:...), an outer loop holding an inner one (compileComputeKernelNestedLoop:...), and the vertex and fragment shader entry points.
Every compile method is an instance method, and takes neither a typeMap nor a selectorTable: both are slots of mine. My class side keeps the same selector as a short entry that builds me, fills the two slots and sends it, so a caller needs no instance of its own; on the compute path the typeMap is inferred from the per-block simulations, so the driver fills that slot as soon as it has them.
The other class-side methods are the constants a module carries -- buffer element types, strides, capabilities, the cooperative matrix order -- read by this project and by VectorGraphics-Vulkan. A structured node answers its own block simulations (simulationsWith:selectorTable:), and PVBlockSimulation answers the phis and the merge stack over them.
"
Class {
	#name : 'PVSPIRVEmitter',
	#superclass : 'SpvModuleEmitter',
	#instVars : [
		'annotation',
		'regMap',
		'outputVarIds',
		'isVoidMain',
		'demandBuiltIns',
		'sharedVariables',
		'typeMap',
		'selectorTable'
	],
	#category : 'PharoVulkan-Compiler-Pipeline',
	#package : 'PharoVulkan-Compiler',
	#tag : 'Pipeline'
}

{ #category : 'documentation' }
PVSPIRVEmitter class >> archRelations [
	"What an instance of me holds in a slot no accessor of mine exposes. Each row is the role,
	 the multiplicity, the target and the opposite; nil names no opposite.

	 sharedVariables are the workgroup-shared arrays I declared while emitting a kernel that
	 takes one, one global variable per shared parameter.

	 regMap, typeMap, outputVarIds, demandBuiltIns and isVoidMain are left undeclared: they hold
	 SPIR-V result ids, which are integers, and a flag. An arrow to Integer would say nothing
	 about the route."

	^ #( #( #sharedVariables #many #SpvGlobalVariable nil ) )
]

{ #category : 'constants' }
PVSPIRVEmitter class >> bufferElementTypes [
	"The element type symbol each kernel buffer type holds. One source for the type the
	 emitter declares, the stride it decorates the runtime array with, the capabilities a
	 half buffer needs and the parameter types PVKernelCompiler takes for compute."
	 
	"The three role types hold the same elements as a plain buffer and differ only in
	 which cooperative matrix operand they feed. The role belongs to the type because a
	 cooperative matrix type is fixed to one role in SPIR-V, so a load has to know the
	 role before it knows anything else."

	^ Dictionary newFrom: {
			  (#bufferOf_f32 -> #f32).
			  (#bufferOf_i32 -> #i32).
			  (#bufferOf_f16 -> #f16).
			  (#matrixABufferOf_f16 -> #f16).
			  (#matrixBBufferOf_f16 -> #f16).
			  (#accumulatorBufferOf_f32 -> #f32) }
]

{ #category : 'constants' }
PVSPIRVEmitter class >> bufferMemberIndex [
	"A kernel buffer struct holds exactly one member: the runtime array."
	^ 0
]

{ #category : 'constants' }
PVSPIRVEmitter class >> bufferMemberOffset [
	^ 0
]

{ #category : 'reflecting' }
PVSPIRVEmitter class >> capabilitiesDeclaredFor: aBufferTypeSymbol [
	"Asked of a throwaway emitter, so the answer is what an emitted module carries."

	^ self new capabilitiesDeclaredFor: aBufferTypeSymbol
]

{ #category : 'compiling' }
PVSPIRVEmitter class >> compileComputeKernel: regOps annotation: ann typeMap: aTypeMap selectorTable: st [
	^ self new
			typeMap: aTypeMap;
			selectorTable: st;
			compileComputeKernel: regOps annotation: ann
]

{ #category : 'compiling' }
PVSPIRVEmitter class >> compileComputeKernelLoop: loopNode annotation: ann selectorTable: st [
	^ self new
			selectorTable: st;
			compileComputeKernelLoop: loopNode annotation: ann
]

{ #category : 'compiling - compute' }
PVSPIRVEmitter class >> compileComputeKernelNestedLoop: nestedNode annotation: ann selectorTable: st [
	^ self new
			selectorTable: st;
			compileComputeKernelNestedLoop: nestedNode annotation: ann
]

{ #category : 'compiling' }
PVSPIRVEmitter class >> compileComputeKernelSelection: selNode annotation: ann selectorTable: st [
	^ self new
			selectorTable: st;
			compileComputeKernelSelection: selNode annotation: ann
]

{ #category : 'compiling' }
PVSPIRVEmitter class >> compileFragmentShader: regOps annotation: ann typeMap: aTypeMap selectorTable: st [
    ^ self compileShaderKernel: regOps annotation: ann typeMap: aTypeMap selectorTable: st
        executionModel: SpvExecutionModel fragment
]

{ #category : 'compiling' }
PVSPIRVEmitter class >> compileKernel: regOps typeMap: aTypeMap annotation: ann selectorTable: st name: funcName [
	^ self new
			typeMap: aTypeMap;
			selectorTable: st;
			compileKernel: regOps annotation: ann name: funcName
]

{ #category : 'compilation' }
PVSPIRVEmitter class >> compileLoop: loopNode annotation: ann typeMap: aTypeMap selectorTable: st [
	^ self new
			typeMap: aTypeMap;
			selectorTable: st;
			compileLoop: loopNode annotation: ann
]

{ #category : 'compiling' }
PVSPIRVEmitter class >> compileSelection: selNode annotation: ann typeMap: aTypeMap selectorTable: st [
	^ self new
			typeMap: aTypeMap;
			selectorTable: st;
			compileSelection: selNode annotation: ann
]

{ #category : 'compiling' }
PVSPIRVEmitter class >> compileShaderKernel: regOps annotation: ann typeMap: aTypeMap selectorTable: st executionModel: execModel [
	^ self new
			typeMap: aTypeMap;
			selectorTable: st;
			compileShaderKernel: regOps annotation: ann executionModel: execModel
]

{ #category : 'compiling' }
PVSPIRVEmitter class >> compileShaderKernelSelection: selNode annotation: ann typeMap: aTypeMap selectorTable: st executionModel: execModel [
	^ self new
			typeMap: aTypeMap;
			selectorTable: st;
			compileShaderKernelSelection: selNode annotation: ann executionModel: execModel
]

{ #category : 'compiling' }
PVSPIRVEmitter class >> compileVertexShader: regOps annotation: ann typeMap: aTypeMap selectorTable: st [
    ^ self compileShaderKernel: regOps annotation: ann typeMap: aTypeMap selectorTable: st
        executionModel: SpvExecutionModel vertex
]

{ #category : 'constants' }
PVSPIRVEmitter class >> computeDescriptorSet [
	"PVComputeKernel allocates one descriptor set, so every buffer lives in set 0."
	^ 0
]

{ #category : 'constants' }
PVSPIRVEmitter class >> cooperativeMatrixCapability [
	"CooperativeMatrixKHR = 6022. Read back out of a module spirv-as assembled, not recalled.
	 It may only be declared where the device has the cooperativeMatrix feature enabled."

	^ 6022
]

{ #category : 'constants' }
PVSPIRVEmitter class >> cooperativeMatrixExtensionName [
	"The SPIR-V extension VK_KHR_cooperative_matrix enables. A module declaring the
	 CooperativeMatrixKHR capability must name it."

	^ 'SPV_KHR_cooperative_matrix'
]

{ #category : 'constants' }
PVSPIRVEmitter class >> cooperativeMatrixLayout [
	"Row major, the orientation every buffer in this project is written in."

	^ SpvCooperativeMatrixType rowMajorLayout
]

{ #category : 'constants' }
PVSPIRVEmitter class >> cooperativeMatrixOrder [
	"A kernel must use one of the M, N, K combinations the device reports, exactly. The shape lives
	 on the SPIR-V type that models it, below both this emitter and the hand-built kernel, so a
	 compiled kernel and a hand-built one cannot disagree."

	^ SpvCooperativeMatrixShape canonicalOrder
]

{ #category : 'constants' }
PVSPIRVEmitter class >> cooperativeMatrixScope [
	^ SpvScope subgroup
]

{ #category : 'constants' }
PVSPIRVEmitter class >> cooperativeMatrixStoreElementIndex [
	"A store writes the matrix at the start of its buffer. A kernel that needs an offset
	 would need a two-argument selector, which the DSL does not have."

	^ 0
]

{ #category : 'constants' }
PVSPIRVEmitter class >> cooperativeMatrixValueTypes [
	"The component type and the operand role of each cooperative matrix value type. A
	 matrix type carries its role as an operand, so A, B and the accumulator are three
	 different types even where two of them share a component type."

	^ Dictionary newFrom: {
			  (#coopMatrixA_f16
			   -> { #f16. SpvCooperativeMatrixType matrixAUse }).
			  (#coopMatrixB_f16
			   -> { #f16. SpvCooperativeMatrixType matrixBUse }).
			  (#coopMatrixAccumulator_f32
			   -> { #f32. SpvCooperativeMatrixType matrixAccumulatorUse }) }
]

{ #category : 'constants' }
PVSPIRVEmitter class >> elementTypeOf: aBufferTypeSymbol [
	"Raises rather than defaulting: a wrong element type emits a module that validates and
	 reads the wrong addresses."

	^ self bufferElementTypes
		  at: aBufferTypeSymbol
		  ifAbsent: [
		  PVTypeError signal: 'Unknown buffer type: ' , aBufferTypeSymbol ]
]

{ #category : 'constants' }
PVSPIRVEmitter class >> float16Capability [
	"Float16 = 9. Core since SPIR-V 1.3, and the module targets 1.5, so no OpExtension
	 accompanies it."

	^ 9
]

{ #category : 'constants' }
PVSPIRVEmitter class >> gridWidthComponent [
	"x component of the NumWorkgroups vector."

	^ 0

]

{ #category : 'constants' }
PVSPIRVEmitter class >> groupNonUniformArithmeticCapability [
	"GroupNonUniformArithmetic = 63, the neighbour of GroupNonUniformVote 62. The add itself
	 needs it; GroupNonUniform alone only buys the ballot and election instructions."

	^ 63
]

{ #category : 'constants' }
PVSPIRVEmitter class >> groupNonUniformCapability [
	"GroupNonUniform = 61, the capability every OpGroupNonUniform instruction needs. Core
	 since SPIR-V 1.3, and the module targets 1.5, so no OpExtension accompanies it."

	^ 61
]

{ #category : 'inspector' }
PVSPIRVEmitter class >> inspectorBufferTypes: aBuilder [
	<inspectorPresentationOrder: 10 title: 'Buffer types'>
	"One row per kernel buffer type. Every column asks the method the emitter itself calls,
	 the capabilities by letting an emitter declare them, so the tab cannot drift from what
	 an emitted module carries."

	^ aBuilder newTable
		  addColumn:
			  (SpStringTableColumn title: 'Buffer' evaluated: [ :each | each ]);
		  addColumn: (SpStringTableColumn title: 'Element' evaluated: [ :each |
					   self elementTypeOf: each ]);
		  addColumn: (SpStringTableColumn title: 'Stride' evaluated: [ :each |
					   self storageBufferArrayStrideFor: each ]);
		  addColumn:
			  (SpStringTableColumn title: 'Capabilities' evaluated: [ :each |
					   ', ' join:
						   ((self capabilitiesDeclaredFor: each) collect: [ :one |
							    one printString ]) ]);
		  items: self bufferElementTypes keys asSortedCollection asArray;
		  yourself
]

{ #category : 'inspector' }
PVSPIRVEmitter class >> inspectorCooperativeMatrixTypes: aBuilder [
	<inspectorPresentationOrder: 20 title: 'Cooperative matrix types'>
	"One row per cooperative matrix value type. The component type and the shape are
	 asked of the type an emitter actually builds, not restated, so the tab cannot claim
	 a shape the emitted module does not carry. The shape prints its own role, which is
	 what makes three types out of two component types."

	| emitter |
	emitter := self new.
	^ aBuilder newTable
		  addColumn:
			  (SpStringTableColumn title: 'Value type' evaluated: [ :each | each ]);
		  addColumn: (SpStringTableColumn title: 'Component' evaluated: [ :each |
					   (emitter cooperativeMatrixTypeFor: each) componentType key printString ]);
		  addColumn: (SpStringTableColumn title: 'Shape' evaluated: [ :each |
					   (emitter cooperativeMatrixTypeFor: each) shape printString ]);
		  items: self cooperativeMatrixValueTypes keys asSortedCollection asArray;
		  yourself
]

{ #category : 'inspector' }
PVSPIRVEmitter class >> inspectorDispatch: aBuilder [
"The two levels of the dispatch, read off the tables themselves: one row per register
 opcode naming the method that emits it, then one row per operation of the standard
 selector table naming its emitter method or the plain opcode it compiles to. Reflected
 rather than listed, so it cannot drift from what emitRegOp:block: and emitSend:block:
 really send."

<inspectorPresentationOrder: 30 title: 'Dispatch'>
| rows |
rows := OrderedCollection new.
self regOpEmitters keysAndValuesDo: [ :opcode :selector |
rows add: (PVFactRow name: opcode printString value: selector printString) ].
PVSelectorTable standard table valuesDo: [ :mapping |
rows add: (PVFactRow
name: mapping spirvOp printString
value: (mapping emitterSelector
ifNil: [ 'plain opcode ' , mapping spirvOp asString uncapitalized ]
ifNotNil: [ :each | each printString ])) ].
^ PVFactRow
tableOf: (rows asSortedCollection: [ :a :b | a name <= b name ]) asArray
nameColumn: 'Operation'
valueColumn: 'Emitted by'
in: aBuilder
]

{ #category : 'constants' }
PVSPIRVEmitter class >> matrixByteCountOf: aTypeSymbol [
	"How many bytes a pushed matrix takes in its block: four columns, each a stride wide."

	^ 4 * (self matrixStrideOf: aTypeSymbol)
]

{ #category : 'constants' }
PVSPIRVEmitter class >> matrixStrideOf: aTypeSymbol [
	"How many bytes one column of a pushed matrix occupies. A four-by-four matrix of 32-bit
	 floats stores four of them to a column, which is the sixteen bytes the host writes and the
	 MatrixStride decoration must agree with."

	aTypeSymbol = #mat4 ifTrue: [ ^ 16 ].
	PVTypeError signal: 'Not a matrix type: ' , aTypeSymbol
]

{ #category : 'constants' }
PVSPIRVEmitter class >> regOpEmitters [
"The one method that emits each register opcode. The dispatcher looks a branch up here and
 sends it, so an opcode absent from this table emits nothing: #self names a register the
 emitter already tracks, and a stage that invents an opcode must not take down a kernel
 that never reaches it. Every selector here takes the op and the block, because the
 dispatcher cannot know which branch writes an instruction."

^ Dictionary newFrom: {
(#const -> #emitConst:block:).
(#move -> #emitMove:block:).
(#storeInstVar -> #emitStoreInstVar:block:).
(#send -> #emitSend:block:).
(#return -> #emitReturn:block:).
(#returnSelf -> #emitReturnSelf:block:) }
]

{ #category : 'constants' }
PVSPIRVEmitter class >> scalarByteWidths [
	"How many bytes one element of each scalar type occupies in a storage buffer."

	^ Dictionary newFrom: {
			  (#f32 -> 4).
			  (#i32 -> 4).
			  (#f16 -> 2) }
]

{ #category : 'constants' }
PVSPIRVEmitter class >> sharedElementTypeOf: aSharedTypeSymbol [
	"Raises rather than defaulting: a wrong element type emits a module that validates and
	 reads the wrong addresses."

	^ self sharedElementTypes
		  at: aSharedTypeSymbol
		  ifAbsent: [
		  PVTypeError signal: 'Unknown shared type: ' , aSharedTypeSymbol ]
]

{ #category : 'constants' }
PVSPIRVEmitter class >> sharedElementTypes [
	"The element type symbol each shared array type holds. A shared array is a workgroup
	 tile declared by a <shared:named:count:> pragma, not a buffer: it has no descriptor and
	 the host never binds it. One source for the type the emitter declares, the selector
	 mappings for at: and at:put:, and the parameter types PVKernelCompiler takes for
	 compute."

	^ Dictionary newFrom: {
			  (#sharedOf_f32 -> #f32).
			  (#sharedOf_i32 -> #i32).
			  (#sharedOf_f16 -> #f16) }
]

{ #category : 'constants' }
PVSPIRVEmitter class >> sharedTypeOf: anElementTypeSymbol [
	"The shared array type that holds the element type a <shared:named:count:> pragma
	 names. Raises rather than defaulting, so that a pragma naming an element type the
	 emitter cannot declare is refused at compile time instead of emitting a tile of the
	 wrong element type."

	^ self sharedElementTypes
		  keyAtValue: anElementTypeSymbol
		  ifAbsent: [
		  PVTypeError signal: 'No shared array type for: ' , anElementTypeSymbol ]
]

{ #category : 'constants' }
PVSPIRVEmitter class >> storageBuffer16BitAccessCapability [
	"StorageBuffer16BitAccess = 4433. Float16 alone covers the arithmetic; holding halves
	 in a storage buffer needs this one as well."

	^ 4433
]

{ #category : 'constants' }
PVSPIRVEmitter class >> storageBufferArrayStrideFor: aBufferTypeSymbol [
	"A runtime array declares the byte distance between two elements, which follows the
	 element type: a half is two bytes where a float or an int is four."

	^ self scalarByteWidths at: (self elementTypeOf: aBufferTypeSymbol)
]

{ #category : 'constants' }
PVSPIRVEmitter class >> uniformMemberIndex [
	"A uniform block holds one matrix, its first member."

	^ 0
]

{ #category : 'constants' }
PVSPIRVEmitter class >> vulkanMemoryModelCapability [
	"VulkanMemoryModel = 5345. spirv-val refuses a module that declares Shader and
	 CooperativeMatrixKHR without it, so the two travel together."

	^ 5345
]

{ #category : 'accessing' }
PVSPIRVEmitter >> annotation [
	"What the method I emit says it is: its execution model, its parameters and its outputs. It
	 is given to me, because I emit nothing without it."

	<archRelation: #one to: #PVTypeAnnotation>
	^ annotation
]

{ #category : 'accessing' }
PVSPIRVEmitter >> annotation: ann [
	annotation := ann
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> branchTo: aBlock [
	"The unconditional branch a block that falls through to the next one ends with."

	^ SpvInstruction
		  opcode: SpvOpcode opBranch
		  resultType: nil
		  resultId: nil
		  operands: { aBlock id }
]

{ #category : 'emit' }
PVSPIRVEmitter >> broadcastScalar: reg toVecType: vecTypeSymbol block: blk [
	| count vecType scalarId broadcastId |
	count := (#(#vec2 #vec3 #vec4) indexOf: vecTypeSymbol) + 1.
	vecType := self spvTypeFor: vecTypeSymbol.
	scalarId := self spvIdFor: reg.
	broadcastId := module newId.
	blk addInstruction: (SpvInstruction opcode: SpvOpcode opCompositeConstruct
		resultType: vecType id resultId: broadcastId
		operands: (Array new: count withAll: scalarId)).
	^ broadcastId
]

{ #category : 'private' }
PVSPIRVEmitter >> bufferElementTypeFor: aBufferTypeSymbol [
	"The buffer declaration, every load and every store ask here, because a module whose
	 three answers disagree declares one array and indexes another."

	^ self spvTypeFor: (self class elementTypeOf: aBufferTypeSymbol)
]

{ #category : 'reflecting' }
PVSPIRVEmitter >> capabilitiesDeclaredFor: aBufferTypeSymbol [
	"The capabilities a buffer of that element type adds to my module, asked by letting me
	 declare them rather than by repeating the list."

	self declareCapabilitiesFor: aBufferTypeSymbol.
	^ self module capabilities asArray
]

{ #category : 'emitting - phis' }
PVSPIRVEmitter >> captureLatchIdsFor: aLoopLevel [
	"The ids the back edge carries, read at the point the last block of the body has been
	 emitted. For the outer level of a nested loop that point is after the inner loop, so
	 the id of a variable the inner loop carries is the inner phi."

	| phis |
	phis := aLoopLevel at: #phis.
	aLoopLevel
		at: #latchIds
		put: ((phis at: #indices) collect: [ :k |
				 self spvIdFor: ((phis at: #latch) at: k) ])
]

{ #category : 'compiling' }
PVSPIRVEmitter >> compileComputeKernel: regOps annotation: ann [
	"A straight-line compute kernel: one basic block between the interface prologue and
	 OpReturn. Kernels holding control flow go through compileComputeKernelLoop: or
	 compileComputeKernelSelection:."

	| mod spvFunc blk interfaces |
	self annotation: ann.
	mod := self module.
	mod beShaderModule.
	interfaces := self emitComputeInterfaces.
	spvFunc := self newComputeMainFunction.
	blk := spvFunc addBlock.
	regOps do: [ :op | self emitRegOp: op block: blk ].
	blk isTerminated ifFalse: [
			blk terminate:
				(SpvInstruction opcode: SpvOpcode opReturn operands: #(  )) ].
	^ self finishComputeMain: spvFunc interfaces: interfaces
]

{ #category : 'compiling - compute' }
PVSPIRVEmitter >> compileComputeKernelLoop: loopNode annotation: ann [
	"A compute entry point whose body is one whileTrue:. Unlike the other compile methods
	 this one is given no typeMap: the types have to be inferred over the register numbering
	 the per-block simulations produce, which is not the numbering the whole-method
	 simulation produces. Passing the whole-method map in was what made a compute kernel
	 with a selection raise No mapping for at:put:."

	| interfaces sims phis |
	self annotation: ann.
	self module beShaderModule.
	interfaces := self emitComputeInterfaces.
	sims := loopNode simulationsWith: ann selectorTable: selectorTable.
	self typeMap: (sims at: #typeMap).
	phis := (sims at: #preheader) loopPhisWithLatch: (sims at: #latch).
	^ self
		  finishComputeMain: (self emitComputeLoopFrom: sims phis: phis)
		  interfaces: interfaces
]

{ #category : 'compiling - compute' }
PVSPIRVEmitter >> compileComputeKernelNestedLoop: nestedNode annotation: ann [
	"A compute entry point whose body is an outer loop holding an inner loop. Like the
	 single-loop entry point this is given no typeMap: the types have to be inferred over the
	 register numbering the per-block simulations produce."

	| interfaces sims innerPhis outerPhis |
	self annotation: ann.
	self module beShaderModule.
	interfaces := self emitComputeInterfaces.
	sims := nestedNode simulationsWith: ann selectorTable: selectorTable.
	self typeMap: (sims at: #typeMap).
	innerPhis := (sims at: #innerPreheader) loopPhisWithLatch: (sims at: #innerBody).
	outerPhis := (sims at: #preheader)
		             nestedOuterPhisWithInnerMerge: (sims at: #innerMerge)
		             innerPhis: innerPhis.
	^ self
		  finishComputeMain: (self
				   emitComputeNestedLoopFrom: sims
				   outerPhis: outerPhis
				   innerPhis: innerPhis)
		  interfaces: interfaces
]

{ #category : 'compiling - compute' }
PVSPIRVEmitter >> compileComputeKernelSelection: selNode annotation: ann [
	"A compute entry point whose body is one ifTrue:ifFalse:. Is given no typeMap for the
	 reason given in compileComputeKernelLoop:."

	| interfaces sims |
	self annotation: ann.
	self module beShaderModule.
	interfaces := self emitComputeInterfaces.
	sims := selNode simulationsWith: ann selectorTable: selectorTable.
	self typeMap: (sims at: #typeMap).
	^ self
		  finishComputeMain: (self emitComputeSelectionFrom: sims)
		  interfaces: interfaces
]

{ #category : 'compiling' }
PVSPIRVEmitter >> compileKernel: regOps annotation: ann name: funcName [

	self annotation: ann.
	self module beShaderModule.
	self emitKernelFunction: regOps name: funcName.
	^ self emitted: self module serialize
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> compileLoop: loopNode annotation: ann [
	"A compute kernel whose body is one loop, answering a value. The four blocks are the
	 preheader, the header that tests the condition, the latch that runs the body and branches
	 back, and the exit that answers.

	 A temporary the body changes is loop-carried: the header needs an OpPhi joining the value
	 the preheader left with the value the latch produced. The phi instructions are prepended to
	 the header once both ids are known, because a phi must stand at the top of its block."

	| mod paramTempDefs preheaderSim headerSim latchSim exitSim carried preInitRegs latchResultRegs phiInitIds phiLatchIds phiIds spvFunc preBlock headerBlock latchBlock exitBlock phiType |
	self annotation: ann.
	mod := self module.
	mod beShaderModule.
	paramTempDefs := Dictionary new.
	ann params doWithIndex: [ :param :index |
		| paramId |
		paramId := mod newId.
		self regMap at: index put: paramId.
		paramTempDefs at: index - 1 put: index.
		typeMap at: index put: param type ].
	preheaderSim := PVBlockSimulator new
		                simulateBlock: loopNode preheaderBlock
		                initialTempDefs: paramTempDefs
		                startingNextReg: ann params size + 1.
	headerSim := PVBlockSimulator new
		             simulateBlock: loopNode headerBlock
		             initialTempDefs: preheaderSim tempDefs
		             startingNextReg: preheaderSim nextReg.
	latchSim := PVBlockSimulator new
		            simulateBlock: loopNode bodyBlocks first
		            initialTempDefs: preheaderSim tempDefs
		            startingNextReg: headerSim nextReg.
	exitSim := PVBlockSimulator new
		           simulateBlock: loopNode exitBlock
		           initialTempDefs: preheaderSim tempDefs
		           startingNextReg: latchSim nextReg
		           initialStack: preheaderSim stack.
	carried := OrderedCollection new.
	preInitRegs := Dictionary new.
	latchResultRegs := Dictionary new.
	preheaderSim tempDefs keysAndValuesDo: [ :key :preRegister |
		| latchRegister |
		latchRegister := latchSim tempDefs at: key ifAbsent: [ preRegister ].
		latchRegister ~= preRegister ifTrue: [
			carried add: key.
			preInitRegs at: key put: preRegister.
			latchResultRegs at: key put: latchRegister ] ].
	carried do: [ :key |
		typeMap at: (preInitRegs at: key) put: ann params first type ].
	spvFunc := self valueFunctionFor: ann in: mod.
	preBlock := spvFunc addBlock.
	headerBlock := spvFunc addBlock.
	latchBlock := spvFunc addBlock.
	exitBlock := spvFunc addBlock.
	self emitRegOps: preheaderSim regOps block: preBlock.
	phiInitIds := Dictionary new.
	carried do: [ :key |
		phiInitIds at: key put: (self spvIdFor: (preInitRegs at: key)) ].
	preBlock terminate: (self branchTo: headerBlock).
	phiIds := Dictionary new.
	carried do: [ :key |
		| phiId |
		phiId := mod newId.
		phiIds at: key put: phiId.
		self regMap at: (preInitRegs at: key) put: phiId ].
	self emitRegOps: headerSim regOps block: headerBlock.
	self
		loopOn: (self spvIdFor: headerSim resultReg)
		in: headerBlock
		continue: latchBlock
		enter: latchBlock
		merge: exitBlock.
	self emitRegOps: latchSim regOps block: latchBlock.
	phiLatchIds := Dictionary new.
	carried do: [ :key |
		phiLatchIds at: key put: (self spvIdFor: (latchResultRegs at: key)) ].
	latchBlock terminate: (self branchTo: headerBlock).
	phiType := self spvTypeFor: ann params first type.
	carried do: [ :key |
		headerBlock prependInstruction: (SpvInstruction
				 opcode: SpvOpcode opPhi
				 resultType: phiType id
				 resultId: (phiIds at: key)
				 operands: {
						 (phiInitIds at: key).
						 preBlock id.
						 (phiLatchIds at: key).
						 latchBlock id }) ].
	self emitRegOps: exitSim regOps block: exitBlock.
	exitBlock terminate: (SpvInstruction
			 opcode: SpvOpcode opReturnValue
			 resultType: nil
			 resultId: nil
			 operands: { (self spvIdFor: exitSim resultReg) }).
	mod addFunction: spvFunc.
	^ self emitted: mod serialize
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> compileSelection: selNode annotation: ann [
	"A compute kernel whose body is one selection, answering a value: each arm computes its own
	 result and the merge block joins them with an OpPhi, which is what a structured selection
	 of two values looks like in SPIR-V.

	 Each arm starts from the register map the condition left, which is why it is saved before
	 the first arm and restored before the second."

	| mod paramTempDefs condSim trueSim falseSim spvFunc entryBlock trueBlock falseBlock mergeBlock condId savedRegMap trueValueId falseValueId phiId phiType |
	self annotation: ann.
	mod := self module.
	mod beShaderModule.
	paramTempDefs := Dictionary new.
	ann params doWithIndex: [ :param :index |
		| paramId |
		self spvTypeFor: param type.
		paramId := mod newId.
		self regMap at: index put: paramId.
		paramTempDefs at: index - 1 put: index.
		typeMap at: index put: param type ].
	condSim := PVBlockSimulator new
		           simulateBlock: selNode condBlock
		           initialTempDefs: paramTempDefs
		           startingNextReg: ann params size.
	trueSim := PVBlockSimulator new
		           simulateBlock: selNode trueBlocks first
		           initialTempDefs: condSim tempDefs
		           startingNextReg: condSim nextReg.
	falseSim := PVBlockSimulator new
		            simulateBlock: selNode falseBlocks first
		            initialTempDefs: condSim tempDefs
		            startingNextReg: condSim nextReg.
	spvFunc := self valueFunctionFor: ann in: mod.
	entryBlock := spvFunc addBlock.
	trueBlock := spvFunc addBlock.
	falseBlock := spvFunc addBlock.
	mergeBlock := spvFunc addBlock.
	self emitRegOps: condSim regOps block: entryBlock.
	condId := self spvIdFor: condSim resultReg.
	self
		selectOn: condId
		in: entryBlock
		true: trueBlock
		false: falseBlock
		merge: mergeBlock.
	savedRegMap := self regMap copy.
	self emitRegOps: trueSim regOps block: trueBlock.
	trueValueId := self spvIdFor: trueSim resultReg.
	trueBlock terminate: (self branchTo: mergeBlock).
	self regMap: savedRegMap copy.
	self emitRegOps: falseSim regOps block: falseBlock.
	falseValueId := self spvIdFor: falseSim resultReg.
	falseBlock terminate: (self branchTo: mergeBlock).
	phiType := typeMap
		           at: trueSim resultReg
		           ifAbsent: [ ann params first type ].
	phiId := mod newId.
	mergeBlock addInstruction: (SpvInstruction
			 opcode: SpvOpcode opPhi
			 resultType: (self spvTypeFor: phiType) id
			 resultId: phiId
			 operands: {
					 trueValueId.
					 trueBlock id.
					 falseValueId.
					 falseBlock id }).
	mergeBlock terminate: (SpvInstruction
			 opcode: SpvOpcode opReturnValue
			 resultType: nil
			 resultId: nil
			 operands: { phiId }).
	mod addFunction: spvFunc.
	^ self emitted: mod serialize
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> compileShaderKernel: reg [
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> compileShaderKernel: regOps annotation: ann executionModel: execModel [
	"A straight-line shader: the body runs in the one block the route hands over, and a
	 fall-through ends in OpReturn because the entry point answers nothing."

	^ self
		  shaderFor: ann
		  executionModel: execModel
		  do: [ :mod :spvFunc :block :paramTempDefs |
			  regOps do: [ :op | self emitRegOp: op block: block ].
			  block isTerminated ifFalse: [
				  block terminate:
					  (SpvInstruction opcode: SpvOpcode opReturn operands: #(  )) ] ]
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> compileShaderKernelSelection: selNode annotation: ann executionModel: execModel [
	"A shader whose body is one selection. The condition is computed in the block the route
	 hands over, each arm writes the output variables it has to, and the merge block returns:
	 the entry point answers nothing, so no phi is needed to join the two arms.

	 Each arm starts from the register map the condition left, which is why it is saved before
	 the first arm and restored before the second. The id of the condition is read before the
	 three blocks are added, because the ids of a module are handed out in the order they are
	 asked for."

	^ self
		  shaderFor: ann
		  executionModel: execModel
		  do: [ :mod :spvFunc :entryBlock :paramTempDefs |
			  | condSim condId trueBlock falseBlock mergeBlock savedRegMap |
			  condSim := PVBlockSimulator new
				             simulateBlock: selNode condBlock
				             initialTempDefs: paramTempDefs
				             startingNextReg: ann params size.
			  condSim regOps do: [ :op | self emitRegOp: op block: entryBlock ].
			  condId := self spvIdFor: condSim resultReg.
			  trueBlock := spvFunc addBlock.
			  falseBlock := spvFunc addBlock.
			  mergeBlock := spvFunc addBlock.
			  self
				  selectOn: condId
				  in: entryBlock
				  true: trueBlock
				  false: falseBlock
				  merge: mergeBlock.
			  savedRegMap := self regMap copy.
			  self
				  emitShaderArm: selNode trueBlocks first
				  from: condSim
				  into: trueBlock
				  merge: mergeBlock.
			  self regMap: savedRegMap copy.
			  self
				  emitShaderArm: selNode falseBlocks first
				  from: condSim
				  into: falseBlock
				  merge: mergeBlock.
			  mergeBlock terminate:
				  (SpvInstruction opcode: SpvOpcode opReturn operands: #(  )) ]
]

{ #category : 'emitting - cooperative matrix' }
PVSPIRVEmitter >> cooperativeMatrixBuilderOn: aBlock [
	"The three cooperative matrix instructions are assembled in SpvBuilder, whose operand
	 order differs from its own selector order for the store. Two producers of that order
	 would drift apart, so this emitter borrows the one that is already tested."

	^ (SpvBuilder on: module)
		  currentBlock: aBlock;
		  yourself
]

{ #category : 'emitting - cooperative matrix' }
PVSPIRVEmitter >> cooperativeMatrixTypeFor: aTypeSymbol [
	"The matrix type a value type symbol names, built from the shape the device reports."

	| description |
	description := self class cooperativeMatrixValueTypes at: aTypeSymbol.
	^ module typeRegistry
		  cooperativeMatrixType: (self spvTypeFor: description first)
		  shape: (SpvCooperativeMatrixShape
				   rows: self class cooperativeMatrixOrder
				   columns: self class cooperativeMatrixOrder
				   scope: self class cooperativeMatrixScope
				   use: description second)
]

{ #category : 'emitting' }
PVSPIRVEmitter >> declareCapabilitiesFor: aBufferTypeSymbol [
	"A half buffer needs Float16 for the arithmetic and StorageBuffer16BitAccess for the
	 array itself. The other element types need nothing beyond Shader."

	(self class elementTypeOf: aBufferTypeSymbol) = #f16 ifFalse: [ ^ self ].
	module addCapability: self class float16Capability.
	module addCapability: self class storageBuffer16BitAccessCapability
]

{ #category : 'emitting - cooperative matrix' }
PVSPIRVEmitter >> declareCooperativeMatrixCapabilities [
	"The capability needs its SPIR-V extension, and spirv-val refuses the capability in a
	 Shader module unless the Vulkan memory model is declared too, which in turn needs the
	 device feature. Declared from the instructions rather than from the module prologue, so
	 a kernel holding no cooperative matrix keeps the GLSL450 memory model."

	module addCapability: self class vulkanMemoryModelCapability.
	module addCapability: self class cooperativeMatrixCapability.
	module addExtension: self class cooperativeMatrixExtensionName.
	module
		setAddressingModel: SpvModule logicalAddressingModel
		memoryModel: SpvModule vulkanMemoryModel
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> declareInputGlobalOf: aParam at: paramIndex location: aLocation [
	"The global one parameter the host binds is declared as: a sampled texture or a uniform matrix
	 in its set and binding, or an input variable at the next location."

	aParam isCombinedImageSampler ifTrue: [
		^ self emitCombinedImageSamplerParam: aParam at: paramIndex ].
	aParam isUniform ifTrue: [ ^ self emitUniformParam: aParam at: paramIndex ].
	^ self emitInputParam: aParam at: paramIndex location: aLocation
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> declareInputGlobalsOf: ann in: mod interfaces: anInterfaceList [
	"One input global variable per parameter, decorated with consecutive locations and recorded
	 in the interface list the entry point names. The register map holds the variable, not the
	 value: a shader reads it with an OpLoad in the entry block.

	 The pushed parameters are declared together instead, as the module's one push-constant
	 block, and take no location: locations number the vertex attributes the host binds, and
	 nothing is bound for a pushed one. A sampled texture is declared as a UniformConstant
	 variable in its set and binding, and takes no location either.

	 Answer the temporary definitions a block simulation starts from, which map the method's own
	 temporary indices to those registers."

	| tempDefs location |
	tempDefs := Dictionary new.
	location := 0.
	ann params doWithIndex: [ :param :index |
		param isPushConstant ifFalse: [
			anInterfaceList add:
				(self declareInputGlobalOf: param at: index location: location) ].
		param takesInputLocation ifTrue: [ location := location + 1 ].
		tempDefs at: index - 1 put: index ].
	ann pushedParams ifNotEmpty: [
		anInterfaceList add: (self emitPushConstantBlockOf: ann) ].
	^ tempDefs
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> declareOutputGlobalsOf: ann in: mod interfaces: anInterfaceList [
	"One output global variable per declared output. An output bound to a built-in carries that
	 decoration instead of a location, which is how a vertex shader writes gl_Position."

	ann outputs do: [ :output |
		| pointerType variable |
		pointerType := mod typeRegistry
			               pointerType: SpvStorageClass output
			               type: (self spvTypeFor: output type).
		variable := SpvGlobalVariable new
			            id: mod newId;
			            type: pointerType;
			            storageClass: SpvStorageClass output;
			            yourself.
		mod addGlobalVariable: variable.
		anInterfaceList add: variable.
		output builtIn
			ifNil: [
				mod
					addDecoration: variable id
					decoration: SpvDecoration location
					literals: { output location } ]
			ifNotNil: [ :builtIn |
				mod
					addDecoration: variable id
					decoration: SpvDecoration builtIn
					literals: { (SpvBuiltIn perform: builtIn) } ].
		self outputVarIds add: variable id ]
]

{ #category : 'emitting - shared memory' }
PVSPIRVEmitter >> declareSharedCapabilitiesFor: aSharedTypeSymbol [
	"A half tile needs Float16 for the arithmetic. It needs no 16-bit access capability:
	 that one covers storage buffers, and a workgroup tile is not one."

	(self class sharedElementTypeOf: aSharedTypeSymbol) = #f16 ifFalse: [ ^ self ].
	module addCapability: self class float16Capability
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> declareVariableOfType: aType in: aStorageClass descriptorSet: aSet binding: aBinding [
	"A global variable the host binds through a descriptor: a storage buffer, a sampled texture or
	 a uniform matrix. Each is found by its set and its binding, whatever it holds. The pointer
	 type takes its id first, because the module writes its declarations in the order of ids."

	| pointerType variable |
	pointerType := module typeRegistry pointerType: aStorageClass type: aType.
	variable := SpvGlobalVariable new
		            id: module newId;
		            type: pointerType;
		            storageClass: aStorageClass;
		            yourself.
	module addGlobalVariable: variable.
	module
		addDecoration: variable id
		decoration: SpvDecoration descriptorSet
		literals: { aSet }.
	module
		addDecoration: variable id
		decoration: SpvDecoration bindingDecoration
		literals: { aBinding }.
	^ variable
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> decorateMatrixMember: memberIndex of: aStructType type: aTypeSymbol offset: byteOffset [
	"State the layout of one matrix of a block. The specification names no default for the major
	 order nor for the stride, so a module that leaves them out is refused."

	module
		addMemberDecoration: aStructType id
		member: memberIndex
		decoration: SpvDecoration offset
		literals: { byteOffset }.
	module
		addMemberDecoration: aStructType id
		member: memberIndex
		decoration: SpvDecoration colMajor
		literals: #(  ).
	module
		addMemberDecoration: aStructType id
		member: memberIndex
		decoration: SpvDecoration matrixStride
		literals: { (self class matrixStrideOf: aTypeSymbol) }
]

{ #category : 'emitting compute' }
PVSPIRVEmitter >> emitBufferLoad: op block: blk [
| bufVarId idxId recvType elemType ptrType elemPtrId loadId u32Zero |
bufVarId := self spvIdFor: op inputs first.
idxId := self spvIdFor: op inputs second.
recvType := typeMap at: op inputs first.
elemType := self bufferElementTypeFor: recvType.
ptrType := module typeRegistry pointerType: 12 type: elemType.
u32Zero := module constantPool constantUInt32: 0.
elemPtrId := module newId.
blk addInstruction: (SpvInstruction
    opcode: SpvOpcode opAccessChain
    resultType: ptrType id
    resultId: elemPtrId
    operands: { bufVarId. u32Zero. idxId }).
loadId := module newId.
regMap at: op result put: loadId.
blk addInstruction: (SpvInstruction
    opcode: SpvOpcode opLoad
    resultType: elemType id
    resultId: loadId
    operands: { elemPtrId })
]

{ #category : 'emitting compute' }
PVSPIRVEmitter >> emitBufferStore: op block: blk [
| bufVarId idxId valId recvType elemType ptrType elemPtrId u32Zero |
bufVarId := self spvIdFor: op inputs first.
idxId := self spvIdFor: op inputs second.
valId := self spvIdFor: op inputs third.
recvType := typeMap at: op inputs first.
elemType := self bufferElementTypeFor: recvType.
ptrType := module typeRegistry pointerType: 12 type: elemType.
u32Zero := module constantPool constantUInt32: 0.
elemPtrId := module newId.
blk addInstruction: (SpvInstruction
    opcode: SpvOpcode opAccessChain
    resultType: ptrType id
    resultId: elemPtrId
    operands: { bufVarId. u32Zero. idxId }).
blk addInstruction: (SpvInstruction opcode: SpvOpcode opStore operands: { elemPtrId. valId }).
regMap at: op result put: elemPtrId
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> emitCombinedImageSamplerParam: aParam at: paramIndex [
	"A sampled texture becomes a variable in the UniformConstant storage class holding a sampled
	 image, decorated with the set and the binding its annotation carries. It is opaque: the entry
	 block loads the sampled image from it whole, and a sample reads through what was loaded."

	| variable |
	variable := self
		            declareVariableOfType: (self spvTypeFor: aParam type)
		            in: SpvStorageClass uniformConstant
		            descriptorSet: aParam descriptorSet
		            binding: aParam binding.
	self regMap at: paramIndex put: variable id.
	^ variable
]

{ #category : 'emitting compute' }
PVSPIRVEmitter >> emitComponent: compIdx ofVariable: varId op: op block: blk [
	"One component of a three-component built-in vector: load the whole vector, then extract.
	 Shared by every built-in read so that the load and the extract cannot disagree about the
	 vector type."

	| loadId resultId u32T |
	u32T := module typeRegistry intType: 32 signed: false.
	loadId := module newId.
	blk addInstruction: (SpvInstruction
			 opcode: SpvOpcode opLoad
			 resultType: self uvec3Type id
			 resultId: loadId
			 operands: { varId }).
	resultId := module newId.
	regMap at: op result put: resultId.
	blk addInstruction: (SpvInstruction
			 opcode: SpvOpcode opCompositeExtract
			 resultType: u32T id
			 resultId: resultId
			 operands: { loadId. compIdx })
]

{ #category : 'emit' }
PVSPIRVEmitter >> emitCompositeConstruct: op block: blk [
    | mapping resultType resultTypeId resultId |
    mapping := selectorTable at: op literal receiverType: (typeMap at: op inputs first).
    resultType := self spvTypeFor: mapping resultTypeSymbol.
    resultTypeId := resultType id.
    resultId := module newId.
    regMap at: op result put: resultId.
    blk addInstruction: (SpvInstruction
        opcode: SpvOpcode opCompositeConstruct
        resultType: resultTypeId
        resultId: resultId
        operands: (op inputs collect: [:r | self spvIdFor: r]))
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> emitComputeInterfaces [
	"Create the interface variables of a compute entry point from the annotation: the
	 WorkItem parameter becomes the GlobalInvocationId built-in, a shared parameter becomes
	 a Workgroup tile, and every buffer parameter becomes a storage buffer at descriptor
	 set 0 on the next binding. A tile takes no binding, because the host binds nothing for
	 it. Answer them in declaration order, which is the order the entry point lists them and
	 the order PVComputeKernel binds buffers in. Shared by the three compute entry points,
	 which differ only in what sits between this prologue and OpReturn."

	| interfaces decoratedRtas binding |
	interfaces := OrderedCollection new.
	decoratedRtas := Set new.
	binding := 0.
	annotation params doWithIndex: [ :p :i |
		p type = #workItem
			ifTrue: [ interfaces add: (self emitWorkItemInputForParam: i) ]
			ifFalse: [
				p isShared
					ifTrue: [ interfaces add: (self emitSharedArrayParam: p at: i) ]
					ifFalse: [
						interfaces add: (self
								 emitStorageBufferParam: p
								 at: i
								 binding: binding
								 decoratedArrays: decoratedRtas).
						binding := binding + 1 ] ] ].
	^ interfaces
]

{ #category : 'compiling' }
PVSPIRVEmitter >> emitComputeLoopFrom: sims phis: phis [
	"Build the four blocks of a compute loop and answer the function holding them. The
	 context dictionary carries what every step needs — the simulations, the phi pairs and
	 the four blocks — because the steps have to agree on all of it."

	| spvFunc ctx |
	spvFunc := self newComputeMainFunction.
	ctx := Dictionary newFrom: {
			       (#sims -> sims).
			       (#phis -> phis).
			       (#preBlock -> spvFunc addBlock).
			       (#headerBlock -> spvFunc addBlock).
			       (#latchBlock -> spvFunc addBlock).
			       (#exitBlock -> spvFunc addBlock) }.
	self emitLoopPreheaderIn: ctx.
	self emitLoopHeaderIn: ctx.
	self emitLoopLatchIn: ctx.
	self prependLoopPhisIn: ctx.
	self emitLoopExitIn: ctx.
	^ spvFunc
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> emitComputeNestedLoopFrom: sims outerPhis: outerPhis innerPhis: innerPhis [
	"Build the eight blocks of a nested compute loop and answer the function holding them.
	 There is one block more than the graph has, because the outer loop's continue target
	 cannot be the inner loop's merge block."

	| spvFunc ctx |
	spvFunc := self newComputeMainFunction.
	ctx := Dictionary newFrom: {
			       (#sims -> sims).
			       (#outer -> (Dictionary newFrom: { (#phis -> outerPhis) })).
			       (#inner -> (Dictionary newFrom: { (#phis -> innerPhis) })).
			       (#preBlock -> spvFunc addBlock).
			       (#outerHeaderBlock -> spvFunc addBlock).
			       (#innerPreBlock -> spvFunc addBlock).
			       (#innerHeaderBlock -> spvFunc addBlock).
			       (#innerBodyBlock -> spvFunc addBlock).
			       (#innerMergeBlock -> spvFunc addBlock).
			       (#outerLatchBlock -> spvFunc addBlock).
			       (#exitBlock -> spvFunc addBlock) }.
	self emitNestedPreheaderIn: ctx.
	self emitNestedOuterHeaderIn: ctx.
	self emitNestedInnerPreheaderIn: ctx.
	self emitNestedInnerHeaderIn: ctx.
	self emitNestedInnerBodyIn: ctx.
	self emitNestedInnerMergeIn: ctx.
	self emitNestedOuterLatchIn: ctx.
	self prependNestedPhisIn: ctx.
	self emitNestedExitIn: ctx.
	^ spvFunc
]

{ #category : 'compiling' }
PVSPIRVEmitter >> emitComputeSelectionFrom: sims [
	"Build the four blocks of a compute selection and answer the function holding them."

	| spvFunc ctx |
	spvFunc := self newComputeMainFunction.
	ctx := Dictionary newFrom: {
			       (#sims -> sims).
			       (#entryBlock -> spvFunc addBlock).
			       (#trueBlock -> spvFunc addBlock).
			       (#falseBlock -> spvFunc addBlock).
			       (#mergeBlock -> spvFunc addBlock) }.
	self emitSelectionConditionIn: ctx.
	self emitSelectionArmsIn: ctx.
	self emitSelectionMergeIn: ctx.
	^ spvFunc
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitConst: op block: blk [
	"A literal becomes a module-level constant the register map then points at, so the block is
	 given nothing: every branch of the dispatch takes the block, because the dispatcher cannot
	 know which of them writes an instruction."

	| constId |
	constId := op literal isFloat
		           ifTrue: [
		           module constantPool constantFloat32: op literal asFloat ]
		           ifFalse: [ module constantPool constantInt32: op literal ].
	regMap at: op result put: constId
]

{ #category : 'emitting - cooperative matrix' }
PVSPIRVEmitter >> emitCooperativeMatrixLoad: op resultTypeSymbol: aTypeSymbol block: blk [
	"coopMatLoad: answers the matrix that starts at the element its argument names. The
	 role comes from the buffer's own type, so the load knows which of the three matrix
	 types it is building."

	| pointerId |
	self declareCooperativeMatrixCapabilities.
	pointerId := self
		             pointerInto: (self spvIdFor: op inputs first)
		             ofType: (typeMap at: op inputs first)
		             at: (self spvIdFor: op inputs second)
		             block: blk.
	regMap
		at: op result
		put: ((self cooperativeMatrixBuilderOn: blk)
				 emitCooperativeMatrixLoad: pointerId
				 type: (self cooperativeMatrixTypeFor: aTypeSymbol)
				 layout: self class cooperativeMatrixLayout
				 stride: (module constantPool constantUInt32:
							  self class cooperativeMatrixOrder))
]

{ #category : 'emitting - cooperative matrix' }
PVSPIRVEmitter >> emitCooperativeMatrixMulAdd: op resultTypeSymbol: aTypeSymbol block: blk [
	"coopMatMulAdd: multiplies its receiver by its argument and adds a zero accumulator, so
	 the result is the product alone. The zero is OpConstantNull of the accumulator type:
	 how a matrix is spread over the subgroup is the device's business, so a kernel cannot
	 build a zero matrix out of components."

	| accumulatorType |
	self declareCooperativeMatrixCapabilities.
	accumulatorType := self cooperativeMatrixTypeFor: aTypeSymbol.
	regMap
		at: op result
		put: ((self cooperativeMatrixBuilderOn: blk)
				 emitCooperativeMatrixMulAdd: (self spvIdFor: op inputs first)
				 by: (self spvIdFor: op inputs second)
				 into: (module constantPool constantNullOfType: accumulatorType)
				 type: accumulatorType)
]

{ #category : 'emitting - cooperative matrix' }
PVSPIRVEmitter >> emitCooperativeMatrixStore: op block: blk [
	"coopMatStore: writes its argument into the receiver's buffer, at element zero. The
	 register of the store answers the pointer it wrote through, as the buffer store does."

	| pointerId |
	self declareCooperativeMatrixCapabilities.
	pointerId := self
		             pointerInto: (self spvIdFor: op inputs first)
		             ofType: (typeMap at: op inputs first)
		             at: (module constantPool constantUInt32:
					              self class cooperativeMatrixStoreElementIndex)
		             block: blk.
	(self cooperativeMatrixBuilderOn: blk)
		emitCooperativeMatrixStore: (self spvIdFor: op inputs second)
		at: pointerId
		layout: self class cooperativeMatrixLayout
		stride: (module constantPool constantUInt32: self class cooperativeMatrixOrder).
	regMap at: op result put: pointerId
]

{ #category : 'private' }
PVSPIRVEmitter >> emitExtInst: glslOp op: op block: blk [
	| mapping resultType resultTypeId resultId setId operandIds |
	mapping := selectorTable at: op literal receiverType: (typeMap at: op inputs first).
	resultType := self spvTypeFor: mapping resultTypeSymbol.
	resultTypeId := resultType id.
	resultId := module newId.
	setId := self ensureGlslExtInstSet.
	regMap at: op result put: resultId.
	operandIds := op inputs collect: [:r |
		| inputType |
		inputType := typeMap at: r ifAbsent: [nil].
		(inputType notNil
			and: [inputType ~= mapping resultTypeSymbol
			and: [#(#vec2 #vec3 #vec4) includes: mapping resultTypeSymbol]])
			ifTrue: [self broadcastScalar: r toVecType: mapping resultTypeSymbol block: blk]
			ifFalse: [self spvIdFor: r]].
	blk addInstruction: (SpvInstruction
		opcode: SpvOpcode opExtInst
		resultType: resultTypeId
		resultId: resultId
		operands: ({ setId. glslOp } , operandIds))
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitGlslFClamp: op block: blk [

	^ self emitExtInst: GlslStd450 fClamp op: op block: blk
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitGlslFMix: op block: blk [

	^ self emitExtInst: GlslStd450 fMix op: op block: blk
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitGlslLength: op block: blk [

	^ self emitExtInst: GlslStd450 length op: op block: blk
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitGlslNormalize: op block: blk [

	^ self emitExtInst: GlslStd450 normalize op: op block: blk
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitGlslSqrt: op block: blk [

	^ self emitExtInst: GlslStd450 sqrt op: op block: blk
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitGridWidth: op block: blk [
	"groupCountX times localSizeX. The local size is a literal of this module's execution
	 mode, so the multiplication folds to one OpIMul against a constant."

	| u32T v3u32T loadId groupsX localSizeX resultId |
	u32T := module typeRegistry intType: 32 signed: false.
	v3u32T := module typeRegistry vectorType: u32T count: 3.
	loadId := module newId.
	blk addInstruction: (SpvInstruction
			 opcode: SpvOpcode opLoad
			 resultType: v3u32T id
			 resultId: loadId
			 operands: { self ensureNumWorkgroupsVariable id }).
	groupsX := module newId.
	blk addInstruction: (SpvInstruction
			 opcode: SpvOpcode opCompositeExtract
			 resultType: u32T id
			 resultId: groupsX
			 operands: { loadId. self class gridWidthComponent }).
	localSizeX := module constantPool constantUInt32: annotation localSize first.
	resultId := module newId.
	regMap at: op result put: resultId.
	blk addInstruction: (SpvInstruction
			 opcode: SpvOpcode opIMul
			 resultType: u32T id
			 resultId: resultId
			 operands: { groupsX. localSizeX })
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> emitInputParam: aParam at: paramIndex location: aLocation [
	"A parameter the host binds as a vertex attribute, or the previous stage hands on: an
	 Input-storage variable at the given location. The pointer type is interned before the
	 variable takes its id: the module lays its types and variables out in id order, and a
	 variable whose id came first would stand before the type it names, which a driver refuses."

	| pointerType variable |
	pointerType := module typeRegistry
		               pointerType: SpvStorageClass input
		               type: (self spvTypeFor: aParam type).
	variable := SpvGlobalVariable new
		            id: module newId;
		            type: pointerType;
		            storageClass: SpvStorageClass input;
		            yourself.
	module addGlobalVariable: variable.
	module
		addDecoration: variable id
		decoration: SpvDecoration location
		literals: { aLocation }.
	self regMap at: paramIndex put: variable id.
	^ variable
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitKernelFunction: regOps name: funcName [

	| paramTypes retTypeSymbol retType funcType spvFunc blk |
	"Determine return type from the return op"
	retTypeSymbol := #void.
	regOps do: [ :op |
			op opcode = #return ifTrue: [
				retTypeSymbol := typeMap at: op inputs first ifAbsent: [ #void ] ] ].
	retType := self spvTypeFor: retTypeSymbol.
	"Param types from annotation"
	paramTypes := annotation params collect: [ :p |
		              self spvTypeFor: p type ].
	funcType := module typeRegistry
		            functionType: retType
		            paramTypes: paramTypes asArray.
	"Create function"
	spvFunc := SpvFunction new
		           id: module newId;
		           returnType: retType;
		           functionType: funcType;
		           module: module;
		           initialize;
		           yourself.
	"Emit parameters — seed regMap with param SpvIds (reg 1..n)"
	annotation params doWithIndex: [ :p :i |
			| pId pInstr |
			pId := module newId.
			pInstr := SpvInstruction
				          opcode: SpvOpcode opFunctionParameter
				          resultType: (self spvTypeFor: p type) id
				          resultId: pId
				          operands: #(  ).
			spvFunc parameters add: pInstr.
			regMap at: i put: pId ].
	"Single block for straight-line methods"
	blk := spvFunc addBlock.
	"Emit each register op"
	regOps do: [ :op | self emitRegOp: op block: blk ].
	"If block not terminated (e.g. void return), add OpReturn"
	blk isTerminated ifFalse: [
			blk terminate:
				(SpvInstruction opcode: SpvOpcode opReturn operands: #(  )) ].
	module addFunction: spvFunc.
	^ spvFunc
]

{ #category : 'emitting compute' }
PVSPIRVEmitter >> emitLocalInvocationComponent: compIdx op: op block: blk [
	"Reads LocalInvocationId instead of the receiver's variable: the work item parameter is
	 GlobalInvocationId, and asking where an invocation sits inside its workgroup is a
	 question for a different built-in."

	^ self
		  emitComponent: compIdx
		  ofVariable: self ensureLocalInvocationIdVariable id
		  op: op
		  block: blk
]

{ #category : 'compiling' }
PVSPIRVEmitter >> emitLoopExitIn: ctx [
	"The exit block carries the work after the loop, which for a compute kernel is the
	 store through the output buffer, then returns."

	| sims blk |
	sims := ctx at: #sims.
	blk := ctx at: #exitBlock.
	self emitRegOps: (sims at: #exit) regOps block: blk.
	blk isTerminated ifFalse: [
			blk terminate:
				(SpvInstruction opcode: SpvOpcode opReturn operands: #(  )) ]
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> emitLoopHeaderIn: ctx [
	"The header holds the test. Its continue target and the block its true branch enters are the
	 same block, the latch: a single loop runs its body there and branches back from there."

	| sims block |
	sims := ctx at: #sims.
	block := ctx at: #headerBlock.
	self emitRegOps: (sims at: #header) regOps block: block.
	self
		loopOn: (self spvIdFor: (sims at: #header) resultReg)
		in: block
		continue: (ctx at: #latchBlock)
		enter: (ctx at: #latchBlock)
		merge: (ctx at: #exitBlock)
]

{ #category : 'compiling' }
PVSPIRVEmitter >> emitLoopLatchIn: ctx [
	"The body is also the continue target: it ends with the back edge to the header, and
	 the registers it leaves the loop-carried variables in become the latch side of the
	 phis."

	| sims phis blk |
	sims := ctx at: #sims.
	phis := ctx at: #phis.
	blk := ctx at: #latchBlock.
	self emitRegOps: (sims at: #latch) regOps block: blk.
	ctx at: #phiLatch put: ((phis at: #indices) collect: [ :k |
			 self spvIdFor: ((phis at: #latch) at: k) ]).
	blk terminate: (SpvInstruction
			 opcode: SpvOpcode opBranch
			 resultType: nil
			 resultId: nil
			 operands: { (ctx at: #headerBlock) id })
]

{ #category : 'compiling' }
PVSPIRVEmitter >> emitLoopPreheaderIn: ctx [
	"The preheader runs once, before the loop. Its last act is to name the phi results:
	 the phi stands for the variable inside the loop, so the register the preheader left
	 the initial value in must point at the phi before the header and the latch are
	 emitted."

	| sims phis blk |
	sims := ctx at: #sims.
	phis := ctx at: #phis.
	blk := ctx at: #preBlock.
	self emitRegOps: (sims at: #preheader) regOps block: blk.
	ctx at: #phiInit put: ((phis at: #indices) collect: [ :k |
			 self spvIdFor: ((phis at: #init) at: k) ]).
	ctx
		at: #phiResult
		put: ((phis at: #indices) collect: [ :k | module newId ]).
	(phis at: #indices) doWithIndex: [ :k :n |
		regMap
			at: ((phis at: #init) at: k)
			put: ((ctx at: #phiResult) at: n) ].
	blk terminate: (SpvInstruction
			 opcode: SpvOpcode opBranch
			 resultType: nil
			 resultId: nil
			 operands: { (ctx at: #headerBlock) id })
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> emitModule: mod entryPoint: aFunction executionModel: execModel interfaces: anInterfaceList [
	"Close a shader module: the function, the entry point naming it and the variables it reads
	 and writes, and for a fragment shader the origin its coordinates are measured from, which
	 Vulkan requires to be the upper left. Answer the words, through the one funnel a recording
	 of the compile reads."

	mod addFunction: aFunction.
	mod
		addEntryPoint: aFunction
		executionModel: execModel
		name: 'main'
		interfaces: anInterfaceList asArray.
	execModel = SpvExecutionModel fragment ifTrue: [
		mod
			addExecutionMode: aFunction
			mode: SpvExecutionMode originUpperLeft
			literals: #(  ) ].
	^ self emitted: mod serialize
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitMove: op block: blk [
	"A move emits nothing: both registers name the same SPIR-V id from here on."

	regMap at: op result put: (self spvIdFor: op inputs first)
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> emitNestedBlock: aSimKey in: ctx into: aBlockKey [
	"Emit one block of a nested loop: the register ops the simulation of that block
	 produced, into the SPIR-V block the context holds under that key."

	^ self
		  emitRegOps: ((ctx at: #sims) at: aSimKey) regOps
		  block: (ctx at: aBlockKey)
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> emitNestedExitIn: ctx [
	"The work after the outer loop, which for a compute kernel is the store through the
	 output buffer. The outer phi results are put back in front of the registers the loop
	 was entered with first: the inner loop redirected the same registers at its own phis,
	 and an inner phi does not dominate this block."

	| blk |
	blk := ctx at: #exitBlock.
	self redirectToPhiResultsFor: (ctx at: #outer).
	self emitNestedBlock: #exit in: ctx into: #exitBlock.
	blk isTerminated ifFalse: [
		blk terminate:
			(SpvInstruction opcode: SpvOpcode opReturn operands: #( )) ]
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> emitNestedInnerBodyIn: ctx [
	"The inner body is also the inner continue target: it ends with the back edge to the
	 inner header, and the registers it leaves the inner variables in are the latch side of
	 the inner phis."

	self emitNestedBlock: #innerBody in: ctx into: #innerBodyBlock.
	self captureLatchIdsFor: (ctx at: #inner).
	(ctx at: #innerBodyBlock) terminate:
		(self branchTo: (ctx at: #innerHeaderBlock))
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> emitNestedInnerHeaderIn: ctx [
	"The inner test. The inner loop's continue target is its body, as in a single loop, and it
	 leaves to the inner merge block rather than to the exit of the whole nest."

	| block |
	block := ctx at: #innerHeaderBlock.
	self emitNestedBlock: #innerHeader in: ctx into: #innerHeaderBlock.
	self
		loopOn: (self spvIdFor: ((ctx at: #sims) at: #innerHeader) resultReg)
		in: block
		continue: (ctx at: #innerBodyBlock)
		enter: (ctx at: #innerBodyBlock)
		merge: (ctx at: #innerMergeBlock)
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> emitNestedInnerMergeIn: ctx [
	"Where the inner loop leaves to, and the rest of the outer body: in the bytecode this
	 block carries the outer loop's step. The outer latch ids are read here, after the inner
	 loop, so that a variable the inner loop carries is taken from the inner phi."

	self emitNestedBlock: #innerMerge in: ctx into: #innerMergeBlock.
	self captureLatchIdsFor: (ctx at: #outer).
	(ctx at: #innerMergeBlock) terminate:
		(self branchTo: (ctx at: #outerLatchBlock))
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> emitNestedInnerPreheaderIn: ctx [
	"The outer loop's body up to the inner loop, which is the inner loop's preheader. It
	 names the inner phi results, and from here on the registers the outer body was entered
	 with point at them rather than at the outer phis."

	self emitNestedBlock: #innerPreheader in: ctx into: #innerPreBlock.
	self reservePhiResultsFor: (ctx at: #inner).
	(ctx at: #innerPreBlock) terminate:
		(self branchTo: (ctx at: #innerHeaderBlock))
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> emitNestedOuterHeaderIn: ctx [
	"The outer test. The block its true branch enters is the preheader of the inner loop, while
	 its continue target stays the outer latch: that is the one header of this project whose two
	 targets differ."

	| block |
	block := ctx at: #outerHeaderBlock.
	self emitNestedBlock: #outerHeader in: ctx into: #outerHeaderBlock.
	self
		loopOn: (self spvIdFor: ((ctx at: #sims) at: #outerHeader) resultReg)
		in: block
		continue: (ctx at: #outerLatchBlock)
		enter: (ctx at: #innerPreBlock)
		merge: (ctx at: #exitBlock)
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> emitNestedOuterLatchIn: ctx [
	"The outer loop's continue target holds nothing but the back edge. It exists because a
	 block may not be the merge block of one construct and the continue target of another,
	 and the block the inner loop merges into is where the outer body ends."

	(ctx at: #outerLatchBlock) terminate:
		(self branchTo: (ctx at: #outerHeaderBlock))
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> emitNestedPreheaderIn: ctx [
	"Runs once, before the outer loop. Its last act is to name the outer phi results, so
	 that every block of the loop reads the phi and not the value from before it."

	self emitNestedBlock: #preheader in: ctx into: #preBlock.
	self reservePhiResultsFor: (ctx at: #outer).
	(ctx at: #preBlock) terminate:
		(self branchTo: (ctx at: #outerHeaderBlock))
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> emitPushConstantBlockOf: anAnnotation [
	"The pushed parameters become the members of one Block-decorated struct in the PushConstant
	 storage class: a stage has one such block, however many values are pushed. The register map
	 holds the block for each of them, and the entry block reads each from its own member."

	| pushedParams structT pointerT pushVar |
	pushedParams := anAnnotation pushedParams.
	structT := self
		           matrixBlockOf: pushedParams
		           offsets: (pushedParams collect: [ :each |
				            anAnnotation pushConstantOffsetOf: each ]).
	pointerT := module typeRegistry
		            pointerType: SpvStorageClass pushConstant
		            type: structT.
	pushVar := SpvGlobalVariable new
		           id: module newId;
		           type: pointerT;
		           storageClass: SpvStorageClass pushConstant;
		           yourself.
	module addGlobalVariable: pushVar.
	anAnnotation params doWithIndex: [ :each :index |
		each isPushConstant ifTrue: [ self regMap at: index put: pushVar id ] ].
	^ pushVar
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitRegOp: op block: blk [
	"One register operation. The branch is looked up in regOpEmitters rather than tested here,
	 so adding an opcode means adding an entry and a method and touching nothing else; an
	 opcode the table does not name emits nothing."

	| selector |
	selector := self class regOpEmitters
		            at: op opcode
		            ifAbsent: [ ^ self ].
	^ self perform: selector with: op with: blk
]

{ #category : 'emitting structured' }
PVSPIRVEmitter >> emitRegOps: regOpList block: spvBlk [

	regOpList do: [ :op |
			(#( #return #returnSelf ) includes: op opcode) ifFalse: [
				self emitRegOp: op block: spvBlk ] ]
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitReturn: op block: blk [
	"A void main stores into the output variable and returns nothing; a function with a value
	 returns that value. Both terminate the block, so nothing may be emitted into it after."

	isVoidMain
		ifTrue: [
				outputVarIds isEmpty ifFalse: [
					blk addInstruction:
						(SpvInstruction opcode: SpvOpcode opStore operands: {
								 outputVarIds first.
								 (self spvIdFor: op inputs first) }) ].
				blk terminate:
					(SpvInstruction opcode: SpvOpcode opReturn operands: #(  )) ]
		ifFalse: [
				blk terminate: (SpvInstruction
						 opcode: SpvOpcode opReturnValue
						 resultType: nil
						 resultId: nil
						 operands: { (self spvIdFor: op inputs first) }) ]
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitReturnSelf: op block: blk [
	"A method that answers self answers nothing a kernel can read, so the block terminates on a
	 plain return and no value is stored."

	blk terminate: (SpvInstruction opcode: SpvOpcode opReturn operands: #(  ))
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> emitSelectionArm: armKey into: blockKey valueKey: valueKey in: ctx [
	"One arm of the selection: its own work, then the branch to the merge block. The id of
	 the value it produces is kept under valueKey for the merge phi."

	| sims block |
	sims := ctx at: #sims.
	block := ctx at: blockKey.
	self emitRegOps: (sims at: armKey) regOps block: block.
	ctx at: valueKey put: (self spvIdFor: (sims at: armKey) resultReg).
	block terminate: (self branchTo: (ctx at: #mergeBlock))
]

{ #category : 'compiling' }
PVSPIRVEmitter >> emitSelectionArmsIn: ctx [
	"Each arm starts from the register map as the condition block left it: the arms are
	 alternatives, so a register one arm defines must not be visible to the other."

	| condRegMap |
	condRegMap := regMap copy.
	self
		emitSelectionArm: #true
		into: #trueBlock
		valueKey: #trueValue
		in: ctx.
	regMap := condRegMap copy.
	self
		emitSelectionArm: #false
		into: #falseBlock
		valueKey: #falseValue
		in: ctx
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> emitSelectionConditionIn: ctx [
	"The entry block computes the condition and then branches two ways."

	| sims block |
	sims := ctx at: #sims.
	block := ctx at: #entryBlock.
	self emitRegOps: (sims at: #cond) regOps block: block.
	self
		selectOn: (self spvIdFor: (sims at: #cond) resultReg)
		in: block
		true: (ctx at: #trueBlock)
		false: (ctx at: #falseBlock)
		merge: (ctx at: #mergeBlock)
]

{ #category : 'emitting structured' }
PVSPIRVEmitter >> emitSelectionMergeIn: ctx [
	"The merge block joins the two arms in a phi and then carries the kernel's own work —
	 the store that writes the chosen value. compileSelection: never had to emit that
	 block's ops, because a value-returning function only returns the phi."

	| sims blk phiReg phiId |
	sims := ctx at: #sims.
	blk := ctx at: #mergeBlock.
	phiReg := sims at: #phiReg.
	phiId := module newId.
	regMap at: phiReg put: phiId.
	blk addInstruction: (SpvInstruction
			 opcode: SpvOpcode opPhi
			 resultType: (self spvTypeFor: (typeMap at: phiReg)) id
			 resultId: phiId
			 operands: {
					 (ctx at: #trueValue).
					 (ctx at: #trueBlock) id.
					 (ctx at: #falseValue).
					 (ctx at: #falseBlock) id }).
	self emitRegOps: (sims at: #merge) regOps block: blk.
	blk isTerminated ifFalse: [
			blk terminate:
				(SpvInstruction opcode: SpvOpcode opReturn operands: #(  )) ]
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitSend: op block: blk [
	"The selector table answers what this send compiles to for the receiver's type, and a
	 selector it does not map is a type error rather than an opcode guessed from the name. The
	 mapping emits itself when it names a method of mine; otherwise it carries a plain SPIR-V
	 opcode, which is emitted here from its operands."

	| mapping opc resultTypeId resultId |
	mapping := selectorTable
		           at: op literal
		           receiverType: (typeMap at: op inputs first).
	mapping ifNil: [ PVTypeError signal: 'No mapping for ' , op literal ].
	(mapping emitOn: self op: op block: blk) ifTrue: [ ^ self ].
	opc := self opcodeFor: mapping spirvOp.
	resultTypeId := (self spvTypeFor: mapping resultTypeSymbol) id.
	resultId := module newId.
	regMap at: op result put: resultId.
	blk addInstruction: (SpvInstruction
			 opcode: opc
			 resultType: resultTypeId
			 resultId: resultId
			 operands: (op inputs collect: [ :r | self spvIdFor: r ]))
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> emitShaderArm: aBytecodeBlock from: aConditionSimulation into: anArmBlock merge: mergeBlock [
	"One arm of a shader selection: simulated from the state the condition left, emitted into
	 its own block, and branched to the merge block unless its own work already ended it, which
	 a return inside the arm does."

	| armSim |
	armSim := PVBlockSimulator new
		          simulateBlock: aBytecodeBlock
		          initialTempDefs: aConditionSimulation tempDefs
		          startingNextReg: aConditionSimulation nextReg.
	armSim regOps do: [ :op | self emitRegOp: op block: anArmBlock ].
	anArmBlock isTerminated ifFalse: [
		anArmBlock terminate: (self branchTo: mergeBlock) ]
]

{ #category : 'emitting - shared memory' }
PVSPIRVEmitter >> emitSharedArrayParam: aParam at: paramIndex [
	"A shared parameter becomes one Workgroup variable holding a fixed-size array. It
	 carries no descriptor set and no binding, because the host binds nothing for it: the
	 workgroup owns the storage for the life of its invocations. It still has to reach the
	 entry point's interface list, which is why it is answered and kept."

	| elemType arrayT pArrayT sVar |
	self declareSharedCapabilitiesFor: aParam type.
	elemType := self sharedElementTypeFor: aParam type.
	arrayT := module typeRegistry
		          arrayType: elemType
		          length: aParam count.
	pArrayT := module typeRegistry
		           pointerType: SpvStorageClass workgroup
		           type: arrayT.
	sVar := SpvGlobalVariable new
		        id: module newId;
		        type: pArrayT;
		        storageClass: SpvStorageClass workgroup;
		        yourself.
	module addGlobalVariable: sVar.
	regMap at: paramIndex put: sVar id.
	sharedVariables add: sVar.
	^ sVar
]

{ #category : 'emitting - shared memory' }
PVSPIRVEmitter >> emitSharedLoad: op block: blk [
	"One index only in the access chain, unlike a buffer load: a tile is a bare array, not a
	 struct holding one."

	| tileVarId idxId recvType elemType ptrType elemPtrId loadId |
	tileVarId := self spvIdFor: op inputs first.
	idxId := self spvIdFor: op inputs second.
	recvType := typeMap at: op inputs first.
	elemType := self sharedElementTypeFor: recvType.
	ptrType := module typeRegistry
		           pointerType: SpvStorageClass workgroup
		           type: elemType.
	elemPtrId := module newId.
	blk addInstruction: (SpvInstruction
			 opcode: SpvOpcode opAccessChain
			 resultType: ptrType id
			 resultId: elemPtrId
			 operands: {
					 tileVarId.
					 idxId }).
	loadId := module newId.
	regMap at: op result put: loadId.
	blk addInstruction: (SpvInstruction
			 opcode: SpvOpcode opLoad
			 resultType: elemType id
			 resultId: loadId
			 operands: { elemPtrId })
]

{ #category : 'emitting - shared memory' }
PVSPIRVEmitter >> emitSharedStore: op block: blk [
	"One index only in the access chain, unlike a buffer store: a tile is a bare array, not a
	 struct holding one."

	| tileVarId idxId valId recvType elemType ptrType elemPtrId |
	tileVarId := self spvIdFor: op inputs first.
	idxId := self spvIdFor: op inputs second.
	valId := self spvIdFor: op inputs third.
	recvType := typeMap at: op inputs first.
	elemType := self sharedElementTypeFor: recvType.
	ptrType := module typeRegistry
		           pointerType: SpvStorageClass workgroup
		           type: elemType.
	elemPtrId := module newId.
	blk addInstruction: (SpvInstruction
			 opcode: SpvOpcode opAccessChain
			 resultType: ptrType id
			 resultId: elemPtrId
			 operands: {
					 tileVarId.
					 idxId }).
	blk addInstruction:
		(SpvInstruction opcode: SpvOpcode opStore operands: {
				 elemPtrId.
				 valId }).
	regMap at: op result put: elemPtrId
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitStorageBufferParam: aParam at: paramIndex binding: binding decoratedArrays: decoratedRtas [
	"A buffer parameter becomes a Block-decorated struct holding one runtime array. The
	 type registry hands back the same runtime array for two parameters of the same
	 element type, and a type may carry each decoration once only, hence decoratedRtas."

	| elemType rtaT structT bVar |
	self declareCapabilitiesFor: aParam type.
	elemType := self bufferElementTypeFor: aParam type.
	rtaT := module typeRegistry runtimeArrayType: elemType.
	structT := module typeRegistry structType: { rtaT }.
	(decoratedRtas includes: rtaT id) ifFalse: [
		module
			addDecoration: rtaT id
			decoration: SpvDecoration arrayStride
			literals: { self class storageBufferArrayStrideFor: aParam type }.
		module
			addDecoration: structT id
			decoration: SpvDecoration block
			literals: #( ).
		module
			addMemberDecoration: structT id
			member: self class bufferMemberIndex
			decoration: SpvDecoration offset
			literals: { self class bufferMemberOffset }.
		decoratedRtas add: rtaT id ].
	bVar := self
		        declareVariableOfType: structT
		        in: SpvStorageClass storageBuffer
		        descriptorSet: self class computeDescriptorSet
		        binding: binding.
	regMap at: paramIndex put: bVar id.
	^ bVar
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitStoreInstVar: op block: blk [
	"A store into an instance variable writes the output variable the literal indexes, which is
	 how a kernel hands a value back on the shader path."

	blk addInstruction: (SpvInstruction opcode: SpvOpcode opStore operands: {
				 (outputVarIds at: op literal + 1).
				 (self spvIdFor: op inputs first) })
]

{ #category : 'emitting compute' }
PVSPIRVEmitter >> emitSubgroupReduceSum: op resultTypeSymbol: aTypeSymbol block: blk [
	"Adds the value every lane of the subgroup holds and delivers the total to all of them.
	 The execution scope is an id of a constant rather than a literal, so the module declares
	 it like any other constant, while the group operation beside it is a literal. Both
	 capabilities are declared here rather than at module set-up, because a kernel that never
	 reduces must not ask the driver for them."

	| scopeId resultId elemType |
	module addCapability: self class groupNonUniformCapability.
	module addCapability: self class groupNonUniformArithmeticCapability.
	scopeId := module constantPool constantUInt32: SpvScope subgroup.
	elemType := self spvTypeFor: aTypeSymbol.
	resultId := module newId.
	regMap at: op result put: resultId.
	blk addInstruction: (SpvInstruction
			 opcode: SpvOpcode opGroupNonUniformFAdd
			 resultType: elemType id
			 resultId: resultId
			 operands: {
					 scopeId.
					 SpvGroupOperation reduce.
					 (self spvIdFor: op inputs first) })
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> emitUniformParam: aParam at: paramIndex [
	"A uniform matrix becomes the one member of a Block-decorated struct in the Uniform storage
	 class, in the set and the binding its annotation carries. The entry block reads the matrix
	 through that member, as it does for a pushed one."

	| variable |
	variable := self
		            declareVariableOfType: (self matrixBlockOf: { aParam } offsets: #( 0 ))
		            in: SpvStorageClass uniform
		            descriptorSet: aParam descriptorSet
		            binding: aParam binding.
	self regMap at: paramIndex put: variable id.
	^ variable
]

{ #category : 'emit' }
PVSPIRVEmitter >> emitVecExtract: index op: op block: blk [
    | resultTypeId resultId |
    resultTypeId := (self spvTypeFor: #f32) id.
    resultId := module newId.
    regMap at: op result put: resultId.
    blk addInstruction: (SpvInstruction
        opcode: SpvOpcode opCompositeExtract
        resultType: resultTypeId
        resultId: resultId
        operands: { (self spvIdFor: op inputs first). index })
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitVecExtractW: op block: blk [

	^ self emitVecExtract: 3 op: op block: blk
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitVecExtractX: op block: blk [

	^ self emitVecExtract: 0 op: op block: blk
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitVecExtractY: op block: blk [

	^ self emitVecExtract: 1 op: op block: blk
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitVecExtractZ: op block: blk [

	^ self emitVecExtract: 2 op: op block: blk
]

{ #category : 'emitting compute' }
PVSPIRVEmitter >> emitWorkItemComponent: compIdx op: op block: blk [
	"The work item parameter stands for the GlobalInvocationId variable, so the component
	 comes from the receiver's own variable."

	^ self
		  emitComponent: compIdx
		  ofVariable: (self spvIdFor: op inputs first)
		  op: op
		  block: blk
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitWorkItemInputForParam: paramIndex [
	"The WorkItem parameter is not a buffer: it reads the GlobalInvocationId built-in, a
	 three-component unsigned vector in the Input storage class."

	| u32T v3u32T pV3u32InT gVar |
	u32T := module typeRegistry intType: 32 signed: false.
	v3u32T := module typeRegistry vectorType: u32T count: 3.
	pV3u32InT := module typeRegistry
		             pointerType: SpvStorageClass input
		             type: v3u32T.
	gVar := SpvGlobalVariable new
		        id: module newId;
		        type: pV3u32InT;
		        storageClass: SpvStorageClass input;
		        yourself.
	module addGlobalVariable: gVar.
	regMap at: paramIndex put: gVar id.
	module
		addDecoration: gVar id
		decoration: SpvDecoration builtIn
		literals: { SpvBuiltIn globalInvocationId }.
	^ gVar
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitWorkItemLocalX: op block: blk [

	^ self emitLocalInvocationComponent: 0 op: op block: blk
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitWorkItemLocalY: op block: blk [

	^ self emitLocalInvocationComponent: 1 op: op block: blk
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitWorkItemLocalZ: op block: blk [

	^ self emitLocalInvocationComponent: 2 op: op block: blk
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitWorkItemX: op block: blk [

	^ self emitWorkItemComponent: 0 op: op block: blk
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitWorkItemY: op block: blk [

	^ self emitWorkItemComponent: 1 op: op block: blk
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitWorkItemZ: op block: blk [

	^ self emitWorkItemComponent: 2 op: op block: blk
]

{ #category : 'emitting - shared memory' }
PVSPIRVEmitter >> emitWorkgroupBarrier: op block: blk [
	"The barrier answers nothing, so the register the send writes stands for the receiver.
	 A kernel that used the value of a barrier send would be refused by type inference
	 before reaching here."

	blk addInstruction: module workgroupBarrierInstruction.
	regMap at: op result put: (self spvIdFor: op inputs first)
]

{ #category : 'emitting' }
PVSPIRVEmitter >> emitted: aWordArray [
	"Stage seven, answered: the SPIR-V words of the module just serialised.

	 Six routes end in a serialisation — the compute kernel and its three control-flow shapes
	 through finishComputeMain:interfaces:, the generic kernel, the two shader kernels and the two
	 selections — and each answers through here, so a recorded compile emits the words once
	 whichever route it took. Outside a recording AlgoCurrentTracer answers the null tracer and
	 this costs one message send."

	AlgoCurrentTracer value phase: #instructionsEmitted data: aWordArray.
	^ aWordArray
]

{ #category : 'emitting compute' }
PVSPIRVEmitter >> ensureBuiltIn: aBuiltInNumber [
	"An input built-in that only the kernel body asks for, created on first use and kept by
	 built-in number so two sends share one variable. Every one of them has to reach the
	 entry point's interface list, which is what keeping them here is for: a module that
	 reads a built-in the entry point does not list is invalid."

	^ demandBuiltIns at: aBuiltInNumber ifAbsentPut: [
		  | var |
		  var := SpvGlobalVariable new
			         id: module newId;
			         type: (module typeRegistry
					          pointerType: SpvStorageClass input
					          type: self uvec3Type);
			         storageClass: SpvStorageClass input;
			         yourself.
		  module addGlobalVariable: var.
		  module
			  addDecoration: var id
			  decoration: SpvDecoration builtIn
			  literals: { aBuiltInNumber }.
		  var ]
]

{ #category : 'private' }
PVSPIRVEmitter >> ensureGlslExtInstSet [
    "Import GLSL.std.450 once; return its result id."
    ^ module importExtInstSet: GlslStd450 instSetName
]

{ #category : 'emitting compute' }
PVSPIRVEmitter >> ensureLocalInvocationIdVariable [
	"Where the invocation sits inside its workgroup. Created on first use like the grid
	 built-in, since a kernel that never addresses shared memory has no reason to read it."

	^ self ensureBuiltIn: SpvBuiltIn localInvocationId
]

{ #category : 'emitting compute' }
PVSPIRVEmitter >> ensureNumWorkgroupsVariable [
	"The NumWorkgroups built-in is created on first use, because only the kernel body says
	 whether the kernel asks for the grid at all."

	^ self ensureBuiltIn: SpvBuiltIn numWorkgroups
]

{ #category : 'emitting compute' }
PVSPIRVEmitter >> finishComputeMain: spvFunc interfaces: interfaces [
	"Register the entry point and its local size. A kernel that asked for the grid geometry
	 or for its position in the workgroup created a built-in variable while its body was
	 emitted, and SPIR-V wants every module-scope variable the entry point touches in the
	 interface list, so those join the declared parameters here. They are added in id order
	 so that compiling the same method twice answers the same bytes."

	| allInterfaces |
	module addFunction: spvFunc.
	allInterfaces := interfaces asOrderedCollection.
	allInterfaces addAll:
		(demandBuiltIns values asSortedCollection: [ :a :b | a id <= b id ]).
	module
		addEntryPoint: spvFunc
		executionModel: SpvExecutionModel glCompute
		name: 'main'
		interfaces: allInterfaces asArray.
	module
		addExecutionMode: spvFunc
		mode: SpvExecutionMode localSize
		literals: annotation localSize.
	^ self emitted: module serialize
]

{ #category : 'initialization' }
PVSPIRVEmitter >> initialize [
	super initialize.
	regMap := Dictionary new.
	outputVarIds := OrderedCollection new.
	demandBuiltIns := Dictionary new.
	sharedVariables := OrderedCollection new.
	isVoidMain := false
]

{ #category : 'accessing' }
PVSPIRVEmitter >> isVoidMain: x [ isVoidMain := x
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> loadParametersOf: ann in: mod into: aBlock [
	"Read every input global into a register. After this the register map holds values, so the
	 operations the simulation produced read them as they would read a function parameter.

	 A pushed or a uniform parameter is read through its block: the chain selects its member, and
	 the load reads the whole matrix from there."

	ann params doWithIndex: [ :param :index |
		| loadId sourceId |
		sourceId := self sourceOf: param at: index of: ann block: aBlock.
		loadId := mod newId.
		aBlock addInstruction: (SpvInstruction
				 opcode: SpvOpcode opLoad
				 resultType: (self spvTypeFor: param type) id
				 resultId: loadId
				 operands: { sourceId }).
		self regMap at: index put: loadId ]
]

{ #category : 'emitting - control flow' }
PVSPIRVEmitter >> loopOn: aConditionId in: aHeaderBlock continue: aContinueBlock enter: anEnteredBlock merge: aMergeBlock [
	"End a loop header on a two-way branch. OpLoopMerge names the block the loop leaves to and
	 the block that branches back, and must come immediately before the conditional branch: that
	 pair is what tells a driver the region is a loop and not a cycle of jumps.

	 The block the true branch enters is not always the continue target. In a single loop it is
	 the latch, which both runs the body and branches back; in the outer header of a nested loop
	 it is the preheader of the inner loop, while the continue target stays the outer latch."

	aHeaderBlock
		addInstruction: (SpvInstruction
				 opcode: SpvOpcode opLoopMerge
				 resultType: nil
				 resultId: nil
				 operands: {
						 aMergeBlock id.
						 aContinueBlock id.
						 SpvLoopControl none });
		terminate: (SpvInstruction
				 opcode: SpvOpcode opBranchConditional
				 resultType: nil
				 resultId: nil
				 operands: {
						 aConditionId.
						 anEnteredBlock id.
						 aMergeBlock id })
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> matrixBlockOf: someParams offsets: byteOffsets [
	"The Block-decorated struct holding the matrices of these parameters, each at its byte. Two
	 blocks of one shape are one type to the module, and a type may carry each decoration once
	 only, so a struct already laid out is answered as it is. One shape has one layout: the
	 offsets follow from the types of the members."

	| structT |
	structT := module typeRegistry structType:
		           (someParams collect: [ :each | self spvTypeFor: each type ]) asArray.
	(module decorations anySatisfy: [ :each | each target = structT id ]) ifTrue: [ ^ structT ].
	module addDecoration: structT id decoration: SpvDecoration block literals: #(  ).
	someParams doWithIndex: [ :each :index |
		self
			decorateMatrixMember: index - 1
			of: structT
			type: each type
			offset: (byteOffsets at: index) ].
	^ structT
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> memberPointerOf: aParam member: memberIndex in: aStorageClass at: paramIndex block: aBlock [
	"The pointer to one member of a block, which is what the entry block loads a pushed or a
	 uniform matrix from."

	| pointerType pointerId |
	pointerType := module typeRegistry
		               pointerType: aStorageClass
		               type: (self spvTypeFor: aParam type).
	pointerId := module newId.
	aBlock addInstruction: (SpvInstruction
			 opcode: SpvOpcode opAccessChain
			 resultType: pointerType id
			 resultId: pointerId
			 operands: {
					 (self regMap at: paramIndex).
					 (module constantPool constantUInt32: memberIndex) }).
	^ pointerId
]

{ #category : 'emitting compute' }
PVSPIRVEmitter >> newComputeMainFunction [
	"A void main() with no parameters, the shape every compute entry point has. The
	 kernel's parameters are interface variables, not function parameters."

	| voidT voidFnT |
	voidT := module typeRegistry voidType.
	voidFnT := module typeRegistry functionType: voidT paramTypes: #().
	^ SpvFunction new
		  id: module newId;
		  returnType: voidT;
		  functionType: voidFnT;
		  module: module;
		  initialize;
		  yourself
]

{ #category : 'type mapping' }
PVSPIRVEmitter >> opcodeFor: spirvOpSymbol [
	^ SpvOpcode perform: spirvOpSymbol asString uncapitalized asSymbol
]

{ #category : 'accessing' }
PVSPIRVEmitter >> outputVarIds [ ^ outputVarIds
]

{ #category : 'emitting - cooperative matrix' }
PVSPIRVEmitter >> pointerInto: aBufferVarId ofType: aBufferTypeSymbol at: anIndexId block: blk [
	"The pointer to one element of a buffer, which is what a cooperative matrix load or
	 store addresses: the instruction reads or writes a whole matrix from there, using the
	 stride to find each row."

	| elemType ptrType pointerId |
	elemType := self bufferElementTypeFor: aBufferTypeSymbol.
	ptrType := module typeRegistry
		           pointerType: SpvStorageClass storageBuffer
		           type: elemType.
	pointerId := module newId.
	blk addInstruction: (SpvInstruction
			 opcode: SpvOpcode opAccessChain
			 resultType: ptrType id
			 resultId: pointerId
			 operands: {
					 aBufferVarId.
					 (module constantPool constantUInt32: self class bufferMemberIndex).
					 anIndexId }).
	^ pointerId
]

{ #category : 'emitting - phis' }
PVSPIRVEmitter >> prependLoopPhisIn: ctx [
	"A phi must be the first instruction of its block, and both its incoming ids are only
	 known once the preheader and the latch are emitted, so the phis go in last and go in
	 at the front."

	| phis hdr |
	phis := ctx at: #phis.
	hdr := ctx at: #headerBlock.
	(phis at: #indices) doWithIndex: [ :k :n |
		| phiType |
		phiType := typeMap
			           at: ((phis at: #latch) at: k)
			           ifAbsent: [ typeMap at: ((phis at: #init) at: k) ].
		hdr prependInstruction: (SpvInstruction
				 opcode: SpvOpcode opPhi
				 resultType: (self spvTypeFor: phiType) id
				 resultId: ((ctx at: #phiResult) at: n)
				 operands: {
						 ((ctx at: #phiInit) at: n).
						 (ctx at: #preBlock) id.
						 ((ctx at: #phiLatch) at: n).
						 (ctx at: #latchBlock) id }) ]
]

{ #category : 'emitting - phis' }
PVSPIRVEmitter >> prependNestedPhisIn: ctx [
	"Both headers take their phis once every block that feeds them is emitted. The inner
	 phis come from the inner preheader and the inner body; the outer phis come from the
	 preheader and the outer latch, which is the block the back edge leaves from."

	(ctx at: #inner)
		at: #header put: (ctx at: #innerHeaderBlock);
		at: #preBlock put: (ctx at: #innerPreBlock);
		at: #latchBlock put: (ctx at: #innerBodyBlock).
	(ctx at: #outer)
		at: #header put: (ctx at: #outerHeaderBlock);
		at: #preBlock put: (ctx at: #preBlock);
		at: #latchBlock put: (ctx at: #outerLatchBlock).
	self prependPhisFor: (ctx at: #inner).
	self prependPhisFor: (ctx at: #outer)
]

{ #category : 'emitting-nested-loop' }
PVSPIRVEmitter >> prependPhisFor: aLoopLevel [
	"A phi must be the first instruction of its block, and both its incoming ids are only
	 known once the body is emitted, so the phis go in last and go in at the front. The
	 three blocks a phi names are read off the level, which is what the caller filled in
	 once it knew which block the back edge leaves from."

	| phis hdr preBlk latchBlk |
	phis := aLoopLevel at: #phis.
	hdr := aLoopLevel at: #header.
	preBlk := aLoopLevel at: #preBlock.
	latchBlk := aLoopLevel at: #latchBlock.
	(phis at: #indices) doWithIndex: [ :k :n |
		| phiType |
		phiType := typeMap
			           at: ((phis at: #latch) at: k)
			           ifAbsent: [ typeMap at: ((phis at: #init) at: k) ].
		hdr prependInstruction: (SpvInstruction
				 opcode: SpvOpcode opPhi
				 resultType: (self spvTypeFor: phiType) id
				 resultId: ((aLoopLevel at: #resultIds) at: n)
				 operands: {
						 ((aLoopLevel at: #initIds) at: n).
						 preBlk id.
						 ((aLoopLevel at: #latchIds) at: n).
						 latchBlk id }) ]
]

{ #category : 'emitting - phis' }
PVSPIRVEmitter >> redirectToPhiResultsFor: aLoopLevel [
	"Point the registers the level was entered with at its phi results. The exit block asks
	 for this again after the inner loop has redirected the same registers at its own phis:
	 an inner phi does not dominate the outer loop's merge block, and the value that leaves
	 the outer loop is the outer phi."

	| phis |
	phis := aLoopLevel at: #phis.
	(phis at: #indices) doWithIndex: [ :k :n |
		regMap
			at: ((phis at: #init) at: k)
			put: ((aLoopLevel at: #resultIds) at: n) ]
]

{ #category : 'accessing' }
PVSPIRVEmitter >> regMap [
^ regMap
]

{ #category : 'accessing' }
PVSPIRVEmitter >> regMap: d [
	regMap := d
]

{ #category : 'emitting - phis' }
PVSPIRVEmitter >> reservePhiResultsFor: aLoopLevel [
	"Name the phi results of one loop level and point the registers the level was entered
	 with at them, so that every block inside the loop reads the phi rather than the value
	 from before the loop. The init ids are read first, because the redirection overwrites
	 the entries they come from."

	| phis |
	phis := aLoopLevel at: #phis.
	aLoopLevel
		at: #initIds
		put: ((phis at: #indices) collect: [ :k |
				 self spvIdFor: ((phis at: #init) at: k) ]).
	aLoopLevel
		at: #resultIds
		put: ((phis at: #indices) collect: [ :k | module newId ]).
	self redirectToPhiResultsFor: aLoopLevel
]

{ #category : 'private' }
PVSPIRVEmitter >> sampledImage2DType [
	"A two-dimensional float picture paired with a sampler: what a #sampler2D parameter is, and
	 what a sample of it answers four floats of."

	^ module typeRegistry sampledImageType:
		  (module typeRegistry
			   imageType: (module typeRegistry floatType: 32)
			   dim: SpvImageType dim2D)
]

{ #category : 'emitting - control flow' }
PVSPIRVEmitter >> selectOn: aConditionId in: aBlock true: trueBlock false: falseBlock merge: mergeBlock [
	"End a block on a two-way branch. OpSelectionMerge names the block the two arms rejoin at,
	 and must come immediately before the conditional branch: that pair is what tells a driver
	 the region is structured."

	aBlock
		addInstruction: (SpvInstruction
				 opcode: SpvOpcode opSelectionMerge
				 resultType: nil
				 resultId: nil
				 operands: {
						 mergeBlock id.
						 SpvSelectionControl none });
		terminate: (SpvInstruction
				 opcode: SpvOpcode opBranchConditional
				 resultType: nil
				 resultId: nil
				 operands: {
						 aConditionId.
						 trueBlock id.
						 falseBlock id })
]

{ #category : 'accessing' }
PVSPIRVEmitter >> selectorTable [
	"What a Pharo selector means in SPIR-V. It is given to me, and a send it does not name is
	 what I refuse to emit."

	<archRelation: #one to: #PVSelectorTable>
	^ selectorTable
]

{ #category : 'accessing' }
PVSPIRVEmitter >> selectorTable: aValue [
	selectorTable := aValue
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> shaderFor: ann executionModel: execModel do: aBlock [
	"The route every shader takes, with the body left to the caller. The parameters become input
	 globals and the declared outputs become output globals; the entry point is a void main; its
	 first block loads every input into a register. The block is then evaluated with the module,
	 the function, that first block and the temporary definitions a simulation starts from, and
	 what it leaves behind is closed into a module and answered as words.

	 A caller must terminate every block it adds, including the one it is given."

	| mod spvFunc firstBlock interfaces paramTempDefs |
	self annotation: ann.
	mod := self module.
	mod beShaderModule.
	interfaces := OrderedCollection new.
	paramTempDefs := self
		                 declareInputGlobalsOf: ann
		                 in: mod
		                 interfaces: interfaces.
	self declareOutputGlobalsOf: ann in: mod interfaces: interfaces.
	spvFunc := self voidMainFunctionIn: mod.
	firstBlock := spvFunc addBlock.
	self loadParametersOf: ann in: mod into: firstBlock.
	aBlock
		value: mod
		value: spvFunc
		value: firstBlock
		value: paramTempDefs.
	^ self
		  emitModule: mod
		  entryPoint: spvFunc
		  executionModel: execModel
		  interfaces: interfaces
]

{ #category : 'emitting - shared memory' }
PVSPIRVEmitter >> sharedElementTypeFor: aSharedTypeSymbol [
	"The tile declaration, every load and every store ask here, because a module whose
	 three answers disagree declares one array and indexes another."

	^ self spvTypeFor: (self class sharedElementTypeOf: aSharedTypeSymbol)
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> sourceOf: aParam at: paramIndex of: anAnnotation block: aBlock [
	"What the entry block loads a parameter from: its member of the pushed block, the one member
	 of its uniform block, or its own variable."

	aParam isPushConstant ifTrue: [
		^ self
			  memberPointerOf: aParam
			  member: (anAnnotation pushedParams indexOf: aParam) - 1
			  in: SpvStorageClass pushConstant
			  at: paramIndex
			  block: aBlock ].
	aParam isUniform ifTrue: [
		^ self
			  memberPointerOf: aParam
			  member: self class uniformMemberIndex
			  in: SpvStorageClass uniform
			  at: paramIndex
			  block: aBlock ].
	^ self regMap at: paramIndex
]

{ #category : 'private' }
PVSPIRVEmitter >> spvIdFor: regId [
	^ regMap at: regId ifAbsent: [ PVTypeError signal: 'No SpvId for register: ' , regId printString ]
]

{ #category : 'private' }
PVSPIRVEmitter >> spvTypeFor: typeSymbol [
    (self class cooperativeMatrixValueTypes includesKey: typeSymbol) ifTrue: [
        ^ self cooperativeMatrixTypeFor: typeSymbol ].
    typeSymbol = #f32  ifTrue: [ ^ module typeRegistry floatType: 32 ].
    typeSymbol = #f16  ifTrue: [ ^ module typeRegistry floatType: 16 ].
    typeSymbol = #i32  ifTrue: [ ^ module typeRegistry intType: 32 signed: true ].
    typeSymbol = #u32  ifTrue: [ ^ module typeRegistry intType: 32 signed: false ].
    typeSymbol = #bool ifTrue: [ ^ module typeRegistry boolType ].
    typeSymbol = #void ifTrue: [ ^ module typeRegistry voidType ].
    typeSymbol = #vec2 ifTrue: [ ^ module typeRegistry vectorType: (module typeRegistry floatType: 32) count: 2 ].
    typeSymbol = #vec3 ifTrue: [ ^ module typeRegistry vectorType: (module typeRegistry floatType: 32) count: 3 ].
    typeSymbol = #vec4 ifTrue: [ ^ module typeRegistry vectorType: (module typeRegistry floatType: 32) count: 4 ].
    typeSymbol = #bvec3 ifTrue: [ ^ module typeRegistry vectorType: module typeRegistry boolType count: 3 ].
    typeSymbol = #sampler2D ifTrue: [ ^ self sampledImage2DType ].
    typeSymbol = #mat4 ifTrue: [
        | vec4T | vec4T := module typeRegistry vectorType: (module typeRegistry floatType: 32) count: 4.
        ^ module typeRegistry matrixType: vec4T columns: 4 ].
    PVTypeError signal: 'Unknown type: ' , typeSymbol
]

{ #category : 'accessing' }
PVSPIRVEmitter >> typeMap [
	^ typeMap
]

{ #category : 'accessing' }
PVSPIRVEmitter >> typeMap: aValue [
	typeMap := aValue
]

{ #category : 'type mapping' }
PVSPIRVEmitter >> uvec3Type [
	"The type of every invocation built-in: three unsigned 32-bit components. The registry
	 deduplicates, so asking for it costs a lookup and cannot drift from the type the rest
	 of the module uses."

	^ module typeRegistry
		  vectorType: (module typeRegistry intType: 32 signed: false)
		  count: 3
]

{ #category : 'emitting - compute' }
PVSPIRVEmitter >> valueFunctionFor: ann in: mod [
	"The function a kernel that answers a value is emitted into: it returns what its first
	 parameter is typed as, takes every parameter of the annotation, and declares one
	 OpFunctionParameter per parameter, each carrying the id the register map already holds.

	 The register map must be seeded before this is sent, because the parameter instructions
	 read the ids from it."

	| returnType parameterTypes functionType spvFunc |
	returnType := self spvTypeFor: ann params first type.
	parameterTypes := ann params collect: [ :param |
		                  self spvTypeFor: param type ].
	functionType := mod typeRegistry
		                functionType: returnType
		                paramTypes: parameterTypes asArray.
	spvFunc := SpvFunction new
		           id: mod newId;
		           returnType: returnType;
		           functionType: functionType;
		           module: mod;
		           initialize;
		           yourself.
	ann params doWithIndex: [ :param :index |
		spvFunc parameters add: (SpvInstruction
				 opcode: SpvOpcode opFunctionParameter
				 resultType: (self spvTypeFor: param type) id
				 resultId: (self regMap at: index)
				 operands: #(  )) ].
	^ spvFunc
]

{ #category : 'emitting - shader' }
PVSPIRVEmitter >> voidMainFunctionIn: mod [
	"The entry point of a shader takes nothing and answers nothing: it reads and writes global
	 variables instead. Flagging the emitter void-main is what makes a return of a value become
	 a store into the output variable.

	 The void type and the function type are registered before the function takes an id, because
	 the ids of a module are handed out in the order they are asked for and a reader comparing
	 two modules compares those numbers."

	| voidType functionType |
	voidType := mod typeRegistry voidType.
	functionType := mod typeRegistry functionType: voidType paramTypes: #(  ).
	self isVoidMain: true.
	^ SpvFunction new
		  id: mod newId;
		  returnType: voidType;
		  functionType: functionType;
		  module: mod;
		  initialize;
		  yourself
]
