"
I hold PVCompileRecording to the compile route it documents.

Three facts. The six phases the recording declares are the six stages of the route, in the order
the route runs them, and each one carries prose a reader can read. A compile recorded now answers
the rows the fixture pins, so a stage that stops emitting, emits twice or emits out of order fails
here rather than in a reader's inspector. And no step of a recorded run lands on a phase nobody
documented, which is what AlgoTrace would otherwise show as an undocumented phase.

The clamp kernel is the run: PVKernelExamples >> #clampNegatives:data:out: crosses every stage of
the route — the prologue decodes, simulates, infers and builds the blocks, the recogniser reads the
selection, and the emitter writes the words — and it needs no device, so these tests stay in the
normal suite.
"
Class {
	#name : 'PVCompileRecordingTest',
	#superclass : 'TestCase',
	#category : 'PharoVulkan-Documentation-Tests',
	#package : 'PharoVulkan-Documentation-Tests'
}

{ #category : 'support' }
PVCompileRecordingTest >> presenterOf: aSelector on: anObject [
	"Build one view the way the inspector builds it, through a context that carries the builder.
	 PVCompilerArchitectureTest has the same helper: two copies are a coincidence, and the third
	 is what would make a shared superclass worth its own class."

	| context |
	context := StInspectionContext new
		           inspectedObject: anObject;
		           methodSelector: aSelector;
		           yourself.
	^ context newInspectionPresenterOnApplication: SpApplication new
]

{ #category : 'support' }
PVCompileRecordingTest >> recordingOfTheClampKernel [
	"The recorded compile these tests read, built by the example rather than here: the example is
	 what a reader clicks, so a gate reading anything else would hold the documentation to a run
	 nobody is shown.

	 It is also what keeps PharoVulkan-Documentation naming no kernel: the clamp kernel lives in
	 PharoVulkan-Compute, the recording takes whatever method it is handed, and the example in
	 PharoVulkan-Examples is where the two meet."

	^ PVDocumentationExamples recordingOfTheClampCompile
]

{ #category : 'tests' }
PVCompileRecordingTest >> testACompileRecordedNowAnswersTheRowsTheFixturePins [
	"The fixture is what the documentation reads, so it has to be what a compile does. A compile
	 is recorded here and compared against the pinned rows one row at a time: the phase and the
	 shape of what the stage produced. A stage that stops emitting, emits twice or emits out of
	 order fails here.

	 The shape is compared rather than the objects themselves, because register numbers and
	 SPIR-V ids are integers a reader cannot check by eye, while the count of them is the fact
	 the row states."

	| recording |
	recording := self recordingOfTheClampKernel.
	self
		assert: recording rows
		equals: PVCompileRecording fixtureRowsOfTheClampKernel
]

{ #category : 'tests' }
PVCompileRecordingTest >> testARowSaysItsPhaseAndTheShapeOfWhatTheStageProduced [
	"A row is a phase and a shape, and the shape is what a fixture can pin: a count and a class
	 name for anything that holds things, a class name alone for anything that does not, and a
	 plain sentence for the recogniser answering nothing. Both are read by the Fixture tab as one
	 line of text, and a missing row reads as a dash rather than as an empty line."

	self
		assert: (PVCompileRecording shapeOf: (Array new: 4))
		equals: '4 Array'.
	self
		assert: (PVCompileRecording shapeOf: Dictionary new)
		equals: '0 Dictionary'.
	self
		assert: (PVCompileRecording shapeOf: 3 / 4)
		equals: 'Fraction'.
	self
		assert: (PVCompileRecording shapeOf: nil)
		equals: 'nothing recognised'.
	self
		assert:
			(PVCompileRecording rowDescription: #( #blocksBuilt '4 Array' ))
		equals: 'blocksBuilt · 4 Array'.
	self assert: (PVCompileRecording rowDescription: nil) equals: '—'
]

{ #category : 'tests' }
PVCompileRecordingTest >> testEveryStepOfARecordedCompileLandsOnADocumentedPhase [
	"AlgoTrace answers the phases a trace used that nobody documented. A stage renamed in the
	 compiler, or a new stage added to the route, shows up there — and in a reader's inspector as
	 a step with no prose beside it — so the gate asks the trace itself rather than comparing two
	 lists of names by hand."

	| recording |
	recording := self recordingOfTheClampKernel.
	self assert: recording trace undocumentedPhases asArray equals: #(  ).
	self
		assert: (recording trace steps allSatisfy: [ :each |
				 (recording trace descriptionFor: each phase) isEmptyOrNil not ])
]

{ #category : 'tests' }
PVCompileRecordingTest >> testTheDeclaredPhasesAreTheStagesOfTheRouteInOrder [
	"The phase prose is declared on the class side of PVCompileRecording with
	 <algorithmPhase:order:> pragmas, which is where AlgoTrace reads it from, and the order
	 argument is what sorts it. The gate asserts the order as well as the set, because a pragma
	 carrying the wrong order number reads as a sensible list and tells a reader the compile runs
	 the stages in an order it never runs them in."

	| phases |
	phases := AlgoPhase allFor: PVCompileRecording.
	self
		assert: (phases collect: [ :each | each name ]) asArray
		equals: #( #bytecodeDecoded #registersSimulated #typesInferred
		           #blocksBuilt #structureRecognised #instructionsEmitted ).
	self deny: (phases anySatisfy: [ :each | each description isEmptyOrNil ])
]

{ #category : 'tests' }
PVCompileRecordingTest >> testTheFixtureTabShowsThePinnedRowsBesideTheRowsOfARecordingMadeNow [
	"The cells are read, not recomputed: one line per pinned row, the pinned description beside
	 the description of what the compile answers now, and 'same' in the verdict of every line
	 while the fixture still describes the compiler."

	| presenter |
	presenter := self presenterOf: #inspectorFixture: on: self recordingOfTheClampKernel.
	self
		assert: (presenter columns collect: [ :each | each title ]) asArray
		equals: #( '#' 'Pinned' 'Now' 'Verdict' ).
	self
		assert: presenter items size
		equals: PVCompileRecording fixtureRowsOfTheClampKernel size.
	presenter items doWithIndex: [ :line :index |
		| cells |
		cells := (presenter columns collect: [ :each |
			          each evaluation value: line ]) asArray.
		self assert: (cells at: 1) equals: index printString.
		self assert: (cells at: 2) equals: (cells at: 3).
		self assert: (cells at: 4) equals: 'same' ]
]

{ #category : 'tests' }
PVCompileRecordingTest >> testTheRouteTabNamesEachStepItsPhaseAndTheProseDeclaredForIt [
	"One line per step of the recording, numbered as the trace numbers them, carrying the phase
	 the stage emitted and the prose declared for that phase. The prose is what makes the tab
	 worth opening, so an empty cell in the last column is a fault."

	| presenter |
	presenter := self presenterOf: #inspectorRoute: on: self recordingOfTheClampKernel.
	self
		assert: (presenter columns collect: [ :each | each title ]) asArray
		equals: #( '#' 'Phase' 'Produced' 'What it is' ).
	presenter items doWithIndex: [ :step :index |
		| cells |
		cells := (presenter columns collect: [ :each |
			          each evaluation value: step ]) asArray.
		self assert: (cells at: 1) equals: index printString.
		self assert: (cells at: 2) equals: step phase asString.
		self deny: (cells at: 4) isEmpty ]
]

{ #category : 'tests' }
PVCompileRecordingTest >> testTheVerdictOfTwoRowsSaysWhichWayTheyDiffer [
	"The Fixture tab is only worth reading if the verdict in its last column is exact. A row the
	 fixture pins and the compile no longer produces is 'gone'; a row the compile produces and
	 the fixture does not pin is 'new'; two rows that differ at all are 'changed'; and only two
	 equal rows are 'same'. Mutation testing said so: every one of these four answers can be
	 turned into another without a test noticing until they are asked for by name."

	| pinned |
	pinned := #( #blocksBuilt '4 Array' ).
	self
		assert: (PVCompileRecording verdictBetween: pinned and: nil)
		equals: 'gone'.
	self
		assert: (PVCompileRecording verdictBetween: nil and: pinned)
		equals: 'new'.
	self
		assert: (PVCompileRecording verdictBetween: pinned and: pinned copy)
		equals: 'same'.
	self
		assert:
			(PVCompileRecording
				 verdictBetween: pinned
				 and: #( #blocksBuilt '5 Array' ))
		equals: 'changed'.
	self
		assert:
			(PVCompileRecording
				 verdictBetween: pinned
				 and: #( #structureRecognised '4 Array' ))
		equals: 'changed'
]

{ #category : 'tests' }
PVCompileRecordingTest >> testTheViewsOfARecordingBuildAndSayWhatTheFixturePins [
	"A view is refused at the point a reader opens the object when it does not take the
	 presenter builder, so both views are built here through an inspection context. The column
	 blocks only run per drawn row, so each one is sent a row by hand — a view that builds and
	 then raises on the first row would otherwise pass. What the cells say is read by the two
	 tests beside this one."

	#( #inspectorRoute: #inspectorFixture: ) do: [ :selector |
		| presenter |
		presenter := [ self presenterOf: selector on: self recordingOfTheClampKernel ]
			             on: Error
			             do: [ :error |
			             self fail:
					             selector , ' raised ' , error messageText asString ].
		self assert: presenter isNotNil.
		self deny: presenter items isEmpty.
		presenter items do: [ :item |
			presenter columns do: [ :column |
				self assert: (column evaluation value: item) isNotNil ] ] ]
]
