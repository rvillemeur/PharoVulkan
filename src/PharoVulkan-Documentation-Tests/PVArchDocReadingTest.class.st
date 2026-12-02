"
I am the shared half of the two tests that hold a reading of a package to its code: `PVCompilerArchitectureTest` for `PharoVulkan-Compiler` and `PVSpirvArchitectureTest` for `PharoVulkan-SPIRV`.

I hold no test of my own. I hold what both of them need to ask ArchDoc a question:

- `declarationRowsOf:` — the declarations of one class as rows of `#( #Class #role #multiplicity #Target )`, read from ArchDoc rather than from the source, so a pragma and a class-side `archRelations` row read the same.
- `assertDeclarationsAre:` — those rows against a table a subclass states, class by class and in both directions, so a holding nobody declared fails and so does a declaration whose row is gone.
- `oppositeOf:in:` — the role the other side names, or nil.
- `presenterOf:on:` — one view built the way the inspector builds it, through a context carrying the presenter builder.

A subclass answers `checker`, the reading every one of its gates asks, and keeps its declaration tables on its own class side: the tables are the prose of one package and belong with it.

`presenterOf:on:` is a copy of the one in ArchDoc's own test package, which this package does not load — a load of the `documentation` group fetches `ArchDoc-Core` and `ArchDoc-Roassal` and no suite. Only Pharo's own classes are named in it.

My class side answers `isAbstract`, so Pharo builds no suite from me and a package-level count stays the sum of the concrete classes.

"
Class {
	#name : 'PVArchDocReadingTest',
	#superclass : 'TestCase',
	#category : 'PharoVulkan-Documentation-Tests',
	#package : 'PharoVulkan-Documentation-Tests'
}

{ #category : 'declaring' }
PVArchDocReadingTest class >> allDeclarationTables [
	"Every declaration table of the package a subclass reads, one per package tag that declares
	 anything. The gate that no class is undeclared by omission reads this and
	 classesThatDeclareNothing together, so a subclass must answer both."

	^ self subclassResponsibility
]

{ #category : 'declaring' }
PVArchDocReadingTest class >> classesThatDeclareNothing [
	"The classes of the package a subclass reads that hold no object of this project, named with
	 the reason. A deliberate absence and a forgotten declaration read the same in a diagram,
	 which is why this list is written down rather than inferred."

	^ self subclassResponsibility
]

{ #category : 'testing' }
PVArchDocReadingTest class >> isAbstract [
	"I hold no test, only the four helpers my subclasses read a package with. Saying so keeps me
	 out of every suite Pharo builds, so a package-level count stays the sum of the concrete
	 classes."

	^ self name = #PVArchDocReadingTest
]

{ #category : 'running' }
PVArchDocReadingTest >> assertDeclarationsAre: aTable [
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
PVArchDocReadingTest >> checker [
	"The reading of one package, which every gate of a subclass asks. A subclass answers the
	 checker the example a reader clicks in the browser builds, so the test and the reader read
	 the same thing."

	^ self subclassResponsibility
]

{ #category : 'running' }
PVArchDocReadingTest >> declarationRowsOf: aClassName [
	"The declarations of one class as rows of the shape a subclass's tables use, read from ArchDoc
	 rather than from the source, so a pragma and a class-side table row read the same."

	^ ((ArchDocRelation instanceDeclarationsOf: (Smalltalk at: aClassName)) collect: [ :each |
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
PVArchDocReadingTest >> oppositeOf: aRole in: aClassName [
	"The role the declaration of aRole names on the other side, or nil when it names none."

	^ ((ArchDocRelation instanceDeclarationsOf: (Smalltalk at: aClassName)) detect: [ :each |
		   each role = aRole ]) oppositeRole
]

{ #category : 'running' }
PVArchDocReadingTest >> presenterOf: aSelector on: anObject [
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
