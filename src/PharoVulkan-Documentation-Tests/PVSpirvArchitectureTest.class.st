Class {
	#name : 'PVSpirvArchitectureTest',
	#superclass : 'TestCase',
	#category : 'PharoVulkan-Documentation-Tests',
	#package : 'PharoVulkan-Documentation-Tests'
}

{ #category : 'declaring' }
PVSpirvArchitectureTest class >> builderDeclarations [
	"What the module under construction holds, one row per declaration: the class, the role, the
	 multiplicity and the target.

	 A builder points at the module it adds to and at the block it is adding to. A module holds
	 the two tables that intern its types and its constants, its global variables, its functions
	 and what it says about an id. A function holds its signature, its parameters and its
	 blocks; a block holds its instructions and the one instruction that leaves it.

	 The registry and the pool expose neither of their slots, so their two rows are declared in a
	 class-side archRelations table and read back here exactly like a pragma.

	 Left undeclared: every SPIR-V id, which is an integer; the next id a module will hand out;
	 its addressing and memory models, its capabilities, its extensions, its extended instruction
	 sets, its entry points and its execution modes, which are symbols, integers and arrays of
	 them; the opcode, the result type, the result id and the operands of an instruction; the
	 storage class of a variable; and what an annotation says, which is a decoration number and
	 its literals."

	^ #(
		   #( #SpvBuilder #module #one #SpvModule )
		   #( #SpvBuilder #currentBlock #one #SpvBlock )
		   #( #SpvModule #typeRegistry #one #SpvTypeRegistry )
		   #( #SpvModule #constantPool #one #SpvConstantPool )
		   #( #SpvModule #globalVariables #many #SpvGlobalVariable )
		   #( #SpvModule #functions #many #SpvFunction )
		   #( #SpvModule #decorations #many #SpvAnnotation )
		   #( #SpvTypeRegistry #module #one #SpvModule )
		   #( #SpvTypeRegistry #types #many #SpvType )
		   #( #SpvConstantPool #module #one #SpvModule )
		   #( #SpvConstantPool #constants #many #SpvInstruction )
		   #( #SpvFunction #module #one #SpvModule )
		   #( #SpvFunction #returnType #one #SpvType )
		   #( #SpvFunction #functionType #one #SpvFunctionType )
		   #( #SpvFunction #parameters #many #SpvInstruction )
		   #( #SpvFunction #blocks #many #SpvBlock )
		   #( #SpvBlock #function #one #SpvFunction )
		   #( #SpvBlock #instructions #many #SpvInstruction )
		   #( #SpvBlock #terminator #one #SpvInstruction )
		   #( #SpvGlobalVariable #type #one #SpvPointerType ) )
]

{ #category : 'running' }
PVSpirvArchitectureTest >> assertDeclarationsAre: aTable [
	"Compare the declarations ArchDoc reads back against the rows of aTable, class by class and
	 in both directions: a holding nobody declared fails here, and so does a declaration whose
	 row is gone."

	(aTable collect: [ :each | each first ]) asSet asSortedCollection do: [ :className |
		self
			assert: (self declarationRowsOf: className) asArray
			equals: ((aTable select: [ :each | each first = className ]) asSortedCollection: [
					 :one :other | one second <= other second ]) asArray ]
]

{ #category : 'running' }
PVSpirvArchitectureTest >> checker [
	"The reading of PharoVulkan-SPIRV that every gate of this class asks, built by the example a
	 reader clicks in the browser, so the test and the reader read the same thing."

	^ PVDocumentationExamples checkerOfTheSpirvPackage
]

{ #category : 'running' }
PVSpirvArchitectureTest >> declarationRowsOf: aClassName [
	"The declarations of one class as rows of the shape the tables below use, read from ArchDoc
	 rather than from the source, so a pragma and a class-side table row read the same."

	^ ((ArchDocRelation instanceDeclarationsOf: (Smalltalk at: aClassName))
		   collect: [ :each |
			   | multiplicity |
			   multiplicity := each isToMany
				                   ifTrue: [ each isCache
						                   ifTrue: [ #cacheMany ]
						                   ifFalse: [ #many ] ]
				                   ifFalse: [ each isCache
						                   ifTrue: [ #cacheOne ]
						                   ifFalse: [ #one ] ].
			   {
				   aClassName.
				   each role.
				   multiplicity.
				   each targetName } ]) asSortedCollection: [ :one :other |
		  one second <= other second ]
]

{ #category : 'running' }
PVSpirvArchitectureTest >> oppositeOf: aRole in: aClassName [
	"The role the declaration of aRole names on the other side, or nil when it names none."

	^ ((ArchDocRelation instanceDeclarationsOf: (Smalltalk at: aClassName)) detect: [ :each |
		   each role = aRole ]) oppositeRole
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testEveryDeclarationOfTheSpirvPackageNamesAClassThisImageHolds [
	"A declaration naming a class nothing answers is a misspelling or a package left unloaded,
	 and either way the diagram draws an edge to nothing. The count of declarations is asserted
	 too: an empty reading would pass this gate while saying nothing."

	| checker |
	checker := self checker.
	self deny: (ArchDocModel onPackageNamed: 'PharoVulkan-SPIRV') relations isEmpty.
	self
		assert: (checker unresolvedRelations collect: [ :each | each explanation ]) asArray
		equals: #(  )
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testEveryDeclaredOppositeOfTheSpirvPackageIsReciprocal [
	"Four pairs state each other: a module and its functions, a function and its blocks, a
	 module and the two tables that intern its types and its constants. Stating the opposite on
	 both sides is this project's convention rather than ArchDoc's rule — the checker asks only
	 whether the target declares a relation of the named role pointing back — so the inventory
	 below is what holds it, and the checker's own answer is asserted as well.

	 A back pointer declared on one side alone would draw two arrows where there is one
	 relationship, which is the reading this gate protects."

	| checker |
	checker := self checker.
	self assert: (self oppositeOf: #functions in: #SpvModule) equals: #module.
	self assert: (self oppositeOf: #module in: #SpvFunction) equals: #functions.
	self assert: (self oppositeOf: #blocks in: #SpvFunction) equals: #function.
	self assert: (self oppositeOf: #function in: #SpvBlock) equals: #blocks.
	self assert: (self oppositeOf: #typeRegistry in: #SpvModule) equals: #module.
	self assert: (self oppositeOf: #module in: #SpvTypeRegistry) equals: #typeRegistry.
	self assert: (self oppositeOf: #constantPool in: #SpvModule) equals: #module.
	self assert: (self oppositeOf: #module in: #SpvConstantPool) equals: #constantPool.
	self
		assert: (checker missingOpposites collect: [ :each | each explanation ]) asArray
		equals: #(  )
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testTheModuleBeingBuiltDeclaresWhatItHolds [
	"The twenty declarations of the Builder tag, read back from ArchDoc and compared with the
	 table that states them. A holding added to one of these classes without a row fails here,
	 and so does a row whose pragma is gone."

	self assertDeclarationsAre: self class builderDeclarations
]
