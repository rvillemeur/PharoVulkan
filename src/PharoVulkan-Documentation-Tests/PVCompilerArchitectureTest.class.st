Class {
	#name : 'PVCompilerArchitectureTest',
	#superclass : 'TestCase',
	#category : 'PharoVulkan-Documentation-Tests',
	#package : 'PharoVulkan-Documentation-Tests'
}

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
