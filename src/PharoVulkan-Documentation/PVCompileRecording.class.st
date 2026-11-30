"
I am one compile of one kernel method, recorded.

I hold a kernel method, and sending me #record compiles it on a fresh PVKernelCompiler inside an
AlgoTrace recording with myself as the subject. Every stage of the route emits into
AlgoCurrentTracer as it finishes, so my trace says what the compile did and in what order, with
what each stage produced and the line of code that emitted it.

The phase prose lives on my class side, one <algorithmPhase:order:> method per stage, which is
where AlgoTrace reads it from. It lives here rather than in PharoVulkan-Compiler so that the
compiler carries no prose about itself: the stages emit, and the explaining is this package's work.

My #rows say the same thing in the form a fixture can pin — the phase, and the shape of what the
stage produced, never the objects themselves. PVCompileRecording class >> #fixtureRowsOfTheClampKernel
is one real compile of PVKernelExamples >> #clampNegatives:data:out:, kept so that the
documentation shows a run nobody has to make, and PVCompileRecordingTest compares a compile
recorded now against it.

Read #typesInferred standing five times in those rows as the route's own shape and not a fault: one
inferencer accumulates over the blocks of a structured kernel, so the prologue infers over the flat
register operations and the selection infers again over each of its four blocks.

	(PVKernelExamples >> #clampNegatives:data:out:) pvCompileRecording record inspect
"
Class {
	#name : 'PVCompileRecording',
	#superclass : 'Object',
	#instVars : [
		'kernelMethod',
		'trace'
	],
	#category : 'PharoVulkan-Documentation-Documentation',
	#package : 'PharoVulkan-Documentation',
	#tag : 'Documentation'
}

{ #category : 'phases' }
PVCompileRecording class >> blocksBuiltPhase [
	<algorithmPhase: #blocksBuilt order: 4>
	^ 'The flat rows are cut into basic blocks at every jump target and after every jump, and '
	  , 'the blocks are wired to their successors and predecessors. A kernel of straight-line '
	  , 'code answers one block, and that is the fast path the emitter takes without asking the '
	  , 'recogniser anything.'
]

{ #category : 'phases' }
PVCompileRecording class >> bytecodeDecodedPhase [
	<algorithmPhase: #bytecodeDecoded order: 1>
	^ 'The method''s bytecode, read once through an InstructionStream into PVBytecodeOp rows. '
	  , 'Nothing is interpreted here: a send is still a send, a jump still points at a program '
	  , 'counter, and the order is the order the compiler wrote.'
]

{ #category : 'rows' }
PVCompileRecording class >> fixtureRowsOfTheClampKernel [
	"The rows one real compile of the clamp kernel answered, pinned so that the documentation
	 reads a run nobody has to make and a gate can tell when the route changed.

	 Read them as the route: twenty bytecode rows become ten register operations; the types of
	 those ten are inferred; the rows cut into four basic blocks; the recogniser answers a
	 selection — an ifTrue:ifFalse: over the clamp — and the emitter then infers types again over
	 each of the selection's four blocks, which is why #typesInferred stands five times here and
	 once in the declared phase list. The last row is the module: 748 bytes, which is 187 SPIR-V
	 words.

	 A row changing here is not a failure by itself. It says the route produces something else
	 than it did, and the gate asks for that to be looked at and then pinned again."

	^ #( #( #bytecodeDecoded '20 Array' )
	     #( #registersSimulated '10 Array' )
	     #( #typesInferred '10 Dictionary' ) #( #blocksBuilt '4 Array' )
	     #( #structureRecognised 'PVSelectionNode' )
	     #( #typesInferred '7 Dictionary' ) #( #typesInferred '8 Dictionary' )
	     #( #typesInferred '8 Dictionary' )
	     #( #typesInferred '10 Dictionary' )
	     #( #instructionsEmitted '748 ByteArray' ) )
]

{ #category : 'phases' }
PVCompileRecording class >> instructionsEmittedPhase [
	<algorithmPhase: #instructionsEmitted order: 6>
	^ 'The words of the module: the SPIR-V header, the capabilities the kernel''s operations '
	  , 'asked for, the types, the interface variables and the function body, serialised into '
	  , 'one array of 32-bit words. This is what a driver is handed, and it is emitted once '
	  , 'however many routes the emitter took to build it.'
]

{ #category : 'phases' }
PVCompileRecording class >> registersSimulatedPhase [
	<algorithmPhase: #registersSimulated order: 2>
	^ 'The stack is gone. PVStackSimulator walks the bytecode rows and answers register '
	  , 'operations: every value a send consumed or produced now has a register number, which '
	  , 'is what SPIR-V needs and what a stack machine never says out loud.'
]

{ #category : 'rows' }
PVCompileRecording class >> rowDescription: aRowOrNil [
	"One row of #rows, written for a reader: the phase and what it produced. nil means there is
	 no such row on that side of the comparison."

	aRowOrNil ifNil: [ ^ '—' ].
	^ (aRowOrNil at: 1) asString , ' · ' , (aRowOrNil at: 2)
]

{ #category : 'rows' }
PVCompileRecording class >> shapeOf: anObject [
	"What a stage produced, said in a way a reader can check and a fixture can pin. A collection
	 answers its size and its kind, because register numbers and SPIR-V ids are integers nobody
	 reads one by one while the count of them is the fact worth stating; anything else answers
	 its kind alone, and the refusal the recogniser answers — nil — says so in words.

	 Every shape is a string, class names included: a row holding a symbol in one stage and a
	 string in the next reads as two kinds of fact when it is one."

	anObject ifNil: [ ^ 'nothing recognised' ].
	anObject isCollection ifTrue: [
		^ anObject size printString , ' ' , anObject class name asString ].
	^ anObject class name asString
]

{ #category : 'phases' }
PVCompileRecording class >> structureRecognisedPhase [
	<algorithmPhase: #structureRecognised order: 5>
	^ 'The graph is matched against the shapes SPIR-V can express — a selection, a loop, nested '
	  , 'loops — and the match is answered as one structured node. A shape nobody recognises '
	  , 'answers nil, and the compiler then refuses the kernel rather than emitting a module no '
	  , 'driver would accept: SPIR-V demands structured control flow, so this is where an '
	  , 'arbitrary graph has to stop.'
]

{ #category : 'phases' }
PVCompileRecording class >> typesInferredPhase [
	<algorithmPhase: #typesInferred order: 3>
	^ 'The type of every register, seeded from the parameter types the kernel''s annotation '
	  , 'declares and carried forward through each operation by the selector table. This phase '
	  , 'is emitted more than once in a kernel holding control flow: one inferencer accumulates '
	  , 'over the simulated blocks, so a register defined in one block keeps its type in the '
	  , 'next, and each pass over a block emits the map as it then stood.'
]

{ #category : 'rows' }
PVCompileRecording class >> verdictBetween: aPinnedRowOrNil and: aRecordedRowOrNil [
	"What the Fixture view says about one line: whether the pinned row and the row the compile
	 answers now are the same row, and which side a missing one is missing from."

	aPinnedRowOrNil ifNil: [ ^ 'new' ].
	aRecordedRowOrNil ifNil: [ ^ 'gone' ].
	aPinnedRowOrNil = aRecordedRowOrNil ifTrue: [ ^ 'same' ].
	^ 'changed'
]

{ #category : 'recording' }
PVCompileRecording >> compile [
	"Compile my kernel method on a compiler of its own. A fresh compiler every time: a compiler
	 keeps the annotation, the blocks and the type map of the method it last compiled, so one
	 held across recordings would answer a reader the state of somebody else's run."

	| compiler |
	compiler := PVKernelCompiler new.
	compiler method: kernelMethod.
	^ compiler compile
]

{ #category : 'inspecting' }
PVCompileRecording >> inspectorFixture: aBuilder [
	<inspectorPresentationOrder: 30 title: 'Fixture'>
	"The pinned rows beside the rows a compile answers now, one row per line, so a reader sees at
	 once whether the documentation still describes the compiler. The comparison is made here
	 rather than restated: each line asks the recording for its row and the class side for the
	 pinned one, and says 'same' or shows both.

	 A line marked 'gone' is a row the fixture pins that the compile no longer produces, and
	 'new' is the other way round."

	| pinned recorded lines |
	pinned := self class fixtureRowsOfTheClampKernel.
	recorded := self rows.
	lines := (1 to: (pinned size max: recorded size)) collect: [ :index |
		         {
			         index.
			         (pinned at: index ifAbsent: [ nil ]).
			         (recorded at: index ifAbsent: [ nil ]) } ].
	^ aBuilder newTable
		  addColumn: ((SpStringTableColumn
				    title: '#'
				    evaluated: [ :each | (each at: 1) printString ]) width: 44);
		  addColumn: (SpStringTableColumn
				   title: 'Pinned'
				   evaluated: [ :each | self class rowDescription: (each at: 2) ]);
		  addColumn: (SpStringTableColumn
				   title: 'Now'
				   evaluated: [ :each | self class rowDescription: (each at: 3) ]);
		  addColumn: (SpStringTableColumn
				   title: 'Verdict'
				   evaluated: [ :each |
					   self class
						   verdictBetween: (each at: 2)
						   and: (each at: 3) ]);
		  items: lines;
		  yourself
]

{ #category : 'inspecting' }
PVCompileRecording >> inspectorRoute: aBuilder [
	<inspectorPresentationOrder: 20 title: 'Route'>
	"The compile in the order it happened: one row per step, with the phase, the shape of what
	 the stage produced, and the prose the phase list declares for it. The rows are read from a
	 recording made now, and the prose is asked of the trace, so neither can drift from the
	 compiler or from the phase pragmas."

	| recorded |
	recorded := self trace.
	^ aBuilder newTable
		  addColumn: ((SpStringTableColumn
				    title: '#'
				    evaluated: [ :each | each index printString ]) width: 44);
		  addColumn: (SpStringTableColumn
				   title: 'Phase'
				   evaluated: [ :each | each phase asString ]);
		  addColumn: (SpStringTableColumn
				   title: 'Produced'
				   evaluated: [ :each | self class shapeOf: each data ]);
		  addColumn: (SpStringTableColumn
				   title: 'What it is'
				   evaluated: [ :each |
					   (recorded descriptionFor: each phase) ifNil: [ '' ] ]);
		  items: recorded steps;
		  yourself
]

{ #category : 'accessing' }
PVCompileRecording >> kernelMethod: aCompiledMethod [
	"The kernel method I compile when I am recorded. Answer myself, so a recording reads as one
	 expression."

	kernelMethod := aCompiledMethod
]

{ #category : 'recording' }
PVCompileRecording >> record [
	"Compile my kernel method inside a recording, with myself as the subject so that AlgoTrace
	 reads the phase prose from my class side. Answer myself, so a reader writes one expression
	 and inspects the result."

	trace := AlgoTrace recordDuring: [ self compile ] subject: self.
	^ self
]

{ #category : 'rows' }
PVCompileRecording >> rows [
	"One row per step of my trace: the phase, and the shape of what the stage produced. This is
	 what the fixture pins and what a gate compares, so it holds no object identities and no
	 integers a run could renumber."

	^ (self trace steps collect: [ :each |
		   {
			   each phase.
			   (self class shapeOf: each data) } ]) asArray
]

{ #category : 'accessing' }
PVCompileRecording >> trace [
	"The trace of my compile, recorded on first demand: a reader who inspects me without having
	 sent #record still sees the steps rather than nil."

	^ trace ifNil: [
		  self record.
		  trace ]
]
