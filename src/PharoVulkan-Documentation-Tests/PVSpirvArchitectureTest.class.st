Class {
	#name : 'PVSpirvArchitectureTest',
	#superclass : 'TestCase',
	#category : 'PharoVulkan-Documentation-Tests',
	#package : 'PharoVulkan-Documentation-Tests'
}

{ #category : 'declaring' }
PVSpirvArchitectureTest class >> allDeclarationTables [
	"Every declaration table of the SPIR-V builder, one per package tag that declares anything.
	 The Constants, Exceptions and Validator tags declare nothing, and their classes are named in
	 classesThatDeclareNothing instead."

	^ {
		  self builderDeclarations.
		  self typeDeclarations.
		  self emitterDeclarations }
]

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

{ #category : 'declaring' }
PVSpirvArchitectureTest class >> classesThatDeclareNothing [
	"The classes of PharoVulkan-SPIRV that hold no object of this project, and so declare no
	 relation. Naming them is what keeps the gate honest: without this list a forgotten
	 declaration and a deliberate absence read the same.

	 The twelve constant classes -- GlslStd450, SpvBuiltIn, SpvDecoration, SpvExecutionMode,
	 SpvExecutionModel, SpvGroupOperation, SpvLoopControl, SpvMemorySemantics, SpvOpcode,
	 SpvScope, SpvSelectionControl and SpvStorageClass -- hold no state at all: each is a class
	 of class-side constants, the numbers the SPIR-V specification fixes.

	 SpvInstruction holds an opcode, a result type, a result id and operands, which are integers
	 by the time an instruction exists. SpvAnnotation and its two subclasses hold the id they
	 decorate, the decoration and its literals, which are integers too. SpvBoolType, SpvVoidType,
	 SpvFloatType, SpvIntType and SpvCooperativeMatrixShape are types and a shape described by
	 nothing but numbers. SpvValidationError holds the output of the external binary, a string,
	 and SpvValidator and PVTypeError hold nothing at all."

	^ #( #GlslStd450 #SpvBuiltIn #SpvDecoration #SpvExecutionMode #SpvExecutionModel
	     #SpvGroupOperation #SpvLoopControl #SpvMemorySemantics #SpvOpcode #SpvScope
	     #SpvSelectionControl #SpvStorageClass #SpvInstruction #SpvAnnotation #SpvDecorate
	     #SpvMemberDecorate #SpvBoolType #SpvVoidType #SpvFloatType #SpvIntType
	     #SpvCooperativeMatrixShape #SpvValidationError #SpvValidator #PVTypeError )
]

{ #category : 'declaring' }
PVSpirvArchitectureTest class >> emitterDeclarations [
	"What the two classes that turn a module into words hold, one row per declaration: the class,
	 the role, the multiplicity and the target.

	 Both hold the module and nothing else of this project. The emitter exposes it, because it is
	 the front door a caller builds around a module; the serializer does not, because a caller
	 asks it for words, so its row is declared in a class-side archRelations table.

	 Left undeclared: the stream of words, which is integers and is the output of the package
	 rather than an object of it."

	^ #(
		   #( #SpvModuleEmitter #module #one #SpvModule )
		   #( #SpvSerializer #module #one #SpvModule ) )
]

{ #category : 'declaring' }
PVSpirvArchitectureTest class >> typeDeclarations [
	"What the types SPIR-V has hold, one row per declaration: the class, the role, the
	 multiplicity and the target.

	 A type knows the module it was interned in, declared once on SpvType and inherited by the
	 thirteen kinds below it; ArchDoc reads a class's own methods, so the arrow is drawn from
	 SpvType and not from each kind.

	 A composite names what it is composed of: an array and a runtime array their element, a
	 vector and a cooperative matrix their component, a matrix its column vector, a struct its
	 members in order, a pointer what it points at, a signature its return type and its
	 parameter types. Four of those slots expose no accessor and are declared in a class-side
	 archRelations table.

	 Left undeclared: the id of a type, which is an integer; the width and the signedness of a
	 scalar; the length of an array and the count of a vector, which are integers, though an
	 array length is emitted as the id of a constant; the column count of a matrix; the storage
	 class of a pointer; and the extent, the scope and the use of a cooperative matrix shape.
	 SpvBoolType, SpvVoidType, SpvFloatType, SpvIntType and SpvCooperativeMatrixShape therefore
	 declare nothing of their own."

	^ #(
		   #( #SpvType #module #one #SpvModule )
		   #( #SpvArrayType #elementType #one #SpvType )
		   #( #SpvRuntimeArrayType #elementType #one #SpvType )
		   #( #SpvVectorType #componentType #one #SpvType )
		   #( #SpvMatrixType #columnType #one #SpvVectorType )
		   #( #SpvStructType #memberTypes #many #SpvType )
		   #( #SpvPointerType #baseType #one #SpvType )
		   #( #SpvFunctionType #returnType #one #SpvType )
		   #( #SpvFunctionType #paramTypes #many #SpvType )
		   #( #SpvCooperativeMatrixType #componentType #one #SpvType )
		   #( #SpvCooperativeMatrixType #shape #one #SpvCooperativeMatrixShape ) )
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

{ #category : 'running' }
PVSpirvArchitectureTest >> presenterOf: aSelector on: anObject [
	"Build one view the way the inspector builds it, through a context that carries the builder.

	 A copy of the same helper in PVCompilerArchitectureTest, which is a copy of ArchDoc's own, in
	 its test package: a load of the documentation group fetches ArchDoc-Core and ArchDoc-Roassal
	 and no suite. Only Pharo's own classes are named here."

	| context |
	context := StInspectionContext new
		           inspectedObject: anObject;
		           methodSelector: aSelector;
		           yourself.
	^ context newInspectionPresenterOnApplication: SpApplication new
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testEveryClassOfTheSpirvPackageIsEitherDeclaredOrNamedAsHoldingNothing [
	"The gate that makes the tables complete. A class added to the package lands in neither the
	 declaration tables nor the list of classes that hold nothing, and fails here: the choice to
	 declare it or to say why it declares nothing is then made on purpose rather than by
	 omission. The manifest is not a class of the builder."

	| declared named classes |
	declared := (self class allDeclarationTables flatCollect: [ :table |
		             table collect: [ :row | row first ] ]) asSet.
	named := self class classesThatDeclareNothing asSet.
	classes := ((Smalltalk packageOrganizer packageNamed: 'PharoVulkan-SPIRV') definedClasses
		            reject: [ :each | each isManifest ]) collect: [ :each | each name asSymbol ].
	self
		assert:
		(classes reject: [ :each |
			 (declared includes: each) or: [ named includes: each ] ]) asSortedCollection asArray
		equals: #(  )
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
PVSpirvArchitectureTest >> testEveryDeclarationOfTheSpirvPackageResolvesAndAgreesWithItsSamples [
	"The aggregate gate, over every kind of fault the checker can report at once: a target class
	 that is gone, an opposite only one side states, a sample or a class holding something other
	 than what it declares, an edge into a forbidden package, an entry point naming nothing, an
	 example that raises, and what a map claiming this package says about its own coverage.

	 No finding is expected here, where the compile route expects one: the map of this package
	 maps every class it claims, the constant classes included.

	 The eight kinds are added up and compared with the aggregate, so a kind ArchDoc adds later
	 is covered by a test of its own here or this gate fails. The checker is the one the example
	 answers, so a reader clicking that example in the browser reads exactly what this gates."

	| checker byKind |
	checker := self checker.
	self assert: checker sampleInstances isNotEmpty.
	byKind := #( #unresolvedRelations #missingOpposites #sampleInstanceViolations
	             #classSideViolations #forbiddenDependencies #unknownEntryPoints
	             #brokenExamples #componentFindings ) inject: 0 into: [ :sum :each |
		          sum + (checker perform: each) size ].
	self assert: byKind equals: checker findings size.
	self
		assert: (checker findings collect: [ :finding | finding explanation ]) asArray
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
PVSpirvArchitectureTest >> testEveryDocumentationObjectOfTheSpirvBuilderHasAnExampleThatAnswersIt [
	"One click per documentation object a reader of this package opens. Six examples, each
	 answering an object of a different class: the package itself, its declarations, a reading of
	 them, the map of the builder, one part of that map, and the graph the map draws.

	 The project model has no example of its own here. It is the project PharoVulkan, not a
	 reading of this package, and declaredProjectOfTheCompilerPackage already answers it.

	 The classes are asserted by name, so an example quietly answering something else -- a nil
	 from a package no project claims, say -- fails here rather than in a reader's inspector."

	| answers |
	answers := #( #packageOfTheSpirvBuilder #declarationsOfTheSpirvBuilder
	              #checkerOfTheSpirvPackage #builderMapOfTheSpirvPackage
	              #componentOfTheTypesSpirvHas #graphOfTheSpirvBuilderInParts ) collect: [
		           :each | (PVDocumentationExamples perform: each) class name ].
	self
		assert: answers asArray
		equals: #( #Package #ArchDocModel #ArchDocChecker #PVSpirvBuilderMap #ArchDocComponent
		           #ArchDocGraph )
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testEveryEntryPointOfTheSpirvPackageNamesAClassOfIt [
	"An entry point is a promise to a reader -- start here -- so one naming no class of the
	 package points at nothing. The checker answers the same question the manifest was written
	 for, and the three declared names are asserted so a manifest gone silent fails here too."

	| checker |
	checker := self checker.
	self
		assert: (ArchDocModel onPackageNamed: 'PharoVulkan-SPIRV') entryPointNames asArray
		equals: #( #SpvModule #SpvInstruction #SpvSerializer ).
	self
		assert: (checker unknownEntryPoints collect: [ :each | each explanation ]) asArray
		equals: #(  )
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testEveryExampleTheReadingRunsCanRun [
	"An example is the only way this library reaches a live object, so one that raises is a hole
	 in the reading rather than a detail of the examples package. Seven examples are run over the
	 three holders the checker names, and seven objects come back, which is what makes the sample
	 half of every other gate real."

	| checker |
	checker := self checker.
	self
		assert: (checker brokenExamples collect: [ :each | each explanation ]) asArray
		equals: #(  ).
	self assert: checker sampleInstances size equals: 7
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testNoClassOfTheSpirvPackageDeclaresStateOfItsOwnClassObject [
	"The gate on class-object state, and what it is quiet about today. No class of the package
	 declares archClassRelations. Seven classes do answer a class-side archRelations table --
	 SpvTypeRegistry, SpvConstantPool, SpvSerializer, SpvFunctionType, SpvStructType,
	 SpvPointerType and SpvMatrixType -- but that table declares the state of an instance that
	 exposes no accessor, not state of the class object, which is why the set below is empty.

	 So the violation set is empty because there is nothing to check, which is said here out loud
	 rather than read as a clean bill: the day a class of this package caches something of its
	 own, this gate starts biting without being rewritten."

	| checker declaring |
	checker := self checker.
	declaring := (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-SPIRV') definedClasses
		             select: [ :each | (ArchDocRelation declaredBy: each class) isNotEmpty ].
	self assert: (declaring collect: [ :each | each name ]) asArray equals: #(  ).
	self
		assert: (checker classSideViolations collect: [ :each | each explanation ]) asArray
		equals: #(  )
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testTheBuilderMapClaimsTheSpirvPackageAndMapsEveryClassOfIt [
	"The altitude above the forty-two classes of the package: the package it claims, its seven
	 parts, and that every class of the package is in exactly one of them. Nothing is left
	 unmapped here, unlike the compile route, which leaves the external validator out on purpose.

	 Every name a part holds is asserted to be a class the image answers, so a part naming a
	 class that was renamed draws a box with nothing behind it and fails here."

	| map |
	map := PVDocumentationExamples builderMapOfTheSpirvPackage.
	self
		assert: (map packages collect: [ :each | each name ]) asArray
		equals: #( 'PharoVulkan-SPIRV' ).
	self
		assert: (map components collect: [ :each | each name ]) asArray
		equals: #( 'The module being built' 'What a word is decorated with'
		           'The types SPIR-V has' 'Kept once, found by shape' 'The words that leave'
		           'The numbers the spec fixes' 'What goes wrong' ).
	self assert: map claimedClasses size equals: 42.
	self assert: map unmappedClasses asArray equals: #(  ).
	self assert: map ambiguousClasses asArray equals: #(  ).
	self assert: map unknownClassNames asArray equals: #(  )
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testTheClassesThatHoldNoObjectOfThisProjectDeclareNothing [
	"A deliberate absence and a forgotten declaration read the same in a diagram, so the classes
	 that declare nothing are named on my class side, with the reason, and asserted to declare
	 nothing. Every class of the package is then either in a declaration table or in that list,
	 which the next test checks."

	self class classesThatDeclareNothing do: [ :className |
		self assert: (self declarationRowsOf: className) asArray equals: #(  ) ]
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testTheCoverageViewOfTheBuilderMapCountsFortyTwoClassesWithNoneUnmapped [
	"What a reader of the altitude sees: the package defines forty-three classes, the manifest
	 describes the package rather than belongs to it, and every one of the forty-two left is in a
	 part. The numbers are read off the view, so a class added to the package without a part
	 moves the count here."

	| map rows |
	map := PVDocumentationExamples builderMapOfTheSpirvPackage.
	rows := (self presenterOf: #inspectionCoverage: on: map) items.
	self
		assert: (rows collect: [ :each | each first -> each second ]) asArray
		equals: { 'claimed' -> 42. 'mapped' -> 42. 'unmapped' -> 0. 'ambiguous' -> 0.
			 'not loaded' -> 0 }.
	self
		assert:
		((self presenterOf: #inspectionComponents: on: map) items collect: [ :each |
			 each name ]) first
		equals: 'The module being built'
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testTheExampleAnswersTheBuilderMapOfTheSpirvPackage [
	"The example is the one click that opens the altitude from the browser. It reaches the map
	 through the package, so PharoVulkan-Examples names no class of the documentation package and
	 keeps loading in an image where the documentation library is absent."

	| map |
	map := PVDocumentationExamples builderMapOfTheSpirvPackage.
	self assert: map class equals: PVSpirvBuilderMap.
	self
		assert: (map components collect: [ :each | each name ]) first
		equals: 'The module being built'
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testTheModuleBeingBuiltDeclaresWhatItHolds [
	"The twenty declarations of the Builder tag, read back from ArchDoc and compared with the
	 table that states them. A holding added to one of these classes without a row fails here,
	 and so does a row whose pragma is gone."

	self assertDeclarationsAre: self class builderDeclarations
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testThePartAndTheGraphTheExamplesAnswerSayWhatTheMapDeclares [
	"The two objects below the map read the map rather than restating it: the part holds the
	 fourteen classes its row names, in the order of the row, and the graph holds one node per
	 part with the arrows between the parts lifted from the arrows between their classes.
	 Fourteen lifted edges over seven nodes, where the classes have thirty-three declarations
	 between them."

	| component graph |
	component := PVDocumentationExamples componentOfTheTypesSpirvHas.
	graph := PVDocumentationExamples graphOfTheSpirvBuilderInParts.
	self assert: component name equals: 'The types SPIR-V has'.
	self
		assert: component classNames asArray
		equals: #( #SpvType #SpvVoidType #SpvBoolType #SpvIntType #SpvFloatType #SpvVectorType
		           #SpvMatrixType #SpvArrayType #SpvRuntimeArrayType #SpvStructType
		           #SpvPointerType #SpvFunctionType #SpvCooperativeMatrixType
		           #SpvCooperativeMatrixShape ).
	self assert: component unknownClassNames asArray equals: #(  ).
	self
		assert: (graph nodes collect: [ :each | each name ]) asArray
		equals: #( 'The module being built' 'What a word is decorated with'
		           'The types SPIR-V has' 'Kept once, found by shape' 'The words that leave'
		           'The numbers the spec fixes' 'What goes wrong' ).
	self assert: graph edges size equals: 14
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testTheSampleInstancesOfTheSpirvPackageHoldWhatTheirClassesDeclare [
	"The half of the reading that reaches live objects: an example is built, and every structural
	 holding its class declares is read off it. A cache nobody has built yet reads as absent and
	 is no violation; a structural holding that is nil, empty or holds the wrong kind of object
	 is one.

	 The samples are named, and five of the seven have declarations to check -- a shape and a
	 member decoration hold nothing but numbers -- so neither an empty example class nor a
	 package of undeclared classes can pass this gate in silence."

	| checker declaring |
	checker := self checker.
	self
		assert:
		((checker sampleInstances collect: [ :each | each class name ]) asSortedCollection
			 collect: [ :each | each asString ]) asArray
		equals: #( 'SpvBuilder' 'SpvBuilder' 'SpvCooperativeMatrixShape'
		           'SpvCooperativeMatrixType' 'SpvMemberDecorate' 'SpvModule' 'SpvSerializer' ).
	declaring := checker sampleInstances select: [ :each |
		             (ArchDocRelation declaredBy: each class) isNotEmpty ].
	self assert: declaring size equals: 5.
	self
		assert: (checker sampleInstanceViolations collect: [ :each | each explanation ]) asArray
		equals: #(  )
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testTheSpirvPackageSaysWhereAReaderStarts [
	"A diagram of forty-two boxes says what exists, not what to read first, and the formula that
	 orders them knows nothing of intention. So the manifest declares the three classes a
	 newcomer reads, in the order to read them: the module everything is added to, the
	 instruction that every addition becomes, and the serializer that turns the module into words.

	 SpvBuilder is deliberately not among them. It is the convenience a caller uses, and a reader
	 who has met the module and the instruction reads it without help.

	 Every name declared is a class of the package, and the Where to start view puts the three at
	 the head of its table and marks them declared, so a reader tells a row the author chose from
	 a row the score chose."

	| model order rows |
	model := ArchDocModel onPackageNamed: 'PharoVulkan-SPIRV'.
	self
		assert: model entryPointNames asArray
		equals: #( #SpvModule #SpvInstruction #SpvSerializer ).
	self
		assert: (model entryPointClasses collect: [ :each | each name ]) asArray
		equals: #( 'SpvModule' 'SpvInstruction' 'SpvSerializer' ).
	order := ArchDocReadingOrder on: model graph.
	rows := order nodesInOrder first: 3.
	self
		assert: (rows collect: [ :each | each name ]) asArray
		equals: #( 'SpvModule' 'SpvInstruction' 'SpvSerializer' ).
	self assert: (rows allSatisfy: [ :each | order isDeclared: each ])
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testTheTypesSpirvHasDeclareWhatTheyHold [
	"The eleven declarations of the Types tag, read back from ArchDoc and compared with the
	 table that states them. A composite type that stops naming what it is composed of fails
	 here."

	self assertDeclarationsAre: self class typeDeclarations
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testTheViewsOfEveryDocumentationObjectOfTheSpirvBuilderBuild [
	"A documentation object a reader cannot open is no documentation. Every tab of every one of
	 the six examples is built here through the same context the inspector uses, so a view that
	 raises -- on an empty collection, on a nil, on a column block that runs per drawn row --
	 fails here and not in front of a reader.

	 Forty-six tabs over six objects, the Roassal diagrams among them. The count is asserted so
	 that an example answering an object with no tabs at all cannot pass this gate."

	| built |
	built := 0.
	#( #packageOfTheSpirvBuilder #declarationsOfTheSpirvBuilder #checkerOfTheSpirvPackage
	   #builderMapOfTheSpirvPackage #componentOfTheTypesSpirvHas
	   #graphOfTheSpirvBuilderInParts ) do: [ :each |
		| subject |
		subject := PVDocumentationExamples perform: each.
		(subject class allSelectors select: [ :selector |
			 (selector beginsWith: 'inspection') and: [ selector last = $: ] ]) do: [ :selector |
			| presenter |
			presenter := [ self presenterOf: selector on: subject ]
				             on: Error
				             do: [ :error |
					             self
						             fail: each , ' ' , selector , ' raised '
							             , error messageText asString ].
			self assert: presenter isNotNil.
			built := built + 1 ] ].
	self assert: built equals: 46
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testTheWhereToStartViewOfTheSpirvPackageHeadsItsTableWithTheDeclaredThree [
	"What a reader of the package sees in the Where to start tab: the three declared classes
	 first, in the order declared, each marked declared in the Start column, and the fourth row
	 chosen by the score and marked with nothing. The rows are read off the view, so the tab a
	 reader opens is the one this test gates."

	| presenter rows start |
	presenter := self
		             presenterOf: #inspectionWhereToStart:
		             on: (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-SPIRV').
	rows := presenter items.
	start := presenter columns third evaluation.
	self
		assert: ((rows first: 3) collect: [ :each | each name ]) asArray
		equals: #( 'SpvModule' 'SpvInstruction' 'SpvSerializer' ).
	self
		assert: ((rows first: 3) collect: [ :each | start value: each ]) asArray
		equals: #( 'declared' 'declared' 'declared' ).
	self assert: (start value: (rows at: 4)) equals: ''
]

{ #category : 'tests' }
PVSpirvArchitectureTest >> testTheWordsThatLeaveDeclareWhatTheyHold [
	"The two declarations of the Emitter tag, read back from ArchDoc and compared with the table
	 that states them."

	self assertDeclarationsAre: self class emitterDeclarations
]
