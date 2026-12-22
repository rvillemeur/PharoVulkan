"
Dispatch table mapping Pharo message sends to SPIR-V operations. Covers i32, u32, f32 and f16 arithmetic (+, -, *, /, //, \\, <, <=), vector and mat4 operations, the GLSL.std.450 calls, work item queries and buffer indexing. Half precision reuses the float instructions and differs only in result type. Used by PVTypeInferencer at stage 6.
"
Class {
	#name : 'PVSelectorTable',
	#superclass : 'Object',
	#instVars : [
		'table'
	],
	#category : 'PharoVulkan-Compiler-Selectors',
	#package : 'PharoVulkan-Compiler',
	#tag : 'Selectors'
}

{ #category : 'constants' }
PVSelectorTable class >> keySeparator [
	"What a key puts between the selector and the receiver type. A selector carries colons of
	 its own, so a key is split at the last one and not at the first."

	^ $:
]

{ #category : 'factory' }
PVSelectorTable class >> standard [ ^ self new initializeStandardMappings; initializeVecMappings; initializeGLSLMappings; yourself
]

{ #category : 'lookup' }
PVSelectorTable >> at: selector receiverType: recvType [
	^ table at: (self keyFor: selector receiverType: recvType) ifAbsent: [ nil ]
]

{ #category : 'private' }
PVSelectorTable >> at: selector receiverType: recvType put: mapping [
	table at: (self keyFor: selector receiverType: recvType) put: mapping
]

{ #category : 'inspector' }
PVSelectorTable >> dispatchRows [
	"One row per mapping: the receiver type, the selector, the SPIR-V operation it becomes and
	 the type of its result. The selector and the receiver type come from the table's own key
	 inverse, so a change of key shape is a change in one method. Sorted by receiver type and
	 then by selector, which is how the DSL's coverage of a type is read."

	^ ((table associations collect: [ :each |
		    | parts |
		    parts := self selectorAndReceiverTypeOf: each key.
		    Dictionary newFrom: {
				    (#receiverType -> parts second).
				    (#selector -> parts first).
				    (#operation -> each value spirvOp asString).
				    (#resultType -> each value resultTypeSymbol asString) } ])
		   asSortedCollection: [ :a :b |
		   (a at: #receiverType) , (a at: #selector)
		   <= ((b at: #receiverType) , (b at: #selector)) ]) asArray
]

{ #category : 'initialization' }
PVSelectorTable >> initialize [

	super initialize.
	table := Dictionary new
]

{ #category : 'private' }
PVSelectorTable >> initializeBufferMappings [
self at: 'at:' receiverType: #bufferOf_f32 put: (PVSelectorMapping spirvOp: #bufferLoad resultType: #f32).
self at: 'at:' receiverType: #bufferOf_i32 put: (PVSelectorMapping spirvOp: #bufferLoad resultType: #i32).
self at: 'at:put:' receiverType: #bufferOf_f32 put: (PVSelectorMapping spirvOp: #bufferStore resultType: #void).
self at: 'at:put:' receiverType: #bufferOf_i32 put: (PVSelectorMapping spirvOp: #bufferStore resultType: #void)
]

{ #category : 'private' }
PVSelectorTable >> initializeCooperativeMatrixMappings [
	"Three selectors reach the three cooperative matrix instructions. The operand role is
	 carried by the receiver type rather than by an argument: a cooperative matrix type is
	 fixed to one role in SPIR-V, so a load of the A factor and a load of the B factor
	 build different types and cannot share one mapping. The product accumulates in f32
	 from f16 factors, which is the configuration the device here reports."

	self
		at: 'coopMatLoad:'
		receiverType: #matrixABufferOf_f16
		put: (PVSelectorMapping spirvOp: #coopMatrixLoad resultType: #coopMatrixA_f16).
	self
		at: 'coopMatLoad:'
		receiverType: #matrixBBufferOf_f16
		put: (PVSelectorMapping spirvOp: #coopMatrixLoad resultType: #coopMatrixB_f16).
	self
		at: 'coopMatMulAdd:'
		receiverType: #coopMatrixA_f16
		put: (PVSelectorMapping
				 spirvOp: #coopMatrixMulAdd
				 resultType: #coopMatrixAccumulator_f32).
	self
		at: 'coopMatStore:'
		receiverType: #accumulatorBufferOf_f32
		put: (PVSelectorMapping spirvOp: #coopMatrixStore resultType: #void)
]

{ #category : 'private' }
PVSelectorTable >> initializeGLSLMappings [
self at: 'normalize' receiverType: #vec3 put: (PVSelectorMapping spirvOp: #glslNormalize resultType: #vec3).
self at: 'length' receiverType: #vec3 put: (PVSelectorMapping spirvOp: #glslLength resultType: #f32).
self at: 'mix:factor:' receiverType: #vec3 put: (PVSelectorMapping spirvOp: #glslFMix resultType: #vec3).
self at: 'clamp:to:' receiverType: #f32 put: (PVSelectorMapping spirvOp: #glslFClamp resultType: #f32).
self at: 'sqrt' receiverType: #f32 put: (PVSelectorMapping spirvOp: #glslSqrt resultType: #f32)
]

{ #category : 'private' }
PVSelectorTable >> initializeHalfMappings [
	"Half precision arithmetic uses the same instructions as single precision, so only the
	 result type differs; a comparison answers a bool at either width. The two conversions
	 let a kernel hold halves and accumulate in float, which a long dot product needs."

	self at: '+' receiverType: #f16 put: (PVSelectorMapping spirvOp: #OpFAdd resultType: #f16).
	self at: '-' receiverType: #f16 put: (PVSelectorMapping spirvOp: #OpFSub resultType: #f16).
	self at: '*' receiverType: #f16 put: (PVSelectorMapping spirvOp: #OpFMul resultType: #f16).
	self at: '/' receiverType: #f16 put: (PVSelectorMapping spirvOp: #OpFDiv resultType: #f16).
	self at: '<' receiverType: #f16 put: (PVSelectorMapping spirvOp: #OpFOrdLessThan resultType: #bool).
	self at: '<=' receiverType: #f16 put: (PVSelectorMapping spirvOp: #OpFOrdLessThanEqual resultType: #bool).
	self at: 'asF32' receiverType: #f16 put: (PVSelectorMapping spirvOp: #OpFConvert resultType: #f32).
	self at: 'asF16' receiverType: #f32 put: (PVSelectorMapping spirvOp: #OpFConvert resultType: #f16).
	self at: 'at:' receiverType: #bufferOf_f16 put: (PVSelectorMapping spirvOp: #bufferLoad resultType: #f16).
	self at: 'at:put:' receiverType: #bufferOf_f16 put: (PVSelectorMapping spirvOp: #bufferStore resultType: #void)
]

{ #category : 'private' }
PVSelectorTable >> initializeSamplingMappings [
	"A sample answers four floats whatever the texture's format, and takes no level: the
	 implicit-level instruction lets the hardware choose one of the mip chain."

	self
		at: 'sampleAt:'
		receiverType: #sampler2D
		put: (PVSelectorMapping
				 spirvOp: #OpImageSampleImplicitLod
				 resultType: #vec4)
]

{ #category : 'private' }
PVSelectorTable >> initializeScalarMappings [
self at: '+' receiverType: #f32 put: (PVSelectorMapping spirvOp: #OpFAdd resultType: #f32).
self at: '-' receiverType: #f32 put: (PVSelectorMapping spirvOp: #OpFSub resultType: #f32).
self at: '*' receiverType: #f32 put: (PVSelectorMapping spirvOp: #OpFMul resultType: #f32).
self at: '/' receiverType: #f32 put: (PVSelectorMapping spirvOp: #OpFDiv resultType: #f32).
self at: '<' receiverType: #f32 put: (PVSelectorMapping spirvOp: #OpFOrdLessThan resultType: #bool).
self at: '<=' receiverType: #f32 put: (PVSelectorMapping spirvOp: #OpFOrdLessThanEqual resultType: #bool).
self at: '+' receiverType: #i32 put: (PVSelectorMapping spirvOp: #OpIAdd resultType: #i32).
self at: '-' receiverType: #i32 put: (PVSelectorMapping spirvOp: #OpISub resultType: #i32).
self at: '*' receiverType: #i32 put: (PVSelectorMapping spirvOp: #OpIMul resultType: #i32).
self at: '//' receiverType: #i32 put: (PVSelectorMapping spirvOp: #OpSDiv resultType: #i32).
self at: '\\' receiverType: #i32 put: (PVSelectorMapping spirvOp: #OpSMod resultType: #i32).
self at: '<' receiverType: #i32 put: (PVSelectorMapping spirvOp: #OpSLessThan resultType: #bool).
self at: '<=' receiverType: #i32 put: (PVSelectorMapping spirvOp: #OpSLessThanEqual resultType: #bool).
self at: '+' receiverType: #u32 put: (PVSelectorMapping spirvOp: #OpIAdd resultType: #u32).
self at: '*' receiverType: #u32 put: (PVSelectorMapping spirvOp: #OpIMul resultType: #u32)
]

{ #category : 'initialization' }
PVSelectorTable >> initializeSharedMappings [
	"A workgroup tile is indexed like a buffer but reaches a different storage class, so it
	 needs its own receiver types rather than reusing the buffer mappings. Read off the
	 emitter's shared element types, so a tile type the emitter can declare cannot be one a
	 kernel body is unable to index."

	PVSPIRVEmitter sharedElementTypes keysAndValuesDo: [
		:sharedType
		:elementType |
		self
			at: 'at:'
			receiverType: sharedType
			put: (PVSelectorMapping spirvOp: #sharedLoad resultType: elementType).
		self
			at: 'at:put:'
			receiverType: sharedType
			put: (PVSelectorMapping spirvOp: #sharedStore resultType: #void) ]
]

{ #category : 'private' }
PVSelectorTable >> initializeStandardMappings [
	self initializeScalarMappings.
	self initializeWorkItemMappings.
	self initializeBufferMappings.
	self initializeSharedMappings.
	self initializeHalfMappings.
	self initializeSubgroupMappings.
	self initializeCooperativeMatrixMappings.
	self initializeSamplingMappings
]

{ #category : 'private' }
PVSelectorTable >> initializeSubgroupMappings [
	"Unlike every other entry in this table, subgroupSum is a group operation: its result
	 depends on what the other lanes of the subgroup hold, so every lane must reach it. A
	 kernel that sends it from one arm of a branch is undefined, which is why the only kernel
	 that sends it has a straight line body."

	self
		at: 'subgroupSum'
		receiverType: #f32
		put: (PVSelectorMapping spirvOp: #subgroupReduceSum resultType: #f32)
]

{ #category : 'initialization' }
PVSelectorTable >> initializeVecMappings [
    "Component-wise arithmetic on vec types"
    #(#vec2 #vec3 #vec4) do: [:t |
        self at: '+' receiverType: t put: (PVSelectorMapping spirvOp: #OpFAdd resultType: t).
        self at: '-' receiverType: t put: (PVSelectorMapping spirvOp: #OpFSub resultType: t).
        self at: '*' receiverType: t put: (PVSelectorMapping spirvOp: #OpFMul resultType: t)].
    "Composite construction via , chaining"
    self at: ',' receiverType: #f32  put: (PVSelectorMapping spirvOp: #compositeConstruct resultType: #vec2).
    self at: ',' receiverType: #vec2 put: (PVSelectorMapping spirvOp: #compositeConstruct resultType: #vec3).
    self at: ',' receiverType: #vec3 put: (PVSelectorMapping spirvOp: #compositeConstruct resultType: #vec4).
    "Component extraction x/y/z/w"
    #(#vec2 #vec3 #vec4) do: [:t |
        self at: 'x' receiverType: t put: (PVSelectorMapping spirvOp: #vecExtractX resultType: #f32).
        self at: 'y' receiverType: t put: (PVSelectorMapping spirvOp: #vecExtractY resultType: #f32)].
    #(#vec3 #vec4) do: [:t |
        self at: 'z' receiverType: t put: (PVSelectorMapping spirvOp: #vecExtractZ resultType: #f32)].
    self at: 'w' receiverType: #vec4 put: (PVSelectorMapping spirvOp: #vecExtractW resultType: #f32).
    "Mat4 * vec4"
    self at: '*' receiverType: #mat4 put: (PVSelectorMapping spirvOp: #OpMatrixTimesVector resultType: #vec4).
    "Dot product"
    self at: 'dot:' receiverType: #vec3 put: (PVSelectorMapping spirvOp: #OpDot resultType: #f32)
]

{ #category : 'private' }
PVSelectorTable >> initializeWorkItemMappings [
	self at: 'x' receiverType: #workItem put: (PVSelectorMapping spirvOp: #workItemX resultType: #u32).
	self at: 'y' receiverType: #workItem put: (PVSelectorMapping spirvOp: #workItemY resultType: #u32).
	self at: 'z' receiverType: #workItem put: (PVSelectorMapping spirvOp: #workItemZ resultType: #u32).
	"The local indices read a different built-in from x, y and z: LocalInvocationId counts
	 inside the workgroup, which is what addresses a slot of shared memory."
	self at: 'localX' receiverType: #workItem put: (PVSelectorMapping spirvOp: #workItemLocalX resultType: #u32).
	self at: 'localY' receiverType: #workItem put: (PVSelectorMapping spirvOp: #workItemLocalY resultType: #u32).
	self at: 'localZ' receiverType: #workItem put: (PVSelectorMapping spirvOp: #workItemLocalZ resultType: #u32).
	"barrier is the one work item selector that reads nothing and answers nothing: like
	 subgroupSum it is a group operation, so every invocation of the workgroup must reach it."
	self at: 'barrier' receiverType: #workItem put: (PVSelectorMapping spirvOp: #workgroupBarrier resultType: #void).
	"gridWidth is dispatch geometry, not an invocation index: groupCountX times localSizeX."
	self at: 'gridWidth' receiverType: #workItem put: (PVSelectorMapping spirvOp: #workItemGridWidth resultType: #u32)
]

{ #category : 'inspector' }
PVSelectorTable >> inspectorDispatch: aBuilder [
	"Every send this table maps to a SPIR-V operation. A kernel refused for 'No SPIR-V mapping
	 for x on y' is read here: the row that would carry that send is the one missing."

	<inspectorPresentationOrder: 10 title: 'Dispatch'>
	^ aBuilder newTable
		  addColumn: (SpStringTableColumn
				   title: 'Receiver type'
				   evaluated: [ :each | each at: #receiverType ]);
		  addColumn: (SpStringTableColumn title: 'Selector' evaluated: [ :each |
					   each at: #selector ]);
		  addColumn: (SpStringTableColumn title: 'Operation' evaluated: [ :each |
					   each at: #operation ]);
		  addColumn: (SpStringTableColumn title: 'Result type' evaluated: [ :each |
					   each at: #resultType ]);
		  items: self dispatchRows;
		  yourself
]

{ #category : 'private' }
PVSelectorTable >> keyFor: aSelector receiverType: aReceiverType [
	"The one place a mapping's key is built, so a lookup, a store and the Dispatch view cannot
	 disagree about its shape."

	^ aSelector , (String with: self class keySeparator)
	  , aReceiverType asString
]

{ #category : 'private' }
PVSelectorTable >> selectorAndReceiverTypeOf: aKey [
	"The inverse of keyFor:receiverType:: the selector and the receiver type a key was built
	 from. The split is at the last separator, because a keyword selector holds separators of
	 its own."

	| index |
	index := aKey lastIndexOf: self class keySeparator.
	^ {
		  (aKey copyFrom: 1 to: index - 1).
		  (aKey copyFrom: index + 1 to: aKey size) }
]

{ #category : 'accessing' }
PVSelectorTable >> size [
	"How many sends this table maps, which is what a reader counts the coverage of the DSL by."

	^ table size
]

{ #category : 'accessing' }
PVSelectorTable >> table [
	"One mapping per selector a kernel may send, keyed by the selector as a string. The keys say
	 what a kernel may write; the mappings say what it means in SPIR-V."

	<archRelation: #many to: #PVSelectorMapping>
	^ table
]
