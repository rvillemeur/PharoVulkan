"
I hold the examples of this project's documentation: the objects ArchDoc builds when it reads the declarations of a package of this project, each one runnable with a click from the browser.

There is one example per documentation object a reader opens, from the package down to a part of it. For the compile route:

- `packageOfTheCompileRoute` — Pharo's own `Package`, which carries the tabs ArchDoc installs.
- `declarationsOfTheCompileRoute` — what the classes say they hold, and the uses inferred from their methods.
- `checkerOfTheCompilerPackage` — a reading of those declarations against the live objects the compiler examples build.
- `declaredProjectOfTheCompilerPackage` — the project the package belongs to, read as a graph of packages.
- `routeMapOfTheCompiler` — the compile route in six parts, the altitude above the classes.
- `componentOfTheSevenStages` — one part of that map, the box a reader clicks first.
- `graphOfTheCompileRouteInParts` — the graph the map draws, six nodes and the arrows lifted between them.
- `recordingOfTheClampCompile` — one compile of one kernel, recorded step by step.

The same six for the SPIR-V builder: `packageOfTheSpirvBuilder`, `declarationsOfTheSpirvBuilder`, `checkerOfTheSpirvPackage`, `builderMapOfTheSpirvPackage`, `componentOfTheTypesSpirvHas` and `graphOfTheSpirvBuilderInParts`. There is no project model among them, because the project is `PharoVulkan` and not a reading of either package, so one example of it is enough.

Every example of mine starts from Pharo's package organiser and sends a message the ArchDoc packages add to `Package`. None of them names an ArchDoc class or a class of `PharoVulkan-Documentation`, and that is deliberate: this package is loaded by the 'examples' and 'tests' groups, which do not fetch ArchDoc, and a class reference would break those loads. The price is that my examples answer nothing useful in an image with no ArchDoc, which is where `PharoVulkan-Documentation-Tests` exercises them instead.

`PVCompilerArchitectureTest` and `PVSpirvArchitectureTest` hold me to that: each asserts the class of the object every example answers, and builds every tab of every one of them, so an example a reader cannot open fails there.

"
Class {
	#name : 'PVDocumentationExamples',
	#superclass : 'Object',
	#category : 'PharoVulkan-Examples-Documentation',
	#package : 'PharoVulkan-Examples',
	#tag : 'Documentation'
}

{ #category : 'examples' }
PVDocumentationExamples class >> builderMapOfTheSpirvPackage [
	"The altitude above the classes of PharoVulkan-SPIRV: the SPIR-V builder in seven parts, in
	 the order a module is made. Inspect me for the parts, the diagram and the coverage of the
	 package.

	 The map is reached through the package, so this package names no class of the documentation
	 package and keeps loading in an image where the documentation library is absent."

	<sampleInstance>
	^ (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-SPIRV') archDocComponentMap
]

{ #category : 'examples' }
PVDocumentationExamples class >> checkerOfTheCompilerPackage [
	"A reading of PharoVulkan-Compiler: the declarations of the compile route, what the examples
	 of the route hold against them, and the arrows the manifest forbids. Inspect me and the
	 Findings tab is empty when the declarations and the code agree.

	 The checker is reached through the package, and the holder of the compiler examples is named
	 because this project keeps every example in one package: the other holders drive the device
	 or the external validator, and a reading may not run those.

	 No class of the documentation library is named here, so this package keeps loading in an
	 image where that library is absent."

	<sampleInstance>
	| checker |
	checker := (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler')
		           archDocChecker.
	checker sampleClasses: { PVCompilerExamples }.
	^ checker
]

{ #category : 'examples' }
PVDocumentationExamples class >> checkerOfTheSpirvPackage [
	"A reading of PharoVulkan-SPIRV: the declarations of the SPIR-V builder, what the examples of
	 the builder hold against them, and the arrows the manifest forbids. Inspect me and the
	 Findings tab is empty when the declarations and the code agree.

	 Three holders of examples are named, not four: SpvValidatorExamples runs the external
	 spirv-val binary, and a reading may not run a binary that may be absent. That is the same
	 reason checkerOfTheCompilerPackage names one holder of ten.

	 No class of the documentation library is named here, so this package keeps loading in an
	 image where that library is absent."

	<sampleInstance>
	| checker |
	checker := (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-SPIRV') archDocChecker.
	checker sampleClasses: {
			SpvBuilderExamples.
			SpvSerializerExamples.
			SpvTypeExamples }.
	^ checker
]

{ #category : 'examples' }
PVDocumentationExamples class >> componentOfTheSevenStages [
	"One part of the map of the compile route: the seven stages, which is the box a reader of the
	 altitude clicks first. Inspect me for its classes, the relations between them and its own
	 diagram — the route alone, without the objects it reads and writes.

	 Reached through the map, which is reached through the package, so this package names no
	 class of the documentation library."

	<sampleInstance>
	^ (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler')
		  archDocComponentMap componentNamed: 'The seven stages'
]

{ #category : 'examples' }
PVDocumentationExamples class >> componentOfTheTypesSpirvHas [
	"One part of the map of the SPIR-V builder: the types SPIR-V has, which is the fourteen
	 classes of the type system of the target. Inspect me for its classes, the relations between
	 them and its own diagram -- the types alone, without the module they are interned in.

	 Reached through the map, which is reached through the package, so this package names no
	 class of the documentation library."

	<sampleInstance>
	^ (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-SPIRV') archDocComponentMap
		  componentNamed: 'The types SPIR-V has'
]

{ #category : 'examples' }
PVDocumentationExamples class >> declarationsOfTheCompileRoute [
	"What the classes of PharoVulkan-Compiler say they hold: the thirty-four declared relations,
	 the uses inferred from their methods, and the graph drawn from both. Inspect me for the
	 Relations and Uses tabs, which are the declarations of unit 1.2 as a reader meets them.

	 Reached through the package, so this package names no class of the documentation library
	 and keeps loading in an image where that library is absent."

	<sampleInstance>
	^ (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler') archDocModel
]

{ #category : 'examples' }
PVDocumentationExamples class >> declarationsOfTheSpirvBuilder [
	"What the classes of PharoVulkan-SPIRV say they hold: the declared relations of the builder,
	 the types and the emitter, the uses inferred from their methods, and the graph drawn from
	 both. Inspect me for the Relations and Uses tabs.

	 Reached through the package, so this package names no class of the documentation library and
	 keeps loading in an image where that library is absent."

	<sampleInstance>
	^ (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-SPIRV') archDocModel
]

{ #category : 'examples' }
PVDocumentationExamples class >> declaredProjectOfTheCompilerPackage [
	"The project model ArchDoc answers for a package of this project. Opening it is what a reader
	 of PharoVulkan-Compiler sees in the Where to start, Neighbours, Components and Architecture
	 tabs.

	 The package is reached through the organiser and the project through a message ArchDoc adds
	 to Package, so this method names no class outside the Vulkan packages — see my class
	 comment for why that matters."

	<sampleInstance>
	^ (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler')
		  archDocProject
]

{ #category : 'examples' }
PVDocumentationExamples class >> graphOfTheCompileRouteInParts [
	"The graph the map of the compile route draws: six nodes, one per part, and the arrows
	 between them lifted from the arrows between their classes. Inspect me for the nodes, the
	 edges and the order to read them in — the compiler at the altitude where it fits on one
	 screen.

	 Reached through the map, which is reached through the package, so this package names no
	 class of the documentation library."

	<sampleInstance>
	^ (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler')
		  archDocComponentMap graph
]

{ #category : 'examples' }
PVDocumentationExamples class >> graphOfTheSpirvBuilderInParts [
	"The graph the map of the SPIR-V builder draws: seven nodes, one per part, and the arrows
	 between them lifted from the arrows between their classes. Inspect me for the nodes, the
	 edges and the order to read them in -- the package at the altitude where it fits on one
	 screen.

	 Reached through the map, which is reached through the package, so this package names no
	 class of the documentation library."

	<sampleInstance>
	^ (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-SPIRV') archDocComponentMap graph
]

{ #category : 'examples' }
PVDocumentationExamples class >> packageOfTheCompileRoute [
	"Pharo's own Package object for PharoVulkan-Compiler. Inspect me for the tabs ArchDoc adds to
	 a documented package: Where to start, which heads its table with the three classes the
	 manifest declares, and Architecture, which draws what the declarations say.

	 It is the package and not a model of it, so this package names no class of the documentation
	 library and keeps loading in an image where that library is absent."

	<sampleInstance>
	^ Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler'
]

{ #category : 'examples' }
PVDocumentationExamples class >> packageOfTheSpirvBuilder [
	"Pharo's own Package object for PharoVulkan-SPIRV. Inspect me for the tabs ArchDoc adds to a
	 documented package: Where to start, which heads its table with the three classes the
	 manifest declares, and Architecture, which draws what the declarations say.

	 It is the package and not a model of it, so this package names no class of the documentation
	 library and keeps loading in an image where that library is absent."

	<sampleInstance>
	^ Smalltalk packageOrganizer packageNamed: 'PharoVulkan-SPIRV'
]

{ #category : 'examples' }
PVDocumentationExamples class >> recordingOfTheClampCompile [
	"A compile of the clamp kernel, recorded: ten steps over the six stages of the route, each
	 one carrying what the stage produced and the line that emitted it.

	 The recording is reached by sending pvCompileRecording to the method itself, so this package
	 names no class of PharoVulkan-Documentation — the same route the other examples here take
	 through Package."

	<sampleInstance>
	^ (PVKernelExamples >> #clampNegatives:data:out:) pvCompileRecording
		  record
]

{ #category : 'examples' }
PVDocumentationExamples class >> routeMapOfTheCompiler [
	"The altitude above the classes of PharoVulkan-Compiler: the compile route in six parts, in
	 the order it runs. Inspect me for the parts, the diagram and the coverage of the package.

	 The map is reached through the package, so this package names no class of the documentation
	 package and keeps loading in an image where the documentation library is absent."

	<sampleInstance>
	^ (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler')
		  archDocComponentMap
]
