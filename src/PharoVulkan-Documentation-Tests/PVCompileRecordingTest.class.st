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
PVCompileRecordingTest >> testTheViewsOfARecordingBuildAndSayWhatTheFixturePins [
	"A view is refused at the point a reader opens the object when it does not take the
	 presenter builder, so both views are built here through an inspection context. The column
	 blocks only run per drawn row, so each one is sent a row by hand — a view that builds and
	 then raises on the first row would otherwise pass."

	| recording |
	recording := self recordingOfTheClampKernel.
	#( #inspectorRoute: #inspectorFixture: ) do: [ :selector |
		| presenter |
		presenter := [ self presenterOf: selector on: recording ]
			             on: Error
			             do: [ :error |
			             self fail:
					             selector , ' raised ' , error messageText asString ].
		self assert: presenter isNotNil.
		presenter items do: [ :item |
			presenter columns do: [ :column |
				self assert: (column evaluation value: item) isNotNil ] ] ].
	self
		assert: ((self presenterOf: #inspectorFixture: on: recording) items
				 collect: [ :each |
					 PVCompileRecording
						 verdictBetween: (each at: 2)
						 and: (each at: 3) ]) asArray
		equals: ((1 to: PVCompileRecording fixtureRowsOfTheClampKernel size)
				 collect: [ :each | 'same' ]) asArray
]
