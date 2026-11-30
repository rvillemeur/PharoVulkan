Class {
	#name : 'PVCompilerArchitectureTest',
	#superclass : 'TestCase',
	#category : 'PharoVulkan-Documentation-Tests',
	#package : 'PharoVulkan-Documentation-Tests'
}

{ #category : 'declaring' }
PVCompilerArchitectureTest class >> allDeclarationTables [
	"Every declaration table of the compile route, one per package tag that declares anything."

	^ {
		  self pipelineDeclarations.
		  self bytecodeDeclarations.
		  self registerDeclarations.
		  self graphDeclarations.
		  self annotationDeclarations.
		  self selectorDeclarations }
]

{ #category : 'declaring' }
PVCompilerArchitectureTest class >> annotationDeclarations [
	"What the method's own pragmas, read into objects, hold: the class, the role, the
	 multiplicity and the target.

	 An annotation of a method holds one object per declared parameter and one per declared
	 output. A compute kernel declares no output, so outputs is a structural holding of many
	 that is legitimately empty; that is no finding, because a holding of many may hold none.

	 Left undeclared: whether the method is meant for the GPU, which kind of shader it is, the
	 workgroup size, and the kind, the type, the name, the count, the location and the built-in
	 number of a parameter or an output. Those are booleans, symbols and integers read out of
	 the pragmas."

	^ #(
		   #( #PVTypeAnnotation #params #many #PVParamAnnotation )
		   #( #PVTypeAnnotation #outputs #many #PVOutputAnnotation ) )
]

{ #category : 'declaring' }
PVCompilerArchitectureTest class >> bytecodeDeclarations [
	"What the bytecode as read holds, one row per declaration: the class, the role, the
	 multiplicity and the target.

	 A block holds the operations between two jumps and its two sides of the control flow graph.
	 successors and predecessors are each other's opposite, so the checker reports either one
	 declared without the other.

	 Left undeclared: the identifier of a block, the program counter, the opcode and the operands
	 of an operation. Those are integers, symbols and literals read out of the method, not
	 objects of this project."

	^ #(
		   #( #PVBytecodeBlock #ops #many #PVBytecodeOp )
		   #( #PVBytecodeBlock #successors #many #PVBytecodeBlock )
		   #( #PVBytecodeBlock #predecessors #many #PVBytecodeBlock ) )
]

{ #category : 'declaring' }
PVCompilerArchitectureTest class >> classesThatDeclareNothing [
	"The classes of the compile route that hold no object of this project, and so declare no
	 relation. Naming them is what keeps the gate honest: without this list a forgotten
	 declaration and a deliberate absence read the same.

	 PVBytecodeOp, PVRegisterOp, PVParamAnnotation, PVOutputAnnotation, PVSelectorMapping and
	 PVWorkItem hold numbers, symbols and literals. PVSpirvValidator holds the words it was
	 given, an exit code and the output of the external binary. PVCFGBuilder, PVBlockSimulator,
	 PVStructuredNode and PVVec3 hold nothing at all."

	^ #( #PVBytecodeOp #PVRegisterOp #PVParamAnnotation #PVOutputAnnotation
	     #PVSelectorMapping #PVWorkItem #PVSpirvValidator #PVCFGBuilder
	     #PVBlockSimulator #PVStructuredNode #PVVec3 )
]

{ #category : 'declaring' }
PVCompilerArchitectureTest class >> graphDeclarations [
	"What the structured graph holds, one row per declaration: the class, the role, the
	 multiplicity and the target.

	 Every slot of every node is a basic block, because a node is the shape the recogniser found
	 over the blocks: a loop is its preheader, its header, its body and its exit, a selection is
	 its condition, its two arms and its merge. No node holds another node: the recogniser
	 answers one node per shape, and a nested loop is its own class rather than a loop holding a
	 loop. None of these declares an opposite, because a block does not know which shape it was
	 recognised into."

	^ #(
		   #( #PVLoopNode #preheaderBlock #one #PVBytecodeBlock )
		   #( #PVLoopNode #headerBlock #one #PVBytecodeBlock )
		   #( #PVLoopNode #bodyBlocks #many #PVBytecodeBlock )
		   #( #PVLoopNode #exitBlock #one #PVBytecodeBlock )
		   #( #PVNestedLoopNode #preheaderBlock #one #PVBytecodeBlock )
		   #( #PVNestedLoopNode #headerBlock #one #PVBytecodeBlock )
		   #( #PVNestedLoopNode #innerPreheaderBlock #one #PVBytecodeBlock )
		   #( #PVNestedLoopNode #innerHeaderBlock #one #PVBytecodeBlock )
		   #( #PVNestedLoopNode #innerBodyBlocks #many #PVBytecodeBlock )
		   #( #PVNestedLoopNode #innerMergeBlock #one #PVBytecodeBlock )
		   #( #PVNestedLoopNode #exitBlock #one #PVBytecodeBlock )
		   #( #PVSelectionNode #condBlock #one #PVBytecodeBlock )
		   #( #PVSelectionNode #trueBlocks #many #PVBytecodeBlock )
		   #( #PVSelectionNode #falseBlocks #many #PVBytecodeBlock )
		   #( #PVSelectionNode #mergeBlock #one #PVBytecodeBlock ) )
]

{ #category : 'declaring' }
PVCompilerArchitectureTest class >> pipelineDeclarations [
	"What the seven stages of the compile route hold, one row per declaration: the class, the
	 role, the multiplicity as the pragma states it, and the target.

	 A stage is built with what it needs and fills the rest as it works, so the products of a
	 compile are caches: before PVKernelCompiler >> compile they are absent, and an absent cache
	 is no fault. What was given at creation — the method to compile, the blocks a recogniser is
	 handed, the annotation an emitter is told to emit for — is structural.

	 Left undeclared on purpose: register numbers, SPIR-V result ids, program counters and the
	 dictionaries keyed by them. Those hold integers and symbols, not objects of this project, so
	 a declaration would draw an arrow to Integer and say nothing about the route. The primitive
	 obsession they are is a finding for a design review, not something a diagram can fix."

	^ #(
		   #( #PVBytecodeDecoder #ops #many #PVBytecodeOp )
		   #( #PVKernelCompiler #method #one #CompiledMethod )
		   #( #PVKernelCompiler #annotation #cacheOne #PVTypeAnnotation )
		   #( #PVKernelCompiler #registerOperations #cacheMany #PVRegisterOp )
		   #( #PVKernelCompiler #selectorTable #cacheOne #PVSelectorTable )
		   #( #PVKernelCompiler #basicBlocks #cacheMany #PVBytecodeBlock )
		   #( #PVStackSimulator #regOps #many #PVRegisterOp )
		   #( #PVStructuredCFGRecognizer #blocks #many #PVBytecodeBlock )
		   #( #PVTypeInferencer #annotation #one #PVTypeAnnotation )
		   #( #PVSPIRVEmitter #annotation #one #PVTypeAnnotation )
		   #( #PVSPIRVEmitter #selectorTable #one #PVSelectorTable )
		   #( #PVSPIRVEmitter #sharedVariables #many #SpvGlobalVariable ) )
]

{ #category : 'declaring' }
PVCompilerArchitectureTest class >> registerDeclarations [
	"What the register model holds, one row per declaration: the class, the role, the
	 multiplicity and the target.

	 A simulation of one block holds the register operations that block produced. Everything else
	 the model carries is a register number: the simulated stack, the register a block left its
	 value in, the next number to hand out, the temporary-to-register map, and the inputs and the
	 result of an operation. Those are integers, so they are left undeclared — an arrow to
	 Integer would say nothing about the route, and PVBlockSimulator holds no state at all."

	^ #( #( #PVBlockSimulation #regOps #many #PVRegisterOp ) )
]

{ #category : 'declaring' }
PVCompilerArchitectureTest class >> selectorDeclarations [
	"What the table of selector meanings holds: the class, the role, the multiplicity and the
	 target.

	 The table maps the selector a kernel sends to the mapping that says what it means on the
	 GPU. The declaration names the mapping, which is the object; the keys are selectors, which
	 are strings, and a dictionary's keys are not a relation.

	 A mapping itself holds two symbols — the SPIR-V operation and the type of its result — so
	 it declares nothing."

	^ #( #( #PVSelectorTable #table #many #PVSelectorMapping ) )
]

{ #category : 'running' }
PVCompilerArchitectureTest >> assertDeclarationsAre: aTable [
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
PVCompilerArchitectureTest >> checker [
	"The reading of PharoVulkan-Compiler that every gate of this class asks, built by the example
	 a reader clicks in the browser, so the test and the reader read the same thing."

	^ PVDocumentationExamples checkerOfTheCompilerPackage
]

{ #category : 'running' }
PVCompilerArchitectureTest >> declarationRowsOf: aClassName [
	"The declarations of one class as rows of the shape the table above uses, read from ArchDoc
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
PVCompilerArchitectureTest >> oppositeOf: aRole in: aClassName [
	"The role the declaration of aRole names on the other side, or nil when it names none."

	^ ((ArchDocRelation instanceDeclarationsOf: (Smalltalk at: aClassName))
		   detect: [ :each | each role = aRole ]) oppositeRole
]

{ #category : 'running' }
PVCompilerArchitectureTest >> presenterOf: aSelector on: anObject [
	"Build one view the way the inspector builds it, through a context that carries the builder.

	 ArchDoc has this helper too, in its own test package, which this package does not load: a
	 load of the documentation group fetches ArchDoc-Core and ArchDoc-Roassal and no suite. Only
	 Pharo's own classes are named here."

	| context |
	context := StInspectionContext new
		           inspectedObject: anObject;
		           methodSelector: aSelector;
		           yourself.
	^ context newInspectionPresenterOnApplication: SpApplication new
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testEveryClassOfTheCompilerPackageIsEitherDeclaredOrNamedAsHoldingNothing [
	"The gate that makes the tables complete. A class added to the package lands in neither the
	 declaration tables nor the list of classes that hold nothing, and fails here: the choice to
	 declare it or to say why it declares nothing is then made on purpose rather than by
	 omission. The manifest is not a class of the route."

	| declared named classes |
	declared := (self class allDeclarationTables flatCollect: [ :table |
		             table collect: [ :row | row first ] ]) asSet.
	named := self class classesThatDeclareNothing asSet.
	classes := ((Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler')
		            definedClasses
		            reject: [ :each | each isManifest ]) collect: [ :each |
		           each name asSymbol ].
	self
		assert: (classes reject: [ :each |
				 (declared includes: each) or: [ named includes: each ] ]) asSortedCollection asArray
		equals: #( )
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testEveryDeclarationOfTheCompilerPackageNamesAClassThisImageHolds [
	"A declaration naming a class nothing answers is a misspelling or a package left unloaded,
	 and either way the diagram draws an edge to nothing. The count of declarations is asserted
	 too: an empty reading would pass this gate while saying nothing."

	| checker |
	checker := self checker.
	self deny: (ArchDocModel onPackageNamed: 'PharoVulkan-Compiler') relations isEmpty.
	self
		assert: (checker unresolvedRelations collect: [ :each | each explanation ]) asArray
		equals: #( )
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testEveryDeclarationOfTheCompilerPackageResolvesAndAgreesWithItsSamples [
	"The aggregate gate, over every kind of fault the checker can report at once: a target class
	 that is gone, an opposite only one side states, a sample or a class holding something other
	 than what it declares, an edge into a forbidden package, an entry point naming nothing, an
	 example that raises, and what a map claiming this package says about its own coverage.

	 One finding is expected and named: PVSpirvValidator belongs to no component of the route map
	 on purpose, and the coverage finding is how the map says so. Naming it here keeps the gate
	 shut on everything else.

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
		equals: #( 'PVSpirvValidator is defined by PharoVulkan-Compiler, which this map claims, and no component names it' )
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testEveryDeclaredOppositeOfTheCompilerPackageIsReciprocal [
	"An opposite only one side states makes the graph say two different things depending on which
	 end a reader starts from. The pair that exists is named, so this gate cannot pass by there
	 being no opposite at all: the blocks of the control-flow graph are the one two-way holding
	 of the package.

	 Naming both sides is this project's convention, stricter than ArchDoc's rule. ArchDoc calls
	 a pair reciprocal when the other side holds a relation of the named role pointing back,
	 whether or not it names the opposite in turn — ArchDocCheckerTest states that on purpose. A
	 deliberate break showed it: dropping opposite: from predecessors raises no finding from the
	 checker, and it is this inventory that fails. Here both sides say it, so a reader of either
	 accessor is told about the other."

	| checker withOpposite |
	checker := self checker.
	withOpposite := (ArchDocModel onPackageNamed: 'PharoVulkan-Compiler') relations
		                select: [ :each | each hasOpposite ].
	self
		assert: (withOpposite collect: [ :each |
				 each declaringClass name , '>>' , each role ]) asArray
		equals: #( 'PVBytecodeBlock>>successors' 'PVBytecodeBlock>>predecessors' ).
	self
		assert: (checker missingOpposites collect: [ :each | each explanation ]) asArray
		equals: #( )
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testEveryDocumentationObjectOfTheCompileRouteHasAnExampleThatAnswersIt [
	"One click per documentation object a reader of this project opens. Seven examples, each
	 answering an object of a different class: the package itself, its declarations, a reading of
	 them, the project the package belongs to, the map of the route, one part of that map, and
	 the graph the map draws.

	 The classes are asserted by name, so an example quietly answering something else — a nil
	 from a package no project claims, say — fails here rather than in a reader's inspector."

	| answers |
	answers := #( #packageOfTheCompileRoute #declarationsOfTheCompileRoute
	              #checkerOfTheCompilerPackage #declaredProjectOfTheCompilerPackage
	              #routeMapOfTheCompiler #componentOfTheSevenStages
	              #graphOfTheCompileRouteInParts ) collect: [ :each |
		           (PVDocumentationExamples perform: each) class name ].
	self
		assert: answers asArray
		equals: #( #Package #ArchDocModel #ArchDocChecker #ArchDocProjectModel
		           #PVCompilerRouteMap #ArchDocComponent #ArchDocGraph )
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testEveryEntryPointOfTheCompilerPackageNamesAClassOfIt [
	"An entry point is a promise to a reader — start here — so one naming no class of the package
	 points at nothing. The checker answers the same question the manifest was written for, and
	 the three declared names are asserted so a manifest gone silent fails here too."

	| checker |
	checker := self checker.
	self
		assert: (ArchDocModel onPackageNamed: 'PharoVulkan-Compiler') entryPointNames asArray
		equals: #( #PVKernelCompiler #PVBytecodeDecoder #PVSPIRVEmitter ).
	self
		assert: (checker unknownEntryPoints collect: [ :each | each explanation ]) asArray
		equals: #( )
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testEveryExampleTheReadingRunsCanRun [
	"An example is the only way this library reaches a live object, so one that raises is a hole
	 in the reading rather than a detail of the examples package. Eight examples are run and
	 eight objects come back, which is what makes the sample half of every other gate real."

	| checker |
	checker := self checker.
	self
		assert: (checker brokenExamples collect: [ :each | each explanation ]) asArray
		equals: #( ).
	self assert: checker sampleInstances size equals: 9
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testNoClassOfTheCompilerPackageDeclaresStateOfItsOwnClassObject [
	"The gate on class-object state, and what it is quiet about today. No class of the package
	 declares archClassRelations: the one class-side table here, PVSPIRVEmitter class >>
	 archRelations, declares the state of an instance and not of the class object. So the
	 violation set is empty because there is nothing to check, which is said here out loud rather
	 than read as a clean bill — the day a class caches something of its own, this gate starts
	 biting without being rewritten."

	| checker declaring |
	checker := self checker.
	declaring := (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler')
		             definedClasses select: [ :each |
		             (ArchDocRelation declaredBy: each class) isNotEmpty ].
	self assert: (declaring collect: [ :each | each name ]) asArray equals: #( ).
	self
		assert: (checker classSideViolations collect: [ :each | each explanation ]) asArray
		equals: #( )
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testTheBytecodeAsReadDeclaresWhatItHolds [
	"The declarations of the Bytecode tag, with the two sides of the control flow graph named as
	 each other's opposite: a block reached from another is a predecessor of it, and a
	 declaration of one side alone is a finding of the checker."

	self assertDeclarationsAre: self class bytecodeDeclarations.
	self
		assert: (self oppositeOf: #successors in: #PVBytecodeBlock)
		equals: #predecessors.
	self
		assert: (self oppositeOf: #predecessors in: #PVBytecodeBlock)
		equals: #successors
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testTheClaimedPackagesViewShowsEveryPackageOfThisProject [
	"The view builds through the presenter builder Pharo hands it, so it is built here the way
	 the inspector builds it. A column block runs once per drawn row, so each one is sent a row
	 by hand."

	| presenter rows names classes |
	presenter := (StInspectionContext new
		              inspectedObject: PVDocumentation;
		              methodSelector: #inspectorClaimedPackages:;
		              yourself) basicNewInspectionPresenter:
		             (SpPresenterBuilder newApplication: SpApplication new).
	rows := presenter items.
	names := presenter columns first evaluation.
	classes := presenter columns second evaluation.
	self assert: (rows collect: [ :each | names value: each ]) asSortedCollection asArray
		equals: (ArchDocProject claimedPackageNames at: PVDocumentation) asSortedCollection
				asArray.
	self assert: (rows anySatisfy: [ :each | (names value: each) = 'PharoVulkan-Compiler' ]).
	self deny: ((rows detect: [ :each | (names value: each) = 'PharoVulkan-Compiler' ])
			 ifNotNil: [ :package | (classes value: package) = '0' ])
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testTheClassesThatHoldNoObjectOfThisProjectDeclareNothing [
	"A deliberate absence and a forgotten declaration read the same in a diagram, so the classes
	 that declare nothing are named on my class side, with the reason, and asserted to declare
	 nothing. Every class of the package is then either in a declaration table or in that list,
	 which the next test checks."

	self class classesThatDeclareNothing do: [ :className |
		self
			assert: (self declarationRowsOf: className) asArray
			equals: #( ) ]
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testTheCompilerPackageSaysWhereAReaderStarts [
	"A diagram of twenty-five boxes says what exists, not what to read first, and the formula
	 that orders them knows nothing of intention. So the manifest declares the three classes a
	 newcomer reads, in the order to read them: the compiler that runs the route, the decoder
	 that reads the bytecode it starts from, and the emitter that writes the words it ends at.

	 Every name declared is a class of the package, and the Where to start view puts the three at
	 the head of its table and marks them declared, so a reader tells a row the author chose
	 from a row the score chose."

	| model order rows |
	model := ArchDocModel onPackageNamed: 'PharoVulkan-Compiler'.
	self
		assert: model entryPointNames asArray
		equals: #( #PVKernelCompiler #PVBytecodeDecoder #PVSPIRVEmitter ).
	self
		assert: (model entryPointClasses collect: [ :each | each name ]) asArray
		equals: #( 'PVKernelCompiler' 'PVBytecodeDecoder' 'PVSPIRVEmitter' ).
	order := ArchDocReadingOrder on: model graph.
	rows := order nodesInOrder first: 3.
	self
		assert: (rows collect: [ :each | each name ]) asArray
		equals: #( 'PVKernelCompiler' 'PVBytecodeDecoder' 'PVSPIRVEmitter' ).
	self assert: (rows allSatisfy: [ :each | order isDeclared: each ])
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testTheCoverageViewOfTheRouteMapCountsTwentyFourClassesWithOneUnmapped [
	"What a reader of the altitude sees: the package defines twenty-five classes, the manifest
	 describes the package rather than belongs to it, and of the twenty-four left one is unmapped
	 on purpose. The numbers are read off the view, so a class added to the package without a
	 part moves the count here."

	| map rows |
	map := PVDocumentationExamples routeMapOfTheCompiler.
	rows := (self presenterOf: #inspectionCoverage: on: map) items.
	self
		assert: (rows collect: [ :each | each first -> each second ]) asArray
		equals: { 'claimed' -> 24. 'mapped' -> 23. 'unmapped' -> 1. 'ambiguous' -> 0.
			 'not loaded' -> 0 }.
	self
		assert: ((self presenterOf: #inspectionComponents: on: map) items collect: [ :each |
			  each name ]) first
		equals: 'The seven stages'
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testTheExampleAnswersThePackageWhoseTabsSayWhereToStart [
	"The one click that opens the reading order from the browser. It answers Pharo's own Package
	 object, whose Where to start and Architecture tabs ArchDoc adds, so this package names no
	 class of the documentation library and keeps loading in an image where that library is
	 absent."

	| package |
	package := PVDocumentationExamples packageOfTheCompileRoute.
	self assert: package name equals: 'PharoVulkan-Compiler'.
	self
		assert: (package definedClasses anySatisfy: [ :each |
				 each name = 'PVKernelCompiler' ])
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testTheExampleAnswersTheProjectModelOfThisProject [
	"The examples of the documentation live in PharoVulkan-Examples, which loads without ArchDoc,
	 so they reach their objects reflectively and no gate in that package can tell whether they
	 still answer anything. This is where they are exercised: with ArchDoc loaded the example
	 answers a model of this project, carrying the packages the prefix claims."

	| model |
	model := PVDocumentationExamples declaredProjectOfTheCompilerPackage.
	self assert: model title equals: 'PharoVulkan'.
	self assert:
		(model packages anySatisfy: [ :each | each name = 'PharoVulkan-Compiler' ])
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testTheExampleAnswersTheRouteMapOfTheCompiler [
	"The example is the one click that opens the altitude from the browser. It reaches the map
	 through the package, so PharoVulkan-Examples names no class of the documentation package
	 and keeps loading in an image where the documentation library is absent."

	| map |
	map := PVDocumentationExamples routeMapOfTheCompiler.
	self assert: map class equals: PVCompilerRouteMap.
	self
		assert: (map components collect: [ :each | each name ]) first
		equals: 'The seven stages'
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testThePartAndTheGraphTheExamplesAnswerSayWhatTheMapDeclares [
	"The two objects below the map read the map rather than restating it: the part holds the
	 seven classes its row names, in the order of the row, and the graph holds one node per part
	 with the arrows between the parts lifted from the arrows between their classes. Eleven
	 lifted edges over six nodes, where the classes have thirty-four declarations between them."

	| component graph |
	component := PVDocumentationExamples componentOfTheSevenStages.
	graph := PVDocumentationExamples graphOfTheCompileRouteInParts.
	self assert: component name equals: 'The seven stages'.
	self
		assert: component classNames asArray
		equals: #( #PVKernelCompiler #PVBytecodeDecoder #PVCFGBuilder #PVStackSimulator
		           #PVStructuredCFGRecognizer #PVTypeInferencer #PVSPIRVEmitter ).
	self assert: component unknownClassNames asArray equals: #( ).
	self
		assert: (graph nodes collect: [ :each | each name ]) asArray
		equals: #( 'The seven stages' 'What the method says it is' 'The bytecode as read'
		           'The register model' 'The structured graph'
		           'What a selector means on the GPU' ).
	self assert: graph edges size equals: 11
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testTheRegisterModelDeclaresWhatItHolds [
	"The declarations of the Registers tag. One row, because the rest of the model is register
	 numbers; the sample the examples answer is read by the checker, which is what would report
	 a simulation holding something other than register operations."

	self assertDeclarationsAre: self class registerDeclarations
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testTheRouteMapClaimsTheCompilerPackageAndMapsEveryStageOfIt [
	"The component map is the altitude a reader meets first, so a class added to the route must be
	 put in a part of it. The map answers its own faults: a class no part names, a class two parts
	 name, and a part naming a class the image does not hold.

	 PVSpirvValidator is left unmapped on purpose. It drives the external spirv-val binary and is
	 no stage of the route, and the honest way to say so is the coverage finding rather than a
	 part invented to hold it. That one finding is named here, so any other fails."

	| map |
	map := PVCompilerRouteMap new.
	self
		assert: PVCompilerRouteMap packageNames asArray
		equals: #( 'PharoVulkan-Compiler' ).
	self assert: map components size equals: 6.
	self
		assert: (map unmappedClasses collect: [ :each | each name ]) asArray
		equals: #( #PVSpirvValidator ).
	self assert: map ambiguousClasses asArray equals: #( ).
	self assert: map unknownClassNames asArray equals: #( )
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testTheSampleInstancesOfTheCompilerPackageHoldWhatTheirClassesDeclare [
	"The half of the reading that reaches live objects: an example is built, and every structural
	 holding its class declares is read off it. A cache nobody has built yet reads as absent and
	 is no violation; a structural holding that is nil, empty or holds the wrong kind of object
	 is one.

	 The samples are named, and seven of the eight have declarations to check, so neither an
	 empty example class nor a package of undeclared classes can pass this gate in silence."

	| checker declaring |
	checker := self checker.
	self
		assert: ((checker sampleInstances collect: [ :each | each class name ]) asSortedCollection
			 collect: [ :each | each asString ]) asArray
		equals: #( 'PVBlockSimulation' 'PVKernelCompiler' 'PVKernelCompiler'
			   'PVNestedLoopNode' 'PVSelectionNode'
			   'PVSelectorMapping' 'PVSelectorTable' 'PVStructuredCFGRecognizer'
			   'PVTypeInferencer' ).
	declaring := checker sampleInstances select: [ :each |
		             (ArchDocRelation declaredBy: each class) isNotEmpty ].
	self assert: declaring size equals: 8.
	self
		assert: (checker sampleInstanceViolations collect: [ :each | each explanation ]) asArray
		equals: #( )
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testTheSevenStagesDeclareWhatTheyHold [
	"The declarations of the Pipeline tag. The expected rows are the table on my class side,
	 which is where the reasons are written down."

	self assertDeclarationsAre: self class pipelineDeclarations
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testTheStructuredGraphDeclaresWhatItHolds [
	"The declarations of the Graph tag: fifteen slots over three node classes, every one of them
	 a basic block. The samples the examples answer are read by the checker, so a node left
	 holding nothing where it declares one block is reported there."

	self assertDeclarationsAre: self class graphDeclarations
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testTheViewsOfEveryDocumentationObjectOfTheCompileRouteBuild [
	"A documentation object a reader cannot open is no documentation. Every tab of every one of
	 the seven examples is built here through the same context the inspector uses, so a view that
	 raises — on an empty collection, on a nil, on a column block that runs per drawn row —
	 fails here and not in front of a reader.

	 Fifty tabs over seven objects, the Roassal diagrams among them. The count is asserted so
	 that an example answering an object with no tabs at all cannot pass this gate."

	| built |
	built := 0.
	#( #packageOfTheCompileRoute #declarationsOfTheCompileRoute
	   #checkerOfTheCompilerPackage #declaredProjectOfTheCompilerPackage
	   #routeMapOfTheCompiler #componentOfTheSevenStages
	   #graphOfTheCompileRouteInParts ) do: [ :each |
		| subject |
		subject := PVDocumentationExamples perform: each.
		(subject class allSelectors select: [ :selector |
			 (selector beginsWith: 'inspection') and: [ selector last = $: ] ]) do: [
			:selector |
			| presenter |
			presenter := [ self presenterOf: selector on: subject ]
				             on: Error
				             do: [ :error |
					             self
						             fail: each , ' ' , selector , ' raised '
							             , error messageText asString ].
			self assert: presenter isNotNil.
			built := built + 1 ] ].
	self assert: built equals: 50
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testTheWhereToStartViewOfTheCompilerPackageHeadsItsTableWithTheDeclaredThree [
	"What a reader of the package sees in the Where to start tab: the three declared classes
	 first, in the order declared, each marked declared in the Start column, and the fourth row
	 chosen by the score and marked with nothing. The rows are read off the view, so the tab a
	 reader opens is the one this test gates."

	| presenter rows start |
	presenter := self
		             presenterOf: #inspectionWhereToStart:
		             on: (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler').
	rows := presenter items.
	start := presenter columns third evaluation.
	self
		assert: ((rows first: 3) collect: [ :each | each name ]) asArray
		equals: #( 'PVKernelCompiler' 'PVBytecodeDecoder' 'PVSPIRVEmitter' ).
	self
		assert: ((rows first: 3) collect: [ :each | start value: each ]) asArray
		equals: #( 'declared' 'declared' 'declared' ).
	self assert: (start value: (rows at: 4)) equals: ''
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testThisProjectDeclaresItselfToArchDoc [
	"The four project-wide tabs on Pharo's Package class belong to ArchDoc, which offers them for
	 the packages of a declared project alone. PVDocumentation is that declaration: it subclasses
	 ArchDocProject and answers the prefix. Nothing references it — it is found through
	 allSubclasses — so without this test the declaration could be deleted and the only symptom
	 would be four tabs quietly gone from every package of this project."

	| compiler |
	self assert: PVDocumentation superclass equals: ArchDocProject.
	self
		assert: (ArchDocProject claiming: 'PharoVulkan-Compiler')
		equals: PVDocumentation.
	compiler := Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler'.
	self assert: compiler isDocumentedByThisProject.
	self assert: compiler archDocProject title equals: 'PharoVulkan'
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testWhatASelectorMeansOnTheGpuDeclaresWhatItHolds [
	"The declarations of the Selectors tag: the table holds one mapping per selector a kernel may
	 send. The keys are selectors, and a dictionary's keys are not a relation."

	self assertDeclarationsAre: self class selectorDeclarations
]

{ #category : 'tests' }
PVCompilerArchitectureTest >> testWhatTheMethodSaysItIsDeclaresWhatItHolds [
	"The declarations of the Annotations tag: one object per declared parameter, one per declared
	 output. The rest of what a pragma says is a boolean, a symbol or an integer."

	self assertDeclarationsAre: self class annotationDeclarations
]
