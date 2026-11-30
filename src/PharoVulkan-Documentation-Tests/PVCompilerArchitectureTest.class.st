Class {
	#name : 'PVCompilerArchitectureTest',
	#superclass : 'TestCase',
	#category : 'PharoVulkan-Documentation-Tests',
	#package : 'PharoVulkan-Documentation-Tests'
}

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

{ #category : 'tests' }
PVCompilerArchitectureTest >> testEveryDeclarationOfTheCompilerPackageResolvesAndAgreesWithItsSamples [
	"The gate of the declarations: a target class that is gone, an opposite only one side states,
	 or a sample instance holding something other than what it declares are all reported here
	 rather than found by a reader of the diagram.

	 The checker is the one the example answers, so a reader clicking that example in the browser
	 reads exactly what this test gates."

	| checker |
	checker := PVDocumentationExamples checkerOfTheCompilerPackage.
	self assert: checker sampleInstances isNotEmpty.
	self
		assert: (checker findings collect: [ :finding | finding explanation ]) asArray
		equals: #( )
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
PVCompilerArchitectureTest >> testTheSevenStagesDeclareWhatTheyHold [
	"The declarations of the Pipeline tag, class by class and in both directions: a holding
	 nobody declared fails here, and so does a declaration whose holding is gone. The expected
	 rows are the table on my class side, which is where the reasons are written down."

	| expected |
	expected := self class pipelineDeclarations.
	(expected collect: [ :each | each first ]) asSet asSortedCollection do: [ :className |
		self
			assert: (self declarationRowsOf: className) asArray
			equals: ((expected select: [ :each | each first = className ]) asSortedCollection: [
					 :one :other | one second <= other second ]) asArray ]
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
