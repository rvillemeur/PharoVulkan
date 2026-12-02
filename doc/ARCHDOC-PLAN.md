# ArchDoc and AlgoTrace on the compile route

Written on 2026-11-30, after the interview that settled it.

This plan documents **the compile route** of PharoVulkan with the two documentation libraries the
font route proved: [ArchDoc](https://github.com/rvillemeur/ArchDoc), which answers *which object
holds which*, and [AlgoTrace](https://github.com/rvillemeur/AlgoTrace), which answers *what happened
in what order*.

The subject is `PharoVulkan-Compiler`: the seven stages that turn a Pharo method into SPIR-V words.
No device, no window, no uFFI. The `compiler` baseline group loads in an image with no
`libvulkan.so.1`, so every artefact of this plan can be built and read on a machine with no Vulkan
driver, and nothing here can take the image down.

## 1. The decisions, settled on 2026-11-30

| # | Decision |
|---|---|
| 1 | The subject is the compile route — `PharoVulkan-Compiler` and, in a later slice, `PharoVulkan-SPIRV`. Not the device, not the graphics path. |
| 2 | Two slices, in this order: the ArchDoc declarations first, the AlgoTrace recording second. A reader needs the map before the route. |
| 3 | New packages `PharoVulkan-Documentation` and `PharoVulkan-Documentation-Tests`, and a `documentation` baseline group. The examples go in the existing `PharoVulkan-Examples`, which already reaches every code package, so no new edge appears in the dependency table for them. |
| 4 | The four project-wide tabs on Pharo's `Package` are pulled up into ArchDoc, and each project declares itself. Done first, in ArchDoc, with VectorGraphics migrated onto it before PharoVulkan declares anything. |
| 5 | The declaration is an abstract `ArchDocProject` in `ArchDoc-Core` with a class-side `packagePrefix`, found through `allSubclasses`. `VGDocumentation` and a new `PVDocumentation` subclass it. Tab titles and order unchanged. |
| 6 | The move is split by what each tab needs: *Neighbours*, *Components* and *Architecture* into `ArchDoc-Roassal`; *Where to start* and the three gate methods into `ArchDoc-Core`. |
| 7 | Slice one declares `PharoVulkan-Compiler` alone, one commit per package tag. `PharoVulkan-SPIRV` is a later slice; until then the *Neighbours* tab draws an edge to a package with no pictures behind it, and this plan says so rather than hiding it. That slice is slice three, done on 2026-12-02, so the edge now has pictures behind it. |
| 8 | The components of the compiler are six, named for a reader's question and not derived from the package tags. `PVSpirvValidator` is deliberately left out, and the coverage finding states it. |
| 9 | Slice two records through **emission lines** in the stage classes, not through MetaLinks. We own this code, a phase carries data a crossing cannot, and the emission half of AlgoTrace has no sender outside its own packages yet. |

### What this plan does not build

- No `ArchDoc-Bloc` and no `AlgoTrace-Bloc`: `aBuilder newRoassal` and the inspector tables already
  draw the picture, and a player is a second renderer of it.
- No declarations in `PharoVulkan-SPIRV` or `PharoVulkan-Bindings` in slice one.
- No device route, no graphics route, no window.
- No Mermaid or SVG export: nothing outside the image has to read these diagrams yet.

## 2. Slice zero — ArchDoc first (done, 2026-11-30)

Slice zero is in the ArchDoc repository, and it is written up there as Phase D of
`doc/ALTITUDE-PLAN.md`. It had to happen before this project could declare anything.

The obstacle was arithmetic, not effort. The four tabs lived on Pharo's own `Package` class as
extension methods of `VectorGraphics-Documentation`, and `BaselineOfVectorGraphics` pins
PharoVulkan, so both projects live in one image. A method on `Package` exists once in that image: a
second project defining `Package >> inspectionArchitecture:` would not duplicate the tab, it would
collide with it, and the gate of whichever package loaded last would answer for the other project's
packages.

| Unit | What |
|---|---|
| D1 | `ArchDocProject` in `ArchDoc-Core`: class-side `packagePrefix`, `projects` (longest prefix first), `claiming:`, `declarationRoot`, `claimedPackageNames`, and a *Declared projects* view |
| D2 | `isDocumentedByThisProject`, `archDocProject`, `archDocComponentMap` moved to `ArchDoc-Core`, gated on a declared project |
| D3 | `Package >> inspectionWhereToStart:` and its context moved to `ArchDoc-Core` |
| D4 | *Neighbours*, *Components*, *Architecture* and their contexts moved to `ArchDoc-Roassal` |
| D5 | `VGDocumentation` subclasses `ArchDocProject`; its seven `Package` extensions are gone; `VGFontArchitectureTest >> testThisProjectDeclaresItselfToArchDoc` pins the declaration |
| D6 | Two gates of ArchDoc's own suite widened to accept a class-side view and an example that answers a class |

Green at the end: `ArchDoc-Tests` 120, `VectorGraphics-Documentation-Tests` 29,
`VGArchitectureTest` 79.

## 3. Slice one — the map of the compile route

### 1.1 The project declares itself — done, 2026-11-30

- `PharoVulkan-Documentation` and `PharoVulkan-Documentation-Tests` packages.
- `PVDocumentation`, an `ArchDocProject` subclass answering `'PharoVulkan'`.
- Two rows in `PVArchitectureTest class >> allowedDependencies`, and the two packages plus a
  `documentation` group in `BaselineOfPharoVulkan`, with ArchDoc pinned at
  `github://rvillemeur/ArchDoc:main/src` loading `default`.
- First failing test: `PVDocumentationTest >> testThisProjectDeclaresItselfToArchDoc`, the shape
  `VGFontArchitectureTest` now has — nothing references the declaration, so a test has to pin it.

The `documentation` group must stay loadable with no `libvulkan.so.1`, like the `compiler` group.
Nothing in `PharoVulkan-Documentation` may name a driver class, and the edge test of that package is
what holds it: its allowed set is empty, so a reference to `PharoVulkan-Core` or
`PharoVulkan-Bindings` fails as a stray edge.

What it came to: `PVDocumentation` with `packagePrefix`, a *Claimed packages* view of what the
declaration buys, `PVDocumentationExamples` in `PharoVulkan-Examples` reaching its objects through
the package organiser so that package still loads without ArchDoc, and
`PVCompilerArchitectureTest` with three tests. Two edge tests were added to `PVArchitectureTest`,
which is 25 green; `PharoVulkan-Tests` is 44. `PharoVulkan-Documentation-Tests` requires
`PharoVulkan-Examples`, because the example is exercised there and not in the package that holds it.

ArchDoc changed once in this unit: `ArchDocProject class >> inspectorDeclaredProjectsContext:` now
holds the *Declared projects* table to the root of the declaration hierarchy. Inherited, the table
answered the same rows on every project's own declaration and crowded out the view that project
wrote about itself. `ArchDoc-Tests` is 121.

### 1.2 The declarations, one commit per tag — done, 2026-11-30

A relation is declared as a pragma on the reader of the instance variable: `archRelation:to:`,
`archRelation:to:opposite:`, `archCache:to:` or `archCache:to:opposite:`. A pragma is a literal, so
the declaring package pays no dependency for it.

`PharoVulkan-Compiler` holds 83 instance variables. 73 have a unary reader and take a pragma. The
other 10 take a class-side declaration table, `archClassRelations`, which is the form the font route
used for exactly this case:

`PVStackSimulator>>handlers`, `PVTypeAnnotation>>shaderKind`, `PVBytecodeDecoder>>currentPc`,
`PVBytecodeDecoder>>startPc`, `PVKernelCompiler>>regOps`, `PVKernelCompiler>>blocks`,
`PVSpirvValidator>>output`, `PVSPIRVEmitter>>isVoidMain`, `PVSPIRVEmitter>>demandBuiltIns`,
`PVSPIRVEmitter>>sharedVariables`.

No accessor is added for the sake of a declaration. An instance variable that deliberately has no
reader keeps none; the table says what it holds. A reader under another name is still a reader:
`PVKernelCompiler` exposes `blocks` as `basicBlocks` and `regOps` as `registerOperations`, and the
pragma goes on the accessor, not on a slot name.

One commit per package tag, in this order — `Pipeline` (7 classes), `Bytecode` (2), `Registers` (3),
`Graph` (4), `Annotations` (3), `Selectors` (2), `Types` (2), `Validation` (1). A holding that is a
cache, not a structural relation, is declared with `archCache:to:`: a cache's absence in a live
object is not a finding, a relation's is.

#### What the `Pipeline` tag came to

Twelve declarations over the seven stages, read back by ArchDoc as twelve declared edges:

| Class | Role | Kind | Target |
|---|---|---|---|
| `PVBytecodeDecoder` | `ops` | many | `PVBytecodeOp` |
| `PVKernelCompiler` | `method` | one | `CompiledMethod` |
| `PVKernelCompiler` | `annotation` | cache of one | `PVTypeAnnotation` |
| `PVKernelCompiler` | `registerOperations` | cache of many | `PVRegisterOp` |
| `PVKernelCompiler` | `selectorTable` | cache of one | `PVSelectorTable` |
| `PVKernelCompiler` | `basicBlocks` | cache of many | `PVBytecodeBlock` |
| `PVStackSimulator` | `regOps` | many | `PVRegisterOp` |
| `PVStructuredCFGRecognizer` | `blocks` | many | `PVBytecodeBlock` |
| `PVTypeInferencer` | `annotation` | one | `PVTypeAnnotation` |
| `PVSPIRVEmitter` | `annotation` | one | `PVTypeAnnotation` |
| `PVSPIRVEmitter` | `selectorTable` | one | `PVSelectorTable` |
| `PVSPIRVEmitter` | `sharedVariables` | many | `SpvGlobalVariable` |

What the compiler reads out of the method — the annotation, the register operations, the selector
table and the basic blocks — is declared with `archCache:to:`, because `compile` produces it and an
unrun compiler holds none of it. What a stage is given when it is made — the method, the blocks a
recogniser reads, the annotation an emitter emits for — is structural. `sharedVariables` has no
reader and is declared in `PVSPIRVEmitter class >> archRelations`.

Left undeclared on purpose: register numbers, SPIR-V result ids, program counters, the dictionaries
keyed by them, and `isVoidMain`. They hold integers, symbols and a flag, so an arrow to `Integer`
would say nothing about the route. The primitive obsession they are is a point for the design review
at the end of the slice, not something a declaration can fix. The reasons are written down in
`PVCompilerArchitectureTest class >> pipelineDeclarations`, which is also the expected table of the
test.

Two tests hold the tag. `testTheSevenStagesDeclareWhatTheyHold` compares the declarations ArchDoc
reads back against that table, class by class, so a dropped pragma and an undeclared new holding both
fail. `testEveryDeclarationOfTheCompilerPackageResolvesAndAgreesWithItsSamples` asserts the checker's
findings are empty and that it read at least one live sample, which is what makes the sample check
more than a tautology. `PVCompilerArchitectureTest` is 5 green, `PVCompilerTest` 97 with one
environmental error (`spirv-val was not found on PATH`, which predates this unit).

ArchDoc gained three methods in this unit, test first:

- `ArchDocChecker >> sampleClasses:`, because this project keeps every example of every package in
  one `PharoVulkan-Examples`. Without it a reading of the compiler would run the device and
  validator examples as well, which drives hardware and shells out to a binary. The default is
  unchanged: every class of the `-Examples` sibling.
- `ArchDocChecker >> packageName`, so a reader of a findings table asks the checker rather than
  reaching through it to the model.
- `Package >> archDocChecker`, a sibling of `archDocProject` and `archDocComponentMap`, so
  `PVDocumentationExamples class >> checkerOfTheCompilerPackage` reaches a checker without naming a
  class of ArchDoc. That keeps `PharoVulkan-Examples` loadable in an image where ArchDoc is absent,
  which is the rule unit 1.1 set and the reason its own example goes through the package too.

The example is the view for this unit: the checker's own `inspectionFindings:` and
`inspectionCounts:` tabs, and the package's *Architecture* tab, already draw what was declared, so
no PharoVulkan view was written. `ArchDoc-Tests` is 123.

#### What the other tags came to

Thirty-four declared edges over the package when the last tag was in. One commit per tag, in the
order the plan set:

| Tag | Declarations | What stayed undeclared |
|---|---|---|
| `Bytecode` | `ops` of a block, and `successors` and `predecessors` as each other's opposite | the identifier of a block, the program counter, the opcode and the operands |
| `Registers` | `regOps` of a block simulation | every register number: the stack, the result register, the next number, the temporary map, the inputs of an operation |
| `Graph` | fifteen slots over `PVLoopNode`, `PVNestedLoopNode` and `PVSelectionNode`, every one a basic block | nothing; a node holds blocks and nothing else |
| `Annotations` | `params` and `outputs` of a type annotation | whether the method is for the GPU, the shader kind, the workgroup size, and the kind, type, name, count, location and built-in number |
| `Selectors` | `table` of the selector table, one mapping per selector | the two symbols a mapping holds, and the keys, which are selectors |
| `Types` | none | a work item is seven integers; `PVVec3` holds nothing |
| `Validation` | none | the words given to the validator, the exit code, the output of the binary |

`successors` and `predecessors` are the only pair of opposites in the package, and the test asserts
each names the other. The empty tags are not silence: `PVCompilerArchitectureTest class >>
classesThatDeclareNothing` names the eleven classes that hold no object of this project and says
why, a test asserts they declare nothing, and a second test asserts every class of the package is
either in a declaration table or in that list. A class added to the package fails that test, so the
choice to declare it is made on purpose rather than by omission.

ArchDoc gained one fix in the course of the tag, failing test first: `ArchDocChecker` read the slot
named by the role and stopped there, so a declaration on an accessor named unlike its slot — a
compiler exposing `regOps` as `registerOperations` — was passed over in silence. It now sends the
accessor when there is no slot of that name, and reads the slot first where there is one, so an
unbuilt cache still reads as absent rather than being built by the reading. `ArchDocBrokenSubject`
gained the case; `ArchDoc-Tests` is 124.

`PVCompilerArchitectureTest` is 12 green. Two design-review points were noted on the way and are
left for the review at the end of the slice: `PVLoopNode` and `PVNestedLoopNode` repeat
`preheaderBlock`, `headerBlock` and `exitBlock`, which `PVStructuredNode` could pull up; and the
register model carries registers, program counters and SPIR-V ids as bare integers in dictionaries
keyed by them, which is the primitive obsession the undeclared slots point at.

### 1.3 The component map — done, 2026-11-30

`PVCompilerRouteMap`, an `ArchDocComponentMap` subclass claiming `PharoVulkan-Compiler`, with six
components named for the question a reader arrives with. The classes are the whole package, checked
against it:

| Component | Classes |
|---|---|
| The seven stages | `PVKernelCompiler`, `PVBytecodeDecoder`, `PVCFGBuilder`, `PVStackSimulator`, `PVStructuredCFGRecognizer`, `PVTypeInferencer`, `PVSPIRVEmitter` |
| What the method says it is | `PVTypeAnnotation`, `PVParamAnnotation`, `PVOutputAnnotation` |
| The bytecode as read | `PVBytecodeBlock`, `PVBytecodeOp` |
| The register model | `PVRegisterOp`, `PVBlockSimulation`, `PVBlockSimulator` |
| The structured graph | `PVStructuredNode`, `PVLoopNode`, `PVNestedLoopNode`, `PVSelectionNode` |
| What a selector means on the GPU | `PVSelectorTable`, `PVSelectorMapping`, `PVVec3`, `PVWorkItem` |

That is 23 of the 24 classes of the package. `PVSpirvValidator` is claimed by no component on
purpose: it drives the external `spirv-val` binary and is not a stage of the route. The map's
`inspectionCoverage:` finding reports it as unmapped, which is the honest way to leave something
out — a reader sees the omission and its reason rather than a complete-looking picture.

`ManifestPharoVulkanCompiler` is left out as every manifest is: it is Pharo's own declaration
object. `ArchDocComponentMap >> claimedClasses` rejects it for us, so the map says nothing about it
and the coverage count is of the twenty-four classes that belong to the route.

#### What the unit came to

The map is `PVCompilerRouteMap` in `PharoVulkan-Documentation`, tag `Documentation`, with the six
components above as written. Its class comment states the complaint it answers — twenty-five boxes
of class names in the *Architecture* tab say nothing about what the compiler is — and names the one
class it leaves out.

The coverage the map answers, which the test reads off the *Coverage* view rather than off the
counting method, so that a class added to the package without a part moves a number a reader sees:

| Row | Count |
|---|---|
| claimed | 24 |
| mapped | 23 |
| unmapped | 1 |
| ambiguous | 0 |
| not loaded | 0 |

Three artefacts, and one consequence that was not foreseen:

- `PVDocumentationExamples class >> routeMapOfTheCompiler`, the one click that opens the altitude
  from the browser. It reaches the map through
  `(Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler') archDocComponentMap`, the same
  route as `checkerOfTheCompilerPackage` and for the same reason: `PharoVulkan-Examples` names no
  class of `PharoVulkan-Documentation`, so it keeps loading in an image where ArchDoc is absent.
- `PVCompilerArchitectureTest >> testTheRouteMapClaimsTheCompilerPackageAndMapsEveryStageOfIt`, the
  gate on the map itself: the package it claims, six components, `PVSpirvValidator` the one
  unmapped class, nothing ambiguous, nothing named that the image does not hold.
- `PVCompilerArchitectureTest >> testTheCoverageViewOfTheRouteMapCountsTwentyFourClassesWithOneUnmapped`,
  the view artefact of the cycle. The five views of a component map — *Components*, *Coverage*,
  *Diagram*, *Findings*, *Where to start* — are ArchDoc's and need no PharoVulkan code; what this
  unit owed was a test that they are built and say the right thing about *this* subject. All five
  build; the Roassal diagram among them.
- The consequence: `testEveryDeclarationOfTheCompilerPackageResolvesAndAgreesWithItsSamples` had
  asserted the checker's findings were empty, and `ArchDocChecker >> componentFindings` folds in
  what every map claiming the package says against itself. The deliberately unmapped validator is
  therefore a standing finding, and the gate now names that one explanation instead of expecting
  none. Any other finding still fails it, which is the property the gate was for.

The test helper `presenterOf:on:` is a copy of ArchDoc's own, deliberately: `ArchDocArtefactTest`
lives in `ArchDoc-Tests`, which the `documentation` group does not load — the ArchDoc baseline keeps
its suite in a `tests` group of its own. Only Pharo's `StInspectionContext` and `SpApplication` are
named here. A loop over the classes of `PharoVulkan-Documentation-Tests`, reading every method's
literal bindings, confirms no class of `ArchDoc-Tests` or `ArchDoc-Examples` is reachable from this
package.

`PVCompilerArchitectureTest` is 15 green, `PVArchitectureTest` 25 green, and `run_critics` is clean
on `PharoVulkan-Documentation` and `PharoVulkan-Documentation-Tests` — the one critique it did raise
was `PVDocumentation` itself sitting in no package tag, from unit 1.1, now tagged `Documentation`.

### 1.4 The entry points — done, 2026-11-30

`ManifestPharoVulkanCompiler class >> archDocEntryPoints`, answering the classes a newcomer reads
first, in order: `PVKernelCompiler`, then `PVBytecodeDecoder`, then `PVSPIRVEmitter`. The
*Where to start* tab puts them at the head of its table and marks them `declared`, so a reader can
tell a row the author chose from a row the score chose.

#### What the unit came to

`ManifestPharoVulkanCompiler class >> archDocEntryPoints` answers
`#( #PVKernelCompiler #PVBytecodeDecoder #PVSPIRVEmitter )`, with the reason in its comment: the
compiler runs the whole route and names every stage of it, the decoder reads the bytecode the route
starts from, the emitter writes the words it ends at, and what lies between those two ends is
understood once both are. It is a literal array on the manifest, where Pharo already keeps what a
package says about itself, so `PharoVulkan-Compiler` still names no class of the documentation
library — the declaration costs that package no dependency, exactly as the relation pragmas of unit
1.2 cost it none.

Nothing else was needed: `ArchDocModel >> entryPointNames` already finds the method by reflection,
`entryPointClasses` already drops a name the package does not define, `ArchDocChecker >>
unknownEntryPoints` already reports it as a finding, and `ArchDocReadingOrder` already heads its
table with the declared classes and marks them `declared`. The unit is a declaration and its gates.

Three tests, two of them views:

- `testTheCompilerPackageSaysWhereAReaderStarts` — the names declared, that each is a class of the
  package, and that the reading order puts those three first and calls them declared.
- `testTheWhereToStartViewOfTheCompilerPackageHeadsItsTableWithTheDeclaredThree` — the same read off
  the *Where to start* presenter of Pharo's own `Package`, by evaluating the Start column per row:
  `declared`, `declared`, `declared`, then empty. The tab a reader opens is the one the gate reads.
- `testTheExampleAnswersThePackageWhoseTabsSayWhereToStart` — the example below.

`PVDocumentationExamples class >> packageOfTheCompileRoute` answers
`Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler'`: the one click from the browser to
the package inspector, where ArchDoc's *Where to start* and *Architecture* tabs are. An example
answering Pharo's own object names no class of the documentation library, which is the third time
that route has been the answer in this slice.

The order as it now reads, which is the reading the declaration was for:

| Read | Node | Score | Reached by |
|---|---|---|---|
| 1 | `PVKernelCompiler` | 7801 | 0 (declared) |
| 2 | `PVBytecodeDecoder` | 5178 | 1 (declared) |
| 3 | `PVSPIRVEmitter` | 303564 | 6 (declared) |
| 4 | `CompiledMethod` | 79434 | 1 |
| 5 | `PVSelectorTable` | 36405 | 3 |

Row four is `CompiledMethod`, a Pharo class, in the graph because `PVKernelCompiler >> method`
declares it as a target. Telling a newcomer to read `CompiledMethod` fourth is noise, and it is
ArchDoc's behaviour rather than this project's: the graph holds the declared targets as well as the
classes of the package. Noted for ArchDoc — a reading order could weigh only the nodes the package
defines — and left alone here, since this unit changes no library.

`PVCompilerArchitectureTest` is 18 green, `PVArchitectureTest` 25 green, `run_critics` clean on the
manifest and on both documentation packages. The forty-five critiques of `PharoVulkan-Compiler` are
all pre-existing — the long methods of the emitter, the decoder's inherited protocol, and the
`Number` extensions — and none is on what this unit added.

### 1.5 The architecture test — done, 2026-11-30

`PVCompilerArchitectureTest` in `PharoVulkan-Documentation-Tests`, asking the checker rather than
restating it:

1. the checker's findings over `PharoVulkan-Compiler` are empty;
2. every declaration resolves to a class the image holds;
3. every declared opposite is reciprocal;
4. every class of the package that holds state is claimed by exactly one component, apart from the
   one deliberate omission, which is asserted by name;
5. every name in `archDocEntryPoints` is a class of the package;
6. the sample instances of the package do not contradict their own declarations.

#### What the unit came to

The one aggregate gate of unit 1.2 became seven tests: one per kind of fault the checker reports,
each asking the checker and none restating it, plus the aggregate that holds them together.

| Gate | Asks | Guard against a vacuous pass |
|---|---|---|
| `testEveryDeclarationOfTheCompilerPackageNamesAClassThisImageHolds` | `unresolvedRelations` | the model declares at least one relation |
| `testEveryDeclaredOppositeOfTheCompilerPackageIsReciprocal` | `missingOpposites` | the two sides of the control-flow pair are named |
| `testTheSampleInstancesOfTheCompilerPackageHoldWhatTheirClassesDeclare` | `sampleInstanceViolations` | the eight sample classes are named, and seven have declarations to check |
| `testNoClassOfTheCompilerPackageDeclaresStateOfItsOwnClassObject` | `classSideViolations` | the set of classes declaring `archClassRelations` is asserted empty, so the gate says why it is quiet |
| `testEveryEntryPointOfTheCompilerPackageNamesAClassOfIt` | `unknownEntryPoints` | the three declared names are asserted |
| `testEveryExampleTheReadingRunsCanRun` | `brokenExamples` | eight examples run and eight objects come back |
| `testEveryDeclarationOfTheCompilerPackageResolvesAndAgreesWithItsSamples` | `findings`, and the one expected coverage finding by name | the eight kinds are summed and compared with the aggregate |

Every gate asserts an empty answer, so each was broken on purpose to watch it bite, and the image
was restored and compared against `src/` afterwards:

- `PVSelectorTable >> table` retargeted at `#PVSelectorMappingNoSuchClass`: three tests failed —
  the resolution gate, the aggregate, and unit 1.2's table of what the selector tag declares.
- `PVBytecodeBlock >> predecessors` with its `opposite:` dropped: the reciprocity gate failed on
  its inventory, and unit 1.2's bytecode table with it.

The second break taught something about ArchDoc that the plan had wrong. `missingOpposites` raised
no finding for it: `ArchDocChecker >> isReciprocal:` asks whether the target declares a relation of
the named role pointing back, not whether it names the opposite in turn, and
`ArchDocCheckerTest >> testAnOppositeTheTargetDoesNotDeclareIsReported` asserts that on purpose —
its fixture has `child opposite: #children` where `children` names no opposite, and that is no
finding. So stating the opposite on both sides is this project's convention rather than ArchDoc's
rule, which is what the test comment now says, and the inventory assertion is what holds it. No
ArchDoc change: the library behaves as its own suite declares.

The eight counts the reading answers today, which is what the aggregate is the sum of:

| Kind | Count |
|---|---|
| `unresolvedRelations` | 0 |
| `missingOpposites` | 0 |
| `sampleInstanceViolations` | 0 |
| `classSideViolations` | 0 |
| `forbiddenDependencies` | 0 |
| `unknownEntryPoints` | 0 |
| `brokenExamples` | 0 |
| `componentFindings` | 1 — the deliberately unmapped `PVSpirvValidator` |

A helper `checker` on the test side builds that reading through
`PVDocumentationExamples checkerOfTheCompilerPackage`, so every gate reads what a reader clicking
the example reads, and the forbidden-dependency kind is quiet for the honest reason that
`ManifestPharoVulkanCompiler` forbids no package pattern — the project's layering rule is held by
`PVArchitectureTest`, one altitude up, where a rule about how packages may depend on each other
belongs.

Plan item 4 is held by unit 1.3's `testTheRouteMapClaimsTheCompilerPackageAndMapsEveryStageOfIt`:
exactly one component per class, the one deliberate omission asserted by name, nothing ambiguous.

`PharoVulkan-Documentation-Tests` is 24 green, and `PVCompilerTest` 96 of 97 — the one error is the
pre-existing `spirv-val was not found on PATH`, which has nothing to do with this unit.

### 1.6 The examples — done, 2026-11-30

`PVDocumentationExamples` in the existing `PharoVulkan-Examples`: one class-side
`<sampleInstance>` per documentation object — the component map, the project model of PharoVulkan,
the checker over the compiler package. Each rebuilds its object every call and asserts nothing.

#### What the unit came to

Seven examples, one per documentation object a reader opens, from the package down to one part of
it. Four were written by units 1.1 to 1.4 as those units needed them; this unit asked what the
class owed and wrote the three that were missing, each reached through a message on Pharo's
`Package`:

| Example | Answers | Tabs |
|---|---|---|
| `packageOfTheCompileRoute` | `Package` | 13 |
| `declarationsOfTheCompileRoute` | `ArchDocModel` | 5 |
| `checkerOfTheCompilerPackage` | `ArchDocChecker` | 5 |
| `declaredProjectOfTheCompilerPackage` | `ArchDocProjectModel` | 4 |
| `routeMapOfTheCompiler` | `PVCompilerRouteMap` | 9 |
| `componentOfTheSevenStages` | `ArchDocComponent` | 7 |
| `graphOfTheCompileRouteInParts` | `ArchDocGraph` | 7 |

The one missing route cost ArchDoc a method. There was no way to reach the declarations of a
package without naming `ArchDocModel`, which `PharoVulkan-Examples` may not do, so ArchDoc gained
`Package >> archDocModel` — the same shape and the same gate as `archDocChecker`, one altitude
below: the model reads the package, the checker reads the model and says what is wrong with it. Its
test is `ArchDocProjectTest >> testADocumentedPackageAnswersAModelOfItself`, and it reads
`ArchDoc-Examples` and not `ArchDoc-Core` for the non-empty case, because the library is read by
its fixtures rather than by pragmas on itself. `ArchDoc-Tests` is 125 green, committed at
`8491696`.

Three gates in `PVCompilerArchitectureTest`:

- `testEveryDocumentationObjectOfTheCompileRouteHasAnExampleThatAnswersIt` asserts the class of
  each of the seven answers, so an example quietly answering `nil` — which is what every one of
  these messages returns for a package no declared project claims — fails here rather than in a
  reader's inspector.
- `testTheViewsOfEveryDocumentationObjectOfTheCompileRouteBuild` builds all fifty tabs of the seven
  objects through the inspector's own context, Roassal diagrams included. A view raising on an
  empty collection or a nil fails here and not in front of a reader. The count is asserted, so an
  example answering an object with no tabs cannot pass.
- `testThePartAndTheGraphTheExamplesAnswerSayWhatTheMapDeclares` holds the two new objects to the
  map they read: the part holds the seven classes its row names in the row's order and nothing it
  cannot resolve, and the graph holds one node per part with eleven arrows lifted from the
  thirty-four declarations between their classes.

The class comment of `PVDocumentationExamples` now lists the seven with one line each, and states
again why none of them names an ArchDoc class: the package is loaded by the `examples` and `tests`
groups, which fetch no ArchDoc, so a class reference would break those loads. A scan of every
literal binding of every method of `PharoVulkan-Examples` confirms it — no class of any `ArchDoc`
package and none of `PharoVulkan-Documentation` is reachable from there.

`PharoVulkan-Documentation-Tests` is 27 green, and `run_critics` is clean on
`PVDocumentationExamples`, on `PVCompilerArchitectureTest` and on the new `Package` extension — the
four critiques of `Package` itself are Pharo's own and pre-existing.

### 1.7 The prose that points at the tabs — done, 2026-11-30

`doc/architecture.md` gains a short paragraph saying that the compiler package answers four tabs in
the inspector, and `CLAUDE.md` gains the two new package rows in its table. Neither restates what
the tabs draw: a diagram written out in Markdown is the drift this whole route exists to avoid.

#### What the unit came to

`doc/architecture.md` gained a section, *What the packages say about themselves*: where the
declarations live, how a reader opens them (inspect a package), which four tabs come from them —
*Where to start*, *Neighbours*, *Architecture*, *Components* — and which two are Pharo's own. It
says that every other code package answers three of the four, that *Components* needs a map
claiming the package, and that a package of Pharo answers none, decided by `PVDocumentation class
>> packagePrefix`. It names the map, the entry points, the test that holds them and the examples
class, and it draws nothing: the reason is written down in the section itself.

Counts corrected in both files, since the two packages of this slice made each of them wrong:
sixteen packages became eighteen (ten of code, eight of tests), and the twenty-two tests of
`PVArchitectureTest` became twenty-five, of which eighteen read one package's own methods. The
layer diagram was left as it is and the prose now says why — the documentation packages stand
outside the layering, no package of the project requiring them. `CLAUDE.md` gained the two table
rows, the `documentation` group in its list of groups, and a sentence on what
`PVCompilerArchitectureTest` holds.

One production change was needed, and it was written test first. `PVDocumentationTest` held every
capitalised name the document backticks to being a class of the *image*, so naming
`PVCompilerRouteMap` in `architecture.md` would have failed the gate in any image loaded with
`tests` and not `documentation` — which is every image that does not want ArchDoc. The gate now
also accepts a class the checkout defines, read from the names of the Tonel files under `src/`
(`classNamesTheCheckoutDefines`), so a package outside the loaded group can still be written about.
`testTheGateAllowsAClassTheCheckoutDefinesInAPackageThisImageNeedNotLoad` asserts the new rule
directly rather than through `architectureDocumentMayName:`, because this image holds the
documentation package as well and the whole chain would say nothing; it asserts the two names on
disk, denies a class of Pharo and denies one of the exempted names, whose list means the opposite
thing — absent everywhere.

`PharoVulkan-Tests` is 45 green, `PVDocumentationTest` 8 of them, and `run_critics` is clean on the
class.

## 4. Slice two — the order of a compile

### 2.1 The dependency, stated before it is made — done, 2026-11-30

`PharoVulkan-Compiler -> 'AlgoTrace-Core'` in `PVArchitectureTest class >> allowedDependencies`, and
AlgoTrace pinned in `BaselineOfPharoVulkan` at `github://rvillemeur/AlgoTrace:main/src` loading
`core`, in the commit that first needs it.

This is the cost of the emission route, and it is paid by every image that loads the `compiler`
group. It is worth saying plainly: seven production classes change for documentation's sake, and the
project's own rule is that image code changes only for a real bug.

It also needed the hard constraint in `CLAUDE.md` amended. That rule read "no third-party Pharo
packages" with no exception, and ArchDoc and AlgoTrace are exactly that. The rule was written to
keep the bindings dependency-free, not to rule out documenting the compiler, so on 2026-11-30 it was
amended rather than worked around: the exception is these two libraries and nothing else, ArchDoc is
reachable from `PharoVulkan-Documentation` alone, and none of `-Bindings`, `-SPIRV`, `-Core`,
`-Compute`, `-Graphics` or `-Generator` may name either library. `AlgoTrace-Core` names no
user-interface class, so the `compiler` group still loads in an image with no Spec and no Vulkan
driver. `PVArchitectureTest class >> allowedDependencies` is what holds the boundary; `CLAUDE.md`
only states it.

#### What the unit came to

The grant is narrower than the unit expected and it is written in two tables, not one.
`PVArchitectureTest class >> allowedExternalDependencies` is the table of what each package may name
from outside the project, and it now holds four entries: `AlgoTrace-Core` for
`PharoVulkan-Compiler` and for `PharoVulkan-Compiler-Tests`, and `AlgoTrace-Core` with
`ArchDoc-Core` for the two documentation packages. A package absent from that table may name no external package at
all, so the bound is stated by the table's silence as much as by its entries.

The baseline pins AlgoTrace at `github://rvillemeur/AlgoTrace:main/src` loading `core`, and four
packages require it: `PharoVulkan-Compiler`, `PharoVulkan-Compiler-Tests`,
`PharoVulkan-Documentation` and `PharoVulkan-Documentation-Tests`. Two gates hold the two tables
together — one refuses a grant the baseline does not declare, the other refuses a grant the package
does not really make — and both fired during the unit, once for a baseline entry that was missing
and once for grants written before the code that needed them. The second is the useful one: it
means a grant cannot be left behind after the code that justified it is gone.

`BaselineOfPharoVulkan project version projects` now answers `#('ArchDoc' 'AlgoTrace')`, and a gate
asserts exactly that, so a third external project cannot arrive unnoticed.

### 2.2 Emission through the dynamic variable, not an instance variable — done, 2026-11-30

The stages are sent class-side — `PVBytecodeDecoder decode:`, `PVStackSimulator
simulate:paramCount:`, `PVCFGBuilder buildBytecodeBlocks:` — and hold no tracer to send `phase:` to.
So the emission reads `AlgoCurrentTracer`, the dynamic variable, which is a null-object tracer unless
a recording is running. `PVKernelCompiler` wraps the compile in the recording, and no stage takes a
new parameter.

#### What the unit came to

No stage took a parameter and no stage holds a tracer. Each one sends `AlgoCurrentTracer value
phase:data:` as its last act before answering, which is a single message send to a null object when
no recording is running.

Three emissions needed more than a line, and each one taught the same thing: the emission has to
describe the route as it is, not as a reader would like it to be.

- `PVCFGBuilder class >> buildBytecodeBlocks:` answers early when there are no bytecode operations.
  The degenerate path emits too, with an empty array, because a reader of a recording has to see
  that the stage ran and found nothing rather than see the stage missing.
- `PVStructuredCFGRecognizer class >> recognizeFrom:` emits `nil` when it recognises nothing. That
  is the shape of the refusal the compiler then signals, so it belongs in the recording.
- `PVSPIRVEmitter` serialises in six places — the compute kernel and its three control-flow shapes
  through `finishComputeMain:interfaces:`, the generic kernel, the two shader kernels and the two
  selections. Rather than six emissions, all six tails now answer through one new method,
  `emitted:`, which emits and answers its argument. One funnel, and a seventh route added later
  cannot forget to emit.

The type map is emitted with `phase:dataBlock:` and a `copy`, built only while a recording runs. One
inferencer accumulates across the blocks of a structured kernel, so a reader handed the map itself
would see the last state of the compile in every step of the recording.

### 2.3 The phases — done, 2026-11-30

One `within:data:do:` per stage, with the data the stage produced:

| Phase | Data |
|---|---|
| `#bytecodeDecoded` | the bytecode operations |
| `#registersSimulated` | the register operations |
| `#typesInferred` | the type map |
| `#blocksBuilt` | the basic blocks |
| `#structureRecognised` | the structured nodes |
| `#instructionsEmitted` | the SPIR-V words |

#### What the unit came to

The table above is right about which phase carries what, and wrong about `within:data:do:`: every
stage emits a flat `phase:data:`, so the recording is a list of ten steps and not a tree. Nesting
would have claimed a containment the route does not have — the stages are sent one after another
from `decode` and from the target selector, not one inside the next.

It is also wrong about the count. A recorded compile of the clamp kernel emits ten steps over six
phases, because `#typesInferred` stands five times: once for the parameters and once per basic block
of the structured kernel. That is the route's own shape, and the first driving test was written
expecting six steps and corrected to the ten the compiler really emits. The gate asserts both the
full sequence and the sequence with `#typesInferred` removed, so the five-fold inference is pinned
as a fact and the five other stages are pinned as a single pass each.

### 2.4 The recorded run, kept as a fixture — done, 2026-11-30

`PVCompileRecording` in `PharoVulkan-Documentation`: the declared phase list, a note for each, and
the fixture rows of one real compile. The run is
`PVCompilerExamples class >> compilerOfTheClampKernel` —
`PVKernelCompiler new; method: (PVKernelExamples >> #clampNegatives:data:out:); compile` — which
crosses all seven stages: `decode` runs five of them and the compute target runs the recogniser and
the emitter. It needs no device.

A reader of the documentation instruments nothing: the fixture is what the tab reads.

#### What the unit came to

`PVCompileRecording` takes whatever compiled method it is handed, so `PharoVulkan-Documentation`
names no kernel: the clamp kernel lives in `PharoVulkan-Compute`, and a recording that named it
would have made the documentation package depend on the compute path. That fault was found by the
dependency gate, not by reading.

The prose lives on its class side, as six `<algorithmPhase:order:>` notes, one per stage of the
route. It is declared here and not in `PharoVulkan-Compiler` because the stages emit and the
explaining is this package's work; a reader of a trace is shown the notes because the recording
makes itself the subject of the recording.

`#rows` answers the phase and the *shape* of what each stage produced — `'20 Array'`,
`'10 Dictionary'`, `'PVSelectionNode'`, `'748 ByteArray'` — never the objects. Register numbers and
SPIR-V ids are integers nobody checks by eye, while the count of them is the fact that changes when
a stage changes. `fixtureRowsOfTheClampKernel` pins ten such rows of one real compile, and the
*Fixture* tab shows pinned against now with a verdict per row, so a reader sees what moved without
running a test.

The example reaches the recording through a new extension, `CompiledMethod >> pvCompileRecording`,
in `PharoVulkan-Documentation`. `PharoVulkan-Documentation-Tests` requires `PharoVulkan-Examples`,
so an example naming a class of `PharoVulkan-Documentation` would close a loop; the message on
Pharo's own `CompiledMethod` is the same route the ArchDoc examples already take through `Package`.

Committed as `d8fa304`.

### 2.5 The tab — done, 2026-11-30

An *Order* tab on `PVKernelCompiler`, beside the *Pipeline* tab that already reads the seven stages
out of the syntax tree of `decode`. *Pipeline* says what the stages are; *Order* says what they did,
in order, with what each one produced and the source line that emitted it.

#### What the unit came to

*Order* is a four-column table: the step number, the phase, what the stage produced and the line of
code the emission came from, which AlgoTrace carries as the step's emission. *Pipeline* reads the
stages out of the syntax tree of `decode` and says what they are; *Order* reads a run and says what
they did.

The run is recorded when the tab opens, on a compiler of the inspected compiler's own class and
never on the inspected one. A compile fills in the annotation, the register operations, the type map
and the blocks, so recording on the inspected object would change what a reader is looking at merely
because they opened a tab. The gate asserts that: it opens the tab on a compiler that has not run
and then finds all four instance variables still `nil`.

The tab reads no prose, because `PharoVulkan-Compiler` may not name the documentation package where
the notes live. A reader who wants the prose opens a `PVCompileRecording`, and the class comment of
the recording says so.

`compilerOfTheClampKernelBeforeItRuns` is the example: one click gives a compiler holding the kernel
and nothing else, so *Pipeline* with no state beside its stages and *Order* with a whole run can be
read side by side.

Committed as `81c52ce`.

### 2.6 The gate — done, 2026-11-30

Two assertions, both cheap and both device-free, so they stay in the normal suite:

1. the run recorded again equals the fixture, row for row — a stage that stops emitting, or emits in
   a new order, fails here;
2. the SPIR-V words emitted with recording on equal the words emitted with it off — the
   documentation may not change what the compiler produces.

#### What the unit came to

Both assertions exist and both are device-free.

`PVCompileRecordingTest >> testACompileRecordedNowAnswersTheRowsTheFixturePins` is the first: it
compares a recording made now against `fixtureRowsOfTheClampKernel`, row for row. A stage that stops
emitting, emits in a new order or produces a different count of anything fails there.

`PVCompilerTest >> testRecordingACompileDoesNotChangeTheWordsItEmits` is the second: the words a
recorded compile answers equal the words `PVCompilerExamples compilerOfTheClampKernel` answers with
no recording running, and the data of the last step equals them too. The documentation may not
change what the compiler produces, and this is the assertion that says so.

Two more gates were added beside them. `testTheDeclaredPhasesAreTheStagesOfTheRouteInOrder` holds
the six notes to the order a compile passes through them;
`testEveryStepOfARecordedCompileLandsOnADocumentedPhase` asks the trace for its undocumented phases
rather than comparing two lists of names by hand, so a phase emitted with no note fails whichever
side was forgotten.

### 2.7 Closing the slice — done, 2026-11-30

`run_critics` on every class the slice touched. MuTalk limited to those classes, against a clean
Iceberg checkout, with the score recorded before and after the test review. Commit at each green
step.

#### What the unit came to

Critics are clean on `PVCompileRecording`, `PVCompileRecordingTest`, `PVKernelCompiler`,
`PVCompilerExamples`, `PVDocumentationExamples`, `PVCompilerArchitectureTest` and the
`CompiledMethod` extension. `PVCompilerTest` still reports `ReExcessiveMethodsRule`, which it reported before this
slice and which three more tests do not make worse.

MuTalk needed a clean checkout and the checkout was not clean: `SpvValidator >> validate:` held an
uncommitted change of `#trimmed` to `#trimBoth`, made before this slice. It was committed on its own
as `28469ad` rather than folded into the slice, and nothing it answers changes.

Two things about MuTalk itself are worth writing down, because both made the numbers lie:

- **The default test selection reports healthy code as dead.** The coverage-based strategy gave
  `PVCompileRecording` a score of 30 and left 42 mutants of `fixtureRowsOfTheClampKernel` alive,
  including the one that empties the method. Emptying it by hand fails two tests at once, so the
  mutants were never really evaluated against the tests that kill them.
  `MTAllTestsMethodsRunningTestSelectionStrategy` gives 72 on the same code. Believe the second
  number, and hand-stub before believing any low one.
- **The default test filter drops the slowest tenth of the suite.** `MTAnalysis` builds a
  `MTCompositeTestFilter` of `MTRedTestFilter` and an `MTTimeTestFilter` at the ninetieth
  percentile. The Order tab's gate records a whole compile, so it is in that slowest tenth and was
  filtered out — the three compiler methods scored 0 with every mutant alive. With
  `testFilter: MTRedTestFilter new` they score 47. A test that is slow because it does the real work
  is exactly the test a mutation run must keep.

The scores, before and after the test review, both with all tests run against each mutant and the
red-test filter alone:

| Mutated | Before | After |
|---|---|---|
| `PVCompileRecording`, 453 mutants | 72 | 72 |
| `recordedCompile`, `inspectorOrder:`, `inspectorOrderContext:` of `PVKernelCompiler`, 74 mutants | 47 | 82 |

The review added four assertions and split one test in three. `verdictBetween:and:` is asked for all
four of its answers by name, `shapeOf:` and `rowDescription:` for a collection, a plain object,
nothing recognised and a missing row, and both tabs are read cell by cell through their own columns
rather than by recomputing what the columns would say. `inspectorOrderContext:` is asked both ways.
`PVCompileRecording` stays at 72 because its remaining survivors are the prose of the six phase
notes — 77 of the 125 — which only pinning the text would kill, and pinning documentation prose in a
test buys nothing. The rest are column widths.

The stages themselves were not mutated. `PVSPIRVEmitter` alone is a thousand-mutant run against a
suite that compiles kernels, the emission added to each stage is one message send that the
words-equal gate already pins, and the plan's rule is that a mutation run says something about the
work in hand or is not worth its time.

Two gates of `PVCompilerArchitectureTest` pinned the compiler package at eight examples and are now
pinned at nine, because `compilerOfTheClampKernelBeforeItRuns` is a second compiler: *Pipeline* with
no state beside its stages and *Order* with a whole run, both one click away.

Committed as `a813f1a`, with the plan, `doc/architecture.md` and `CLAUDE.md` in `19ba06c`.

#### Where the slice leaves the suite

| Suite | Tests |
|---|---|
| `PVCompilerTest` | 101 |
| `PVCompileRecordingTest` | 8 |
| `PVCompilerArchitectureTest` | 27 |
| `PVArchitectureTest` | 29 |
| `PharoVulkan-Compiler-Tests` | 114, one erroring on `spirv-val was not found on PATH` |
| `PharoVulkan-Documentation-Tests` | 35 |
| `PharoVulkan-Tests` | 49 |

## 5. Slice three — the map of the SPIR-V builder

Written on 2026-12-02, after the interview that settled it.

Slice three is slice one again, over `PharoVulkan-SPIRV` instead of `PharoVulkan-Compiler`. It
closes the hole decision 7 acknowledged: the *Neighbours* tab of the compiler drew an edge to a
package with no pictures behind it, and now there are pictures behind it.

The package is bigger and shaped differently from the compiler. Forty-three classes, forty-two once
the manifest is set aside, where the compiler has twenty-five. Sixty-seven instance variables,
fifty-three of them with a reader. Twelve of the classes hold no state at all: they are the
`Constants` tag, one class per enumeration of the specification. So the slice declares less per
class than slice one did and says more about what declares nothing.

The order is the five package tags, one commit each: `Builder`, `Types`, `Emitter`, then
`Exceptions` and `Validator` together, then `Constants`, which declares nothing.

### 3.1 The declarations, one commit per tag — done, 2026-12-02

A pragma on the reader where there is a reader, a class-side `archRelations` table where there is
none. Thirty-three declarations over eighteen classes.

#### What the `Builder` tag came to

Twenty declarations, committed as `e54a569`:

| Class | Role | Multiplicity | Target | Opposite |
|---|---|---|---|---|
| `SpvBuilder` | `module` | one | `SpvModule` | |
| `SpvBuilder` | `currentBlock` | one | `SpvBlock` | |
| `SpvModule` | `typeRegistry` | one | `SpvTypeRegistry` | `module` |
| `SpvModule` | `constantPool` | one | `SpvConstantPool` | `module` |
| `SpvModule` | `functions` | many | `SpvFunction` | `module` |
| `SpvModule` | `globalVariables` | many | `SpvGlobalVariable` | |
| `SpvModule` | `decorations` | many | `SpvAnnotation` | |
| `SpvFunction` | `module` | one | `SpvModule` | `functions` |
| `SpvFunction` | `blocks` | many | `SpvBlock` | `function` |
| `SpvFunction` | `returnType` | one | `SpvType` | |
| `SpvFunction` | `functionType` | one | `SpvFunctionType` | |
| `SpvFunction` | `parameters` | many | `SpvInstruction` | |
| `SpvBlock` | `function` | one | `SpvFunction` | `blocks` |
| `SpvBlock` | `instructions` | many | `SpvInstruction` | |
| `SpvBlock` | `terminator` | one | `SpvInstruction` | |
| `SpvGlobalVariable` | `type` | one | `SpvPointerType` | |
| `SpvTypeRegistry` | `module` | one | `SpvModule` | `typeRegistry` |
| `SpvTypeRegistry` | `types` | many | `SpvType` | |
| `SpvConstantPool` | `module` | one | `SpvModule` | `constantPool` |
| `SpvConstantPool` | `constants` | many | `SpvInstruction` | |

The last four are the two tables: `SpvTypeRegistry` and `SpvConstantPool` are interned by the module
and exposed through it, and neither answers a reader for what it holds, so the declarations are
class-side `archRelations` rows.

Three two-way holdings are declared, and this is where they are: a module and its registry, a module
and its pool, a module and its functions, a function and its blocks. A relation whose opposite only
one side states makes the graph say two different things depending on which end a reader starts
from, so the gate asserts reciprocity on every declared opposite.

#### What the `Types` tag came to

Eleven declarations, committed as `935a4ea`:

| Class | Role | Multiplicity | Target |
|---|---|---|---|
| `SpvType` | `module` | one | `SpvModule` |
| `SpvArrayType` | `elementType` | one | `SpvType` |
| `SpvRuntimeArrayType` | `elementType` | one | `SpvType` |
| `SpvVectorType` | `componentType` | one | `SpvType` |
| `SpvCooperativeMatrixType` | `componentType` | one | `SpvType` |
| `SpvCooperativeMatrixType` | `shape` | one | `SpvCooperativeMatrixShape` |
| `SpvFunctionType` | `returnType` | one | `SpvType` |
| `SpvFunctionType` | `paramTypes` | many | `SpvType` |
| `SpvStructType` | `memberTypes` | many | `SpvType` |
| `SpvPointerType` | `baseType` | one | `SpvType` |
| `SpvMatrixType` | `columnType` | one | `SpvVectorType` |

`module` is declared once, on `SpvType`, and not on each of the thirteen subclasses.
`ArchDocRelation class >> instanceDeclarationsOf:` reads a class's own methods and not the inherited
ones, so one declaration on the superclass draws one arrow where thirteen would draw thirteen
parallel arrows saying the same thing.

The last four are class-side tables again: a composite type is asked for its id, not for the types
it was built from.

`SpvBoolType`, `SpvVoidType`, `SpvFloatType`, `SpvIntType` and `SpvCooperativeMatrixShape` declare
nothing. They are described by numbers alone — a width, a signedness, three dimensions.

#### What the `Emitter` tag came to

Two declarations, committed as `61d2a71`. `SpvModuleEmitter >> module` carries the pragma: it is the
front door a caller builds around a module and asks for words. `SpvSerializer` holds the module too
and exposes it through nothing, so its row is a class-side table.

`SpvSerializer >> words` is left undeclared on purpose. It is a stream of 32-bit integers, and it is
the output of the whole package rather than an object inside it.

#### What the `Exceptions`, `Validator` and `Constants` tags came to

Nothing to declare, which is the point of the commit. Twenty-four classes of the package hold no
object of this project, and `PVSpirvArchitectureTest class >> classesThatDeclareNothing` names all
twenty-four with the reason, committed as `d248b6f`:

- the twelve constant classes, which hold no state at all;
- `SpvInstruction`, `SpvAnnotation`, `SpvDecorate` and `SpvMemberDecorate`, which hold integers by
  the time they exist;
- `SpvBoolType`, `SpvVoidType`, `SpvFloatType`, `SpvIntType` and `SpvCooperativeMatrixShape`;
- `SpvValidationError`, which holds the output of the external binary as a string, and
  `SpvValidator` and `PVTypeError`, which hold nothing.

Two gates hold the list: every class in it declares nothing, and every class of the package is
either in a declaration table or in it. Eighteen declaring and twenty-four not is forty-two, the
package less its manifest. Struck from the list, `SpvValidator` is reported by name, so the gate
bites.

### 3.2 The component map — done, 2026-12-02

`PVSpirvBuilderMap`, an `ArchDocComponentMap` subclass claiming `PharoVulkan-SPIRV`, with seven
components in the order a module is made, committed as `088e496`:

| Component | Classes |
|---|---|
| The module being built | `SpvModule`, `SpvBuilder`, `SpvBlock`, `SpvFunction`, `SpvInstruction`, `SpvGlobalVariable` |
| What a word is decorated with | `SpvAnnotation`, `SpvDecorate`, `SpvMemberDecorate` |
| The types SPIR-V has | `SpvType` and its thirteen subclasses, with `SpvCooperativeMatrixShape` |
| Kept once, found by shape | `SpvTypeRegistry`, `SpvConstantPool` |
| The words that leave | `SpvSerializer`, `SpvModuleEmitter` |
| The numbers the spec fixes | the twelve constant classes |
| What goes wrong | `SpvValidator`, `SpvValidationError`, `PVTypeError` |

Coverage is total here, where the compile route leaves `PVSpirvValidator` unmapped on purpose. The
classes that would be left out are the twelve constant classes, two fifths of the package, which a
reader meets in every line that emits an instruction: one part that names them says more than twelve
coverage findings would.

Two parts are not steps of the making — the constants and the errors — and the map says so in its
class comment rather than inventing an order for them.

The coverage the test reads off the *Coverage* view, not off the counting method:

| Row | Count |
|---|---|
| claimed | 42 |
| mapped | 42 |
| unmapped | 0 |
| ambiguous | 0 |
| not loaded | 0 |

The graph the map draws is seven nodes and fourteen edges, lifted from the thirty-three declarations
between their classes.

### 3.3 The entry points — done, 2026-12-02

`ManifestPharoVulkanSPIRV class >> archDocEntryPoints` answers `#( #SpvModule #SpvInstruction
#SpvSerializer )`, committed as `603541e`. The module is what everything is added to and what the
words are written from, the instruction is what every addition becomes, and the serializer turns the
module into the sections of a binary in the order the specification fixes.

`SpvBuilder` is left out although it is the class a caller touches first. It is a convenience over
the module, and a reader who has met the module and the instruction reads it without help.

A pragma-free literal array on the manifest, as in slice one, so the package still names no class of
the documentation library. Three gates: the names are classes of the package, the reading order puts
them first and marks them declared, and the *Where to start* tab a reader opens heads its table with
them while the fourth row, chosen by the score, is marked with nothing.

### 3.4 The architecture test — done, 2026-12-02

`PVSpirvArchitectureTest` in `PharoVulkan-Documentation-Tests`, the seven gates of unit 1.5 over
this package, committed as `e81e6db`:

| Gate | What it holds |
|---|---|
| declarations resolve | no declaration names a class the image does not hold, and the model's relations are not empty |
| opposites are reciprocal | every declared opposite is declared from both ends |
| each tag's table | the twenty, eleven and two rows, read back from ArchDoc |
| nothing is undeclared by omission | every class is in a table or in `classesThatDeclareNothing` |
| the samples agree | the seven objects the reading builds hold what their classes declare |
| no class-object state | nothing declares `archClassRelations` |
| the aggregate | the eight kinds of finding sum to the aggregate, and the aggregate is empty |

The class-object gate is the one worth reading twice. Seven classes of this package answer a
class-side `archRelations` table, and none of them declares state of its class object:
`archRelations` declares instance state that no accessor exposes, `archClassRelations` declares what
the class object itself holds. The gate is quiet because there is nothing to check, and says so, so
that the day a class of this package caches something of its own it starts biting without being
rewritten.

### 3.5 The examples — done, 2026-12-02

Six examples in the existing `PVDocumentationExamples`, committed as `ba66c07`: the package itself,
its declarations, the reading of them, the map, one part of the map and the graph the map draws. No
project model among them — the project is `PharoVulkan`, not a reading of this package, and the
compiler's example already answers it.

Every one reaches its object through Pharo's package organiser, so `PharoVulkan-Examples` still
names no class of ArchDoc or of `PharoVulkan-Documentation` and still loads in the `examples` and
`tests` groups, which fetch neither.

The reading names three holders of examples and not four. `SpvValidatorExamples` runs the external
`spirv-val` binary, and a reading may not depend on a binary that may be absent — the same rule that
made the compiler's checker name one holder of ten. Seven live objects come back, which is what
makes the sample half of every other gate real.

Two gates: the class of the object every example answers, and every tab of every one of them built
through the context the inspector uses — forty-six tabs over six objects, the Roassal diagrams
among them.

### 3.6 The prose — done, 2026-12-02

This section. Decision 7 said that until `PharoVulkan-SPIRV` had a slice of its own the
*Neighbours* tab of the compiler drew an edge to a package with no pictures behind it; that is no
longer true.

#### What the slice did not build

- No AlgoTrace recording of serialization. The compile recording of slice two already covers the
  stage that calls the serializer, and a second recording was deferred until the first proves too
  thin.
- No new reader on any class. Where a slot has no accessor it is declared in a class-side table, so
  the declarations added no API.
- No behaviour change of any kind, and no new row in `allowedDependencies` or in the baseline:
  a pragma and a symbol are literals, and the map names its package by string.

#### What the design review came to

One point, and it was in the tests rather than in the code: `PVCompilerArchitectureTest` and
`PVSpirvArchitectureTest` each held their own copy of `declarationRowsOf:`,
`assertDeclarationsAre:`, `oppositeOf:in:` and `presenterOf:on:`, identical in both. Pull Up
Method into a new abstract `PVArchDocReadingTest`, which declares `checker`,
`allDeclarationTables` and `classesThatDeclareNothing` as the hooks a subclass answers. The
declaration tables stayed on each subclass: they are the prose of one package. No test body was
changed and no test was moved, and both classes run the gates they ran before.

Three points were diagnosed and declined, with the reason: `SpvModule` reports
`ReExcessiveVariablesRule` and the declarations make its five held collaborators visible, but
Extract Class needs a behaviour reason and there is none; `SpvOpcode class` reports
`ReExcessiveMethodsRule` and is one constant per opcode by design; and the two `components`
methods of the two maps are alike in shape only, where `ArchDocComponentMap` is already the
abstraction. Both critiques predate this slice.

Three gates keep the same selector in both classes and could be pulled up as well —
`testEveryExampleTheReadingRunsCanRun`, `testTheClassesThatHoldNoObjectOfThisProjectDeclareNothing`
and `testThePartAndTheGraphTheExamplesAnswerSayWhatTheMapDeclares`. Renraku says so, with
`ReMissingSubclassResponsibilityRule` on the superclass. Doing it means moving test methods, which
the cycle's refactor step forbids, so it is left to a test review and the three critiques stand on
`PVArchDocReadingTest` with this as their reason.

#### Where the slice leaves the suite

| Suite | Tests |
|---|---|
| `PVSpirvArchitectureTest` | 20 |
| `PVCompilerArchitectureTest` | 27 |
| `PVArchitectureTest` | 29 |
| `PharoVulkan-SPIRV-Tests` | 37 |
| `PharoVulkan-Documentation-Tests` | 55 as an actual `TestSuite`; a package-level runner call reports 102, because it asks the abstract `PVArchDocReadingTest` too and that answers its subclasses' suites |
| `PharoVulkan-Tests` | 49 |

## 6. Acceptance, per unit

No unit is done until all of this holds — the five artefacts of the project's cycle, plus the two
gates that make them loadable:

1. the failing test was written first and was seen to fail;
2. the smallest code that passes it is in the image, and the suite is green;
3. the duplication the green step introduced is gone, and the names say what the code means;
4. a class-side `<sampleInstance>` example exists in `PharoVulkan-Examples`, rebuilding its object
   every call, asserting nothing, runnable with one click;
5. a custom `inspector<Name>: aBuilder` view exists, taking the builder, mutating nothing, asking
   the real rule rather than restating it;
6. `run_critics` is clean on every class the unit touched;
7. the dependency the unit introduced is in `allowedDependencies` and in the baseline, in the same
   commit;
8. the `documentation` group still loads in an image with no `libvulkan.so.1`.

`PharoVulkan-Documentation-Tests` and `PVArchitectureTest` must be green at the end of every unit,
and `ArchDoc-Tests` at the end of any unit that touches ArchDoc.

The aggregate PharoVulkan suite is never run in the image: the device test classes run alone and
forked, after a commit.

## 7. Deferred, with the condition that would start it

- **`PharoVulkan-SPIRV` declarations.** Done, 2026-12-02, as slice three in §5.
- **`PharoVulkan-Bindings`.** 146 classes of generated uFFI structures. Start it only if a reader
  asks for it: a declaration per generated class is a maintenance cost the generator would have to
  carry.
- **The graphics and device route.** Needs a driver, opens windows, and has taken the image down
  before. Document it only with a recording made outside the suite.
- **A second recorded run** — the tiled matmul, which has loops the clamp kernel has not. Start it
  when the clamp recording proves too thin to explain the recogniser.
