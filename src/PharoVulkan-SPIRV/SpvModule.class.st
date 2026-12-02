"
Top-level SPIR-V module. Owns all sections in the required emission order:
capabilities, extensions, ext-inst-sets, memory model, entry points, execution modes,
annotations, types/constants/globals, functions.
Create via SpvModule new. Serialize via SpvSerializer serialize:.
Key methods: newId, addCapability:, addFunction:, addEntryPoint:executionModel:name:interfaces:,
typeRegistry, constantPool, serialize.
"
Class {
	#name : 'SpvModule',
	#superclass : 'Object',
	#instVars : [
		'nextId',
		'capabilities',
		'extensions',
		'extInstSets',
		'addressingModel',
		'memoryModel',
		'entryPoints',
		'executionModes',
		'decorations',
		'typeRegistry',
		'constantPool',
		'globalVariables',
		'functions'
	],
	#category : 'PharoVulkan-SPIRV-Builder',
	#package : 'PharoVulkan-SPIRV',
	#tag : 'Builder'
}

{ #category : 'constants' }
SpvModule class >> glsl450MemoryModel [
	"Memory model GLSL450 = 1, the model a module uses unless it asks for another."

	^ 1
]

{ #category : 'constants' }
SpvModule class >> logicalAddressingModel [
	"Addressing model Logical = 0, the only one a Vulkan shader may use: no physical
	 pointer arithmetic."

	^ 0
]

{ #category : 'constants' }
SpvModule class >> shaderCapability [
	"Capability Shader = 1, the one capability every module this project emits declares."

	^ 1
]

{ #category : 'constants' }
SpvModule class >> vulkanMemoryModel [
	"Memory model Vulkan = 3. A module declaring the VulkanMemoryModel capability must name
	 this model, which is what a cooperative matrix module needs; the default GLSL450 = 1
	 serves every other kernel in this project."

	^ 3
]

{ #category : 'building' }
SpvModule >> addCapability: aSymbol [
    (capabilities includes: aSymbol) ifFalse: [ capabilities add: aSymbol ]
]

{ #category : 'building' }
SpvModule >> addDecoration: anId decoration: decorationInt literals: anArray [
	decorations add: (SpvDecorate
			 target: anId
			 decoration: decorationInt
			 literals: anArray)
]

{ #category : 'building' }
SpvModule >> addEntryPoint: anSpvFunction executionModel: modelInt name: aString interfaces: anArray [
    entryPoints add: {anSpvFunction. modelInt. aString. anArray}
]

{ #category : 'building' }
SpvModule >> addExecutionMode: anSpvFunction mode: modeInt literals: anArray [
    executionModes add: {anSpvFunction. modeInt. anArray}
]

{ #category : 'building' }
SpvModule >> addExtension: aString [
    (extensions includes: aString) ifFalse: [ extensions add: aString ]
]

{ #category : 'building' }
SpvModule >> addFunction: anSpvFunction [
    functions add: anSpvFunction
]

{ #category : 'building' }
SpvModule >> addGlobalVariable: anSpvGlobalVariable [
    globalVariables add: anSpvGlobalVariable
]

{ #category : 'building' }
SpvModule >> addMemberDecoration: aStructId member: memberIdx decoration: decorationInt literals: anArray [
	decorations add: (SpvMemberDecorate
			 target: aStructId
			 member: memberIdx
			 decoration: decorationInt
			 literals: anArray)
]

{ #category : 'accessing' }
SpvModule >> addressingModel [ ^ addressingModel
]

{ #category : 'prologue' }
SpvModule >> beShaderModule [
	"The prologue of every module this project emits: the Shader capability, the Logical
	 addressing model and the GLSL450 memory model. Ten emitter methods wrote these three
	 numbers out by hand before this message existed."

	self addCapability: self class shaderCapability.
	self
		setAddressingModel: self class logicalAddressingModel
		memoryModel: self class glsl450MemoryModel.
	^ self
]

{ #category : 'accessing' }
SpvModule >> bound [ ^ nextId
]

{ #category : 'accessing' }
SpvModule >> capabilities [    ^ capabilities
]

{ #category : 'accessing' }
SpvModule >> constantPool [
	"The one place a constant of mine is interned, the same bargain the type registry makes: one
	 instruction per value, named again wherever that value is used."

	<archRelation: #one to: #SpvConstantPool opposite: #module>
	^ constantPool
]

{ #category : 'accessing' }
SpvModule >> decorations [
	"What I say about an id beyond its type: a binding, a descriptor set, an array stride, a
	 member offset, a built-in. One annotation per statement, serialized before the types."

	<archRelation: #many to: #SpvAnnotation>
	^ decorations
]

{ #category : 'accessing' }
SpvModule >> entryPoints [     ^ entryPoints
]

{ #category : 'accessing' }
SpvModule >> executionModes [  ^ executionModes
]

{ #category : 'accessing' }
SpvModule >> extInstSets [     ^ extInstSets
]

{ #category : 'accessing' }
SpvModule >> extensions [      ^ extensions
]

{ #category : 'accessing' }
SpvModule >> functions [
	"The functions I hold, in the order they are serialized. A module a driver accepts holds at
	 least the one an entry point names."

	<archRelation: #many to: #SpvFunction opposite: #module>
	^ functions
]

{ #category : 'accessing' }
SpvModule >> globalVariables [
	"The variables that live outside every function: the buffers a kernel reads and writes, the
	 built-ins it asks for, and the workgroup-shared arrays it declares."

	<archRelation: #many to: #SpvGlobalVariable>
	^ globalVariables
]

{ #category : 'inspecting' }
SpvModule >> headerRows [
	"Read by inspectorHeader:, and built from the constants themselves, so a prologue that
	 stops being the shader one shows a different value here without this method changing."

	^ {
		  (Dictionary new
			   at: #fact put: 'Capabilities';
			   at: #value put: capabilities asArray printString;
			   at: #expected put: { self class shaderCapability } printString;
			   yourself).
		  (Dictionary new
			   at: #fact put: 'Addressing model';
			   at: #value put: addressingModel printString;
			   at: #expected put: self class logicalAddressingModel printString;
			   yourself).
		  (Dictionary new
			   at: #fact put: 'Memory model';
			   at: #value put: memoryModel printString;
			   at: #expected put: self class glsl450MemoryModel printString;
			   yourself) }
]

{ #category : 'building' }
SpvModule >> importExtInstSet: aName [
	"Import an extended instruction set (e.g. GLSL.std.450). Returns its result id."

	^ extInstSets at: aName ifAbsentPut: [
			  | id |
			  id := self newId.
			  id ]
]

{ #category : 'initialization' }
SpvModule >> initialize [

	super initialize.
	nextId := 1.
	capabilities := OrderedCollection new.
	extensions := OrderedCollection new.
	extInstSets := Dictionary new.
	addressingModel := 0. "Logical"
	memoryModel := 1. "GLSL450"
	entryPoints := OrderedCollection new.
	executionModes := OrderedCollection new.
	decorations := OrderedCollection new.
	globalVariables := OrderedCollection new.
	functions := OrderedCollection new.
	typeRegistry := SpvTypeRegistry on: self.
	constantPool := SpvConstantPool on: self
]

{ #category : 'inspecting' }
SpvModule >> inspectorHeader: aBuilder [
	"The three facts beShaderModule writes, each beside the value the shader prologue asks
	 for. A module serialises and still fails spirv-val when one of them is unset."

	<inspectorPresentationOrder: 5 title: 'Header'>
	^ aBuilder newTable
		  addColumn: (SpStringTableColumn title: 'Fact' evaluated: [ :each |
				   each at: #fact ]);
		  addColumn: (SpStringTableColumn title: 'Module' evaluated: [ :each |
				   each at: #value ]);
		  addColumn: (SpStringTableColumn title: 'Shader prologue' evaluated: [ :each |
				   each at: #expected ]);
		  items: self headerRows;
		  yourself
]

{ #category : 'accessing' }
SpvModule >> memoryModel [     ^ memoryModel
]

{ #category : 'id-allocation' }
SpvModule >> newId [
    "Allocate and return the next fresh SPIR-V result id."
    | id |
    id := nextId.
    nextId := nextId + 1.
    ^ id
]

{ #category : 'serialization' }
SpvModule >> serialize [
    ^ SpvSerializer serialize: self
]

{ #category : 'building' }
SpvModule >> setAddressingModel: addrModel memoryModel: memModel [
    addressingModel := addrModel.
    memoryModel := memModel
]

{ #category : 'accessing' }
SpvModule >> typeRegistry [
	"The one place a type of mine is interned. Two requests for the same shape answer the same
	 type object, which is what makes a SPIR-V type id unique in a module."

	<archRelation: #one to: #SpvTypeRegistry opposite: #module>
	^ typeRegistry
]

{ #category : 'instructions' }
SpvModule >> workgroupBarrierInstruction [
	"The barrier a tiled kernel puts between filling a shared tile and reading it. All three
	 operands are ids of constants, which the pool declares and deduplicates. The semantics
	 name the Workgroup storage class, because a barrier that only synchronised execution
	 would let a lane read a tile slot its neighbour has written but not yet made visible.
	 It lives on the module rather than the builder so that the hand-built and the compiled
	 path share one definition."

	| scopeId semanticsId |
	scopeId := constantPool constantUInt32: SpvScope workgroup.
	semanticsId := constantPool constantUInt32:
		               (SpvMemorySemantics acquireRelease bitOr:
			                SpvMemorySemantics workgroupMemory).
	^ SpvInstruction
		  opcode: SpvOpcode opControlBarrier
		  operands: {
				  scopeId.
				  scopeId.
				  semanticsId }
]
