# PharoVulkan — CLAUDE.md

## Project overview

PharoVulkan is a Vulkan binding and DSL for Pharo Smalltalk. It has two goals:
(1) expose the full Vulkan API via uFFI, with no third-party Pharo package but the two
documentation libraries the coding conventions below allow, and
(2) provide a DSL that compiles Pharo methods to SPIR-V, targeting both compute
(AI/ML) and graphics workloads. SDL2 surface creation extends OSWindow via the
existing `OSSDL2BackendWindow` infrastructure.

## Current state

Phases 1 to 7, the graphics items G-0 to G-6, `DEFECTS-PLAN.md`, `LAYOUT-PLAN.md`,
`PACKAGE-PLAN.md`, `doc/LETTER-F-PLAN.md`, `doc/TEXTURED-F-PLAN.md`, `doc/REGISTRY-GATE-PLAN.md`,
`doc/GENERATOR-PLAN.md`, `doc/LIT-F-PLAN.md` and `doc/CAMERA-PLAN.md` are all done. The suite is 1073
tests over seventeen concrete test classes.
`doc/REVIEW-PLAN.md` holds the first architecture and code review; all twelve of its points are
done, and each section records what was decided and how it was verified. `doc/REVIEW-2-PLAN.md`
holds the second review, run after the package split: all eight of its points are done and recorded
the same way.

`prompt.md` holds the original phase specs; `PACKAGE-PLAN.md` holds the package split and the
rules it set.

## Package layout

Eighteen packages: ten of code, eight of tests. Source layout `src/<PackageName>/` in Tonel
format. Iceberg manages commits of `src/` — do not use git directly for it.

| Package | Classes | Purpose |
|---|---|---|
| `PharoVulkan-Bindings` | 162 | Vulkan uFFI bindings: commands, structures, handles, the named constant classes (tag `Constants`), `VkResult` and `VkError`. `VkBindingGenerator` writes them from `vk.xml`, in the protocol `generated`; what is in any other protocol is written by hand |
| `PharoVulkan-SPIRV` | 45 | SPIR-V binary builder: module, builder, types, constant pool, serialiser, validator, `PVTypeError` |
| `PharoVulkan-Compiler` | 25 | Pharo bytecode → SPIR-V in seven stages (tag `Pipeline`), the DSL selector table, and the `spirv-val` wrapper |
| `PharoVulkan-Core` | 18 | Vulkan lifecycle: instance, physical device, device, queue, buffer, memory, command pool and buffer, shader module, pipeline layout |
| `PharoVulkan-Compute` | 19 | Compute path: descriptor layout and pool, compute pipeline, kernel runner, cooperative matrix, benchmarks, and the two abstract superclasses of the hand-built kernels (`PVSpirvKernel`) and of the runs that allocate their buffers around a dispatch (`PVDeviceRun`) |
| `PharoVulkan-Graphics` | 65 | Graphics path: surface, swapchain, render pass, framebuffer, graphics pipeline, offscreen targets with the `PVPixelRule` each render is held to, the scenes under `PVVertexScene`, the solid letter F with its matrix and its shaders under `PVLetterFDrawing`, the textured F with its image, sampler, checkerboard and descriptors (tag `Textures`) and the inverse projection its gates predict through, the lit F, whose drawing pushes a second matrix for its normals, the circle of lit letters seen through a `PVCamera`, drawn in one instanced call and steered by the mouse in one of its three windows, and the SDL2 integration (tag `SDL2`) |
| `PharoVulkan-Generator` | 15 | Reads `vk.xml` and writes the bindings (`VkBindingGenerator`), reads `spirv.core.grammar.json` and writes the SPIR-V builder; `VkRegistryTest` reads `vk.xml` through its parser. Dev time only, outside `default`, loaded by `examples` |
| `PharoVulkan-Examples` | 28 | One `<Subject>Examples` class per subject, holding the `<sampleInstance>` examples the inspector views and the tests read |
| `PharoVulkan-Documentation` | 4 | This project's architecture declared to ArchDoc and the prose of its compile route: `PVCompilerRouteMap`, which cuts `PharoVulkan-Compiler` into six parts in the order a compile passes through them, `PVSpirvBuilderMap`, which cuts `PharoVulkan-SPIRV` into seven parts in the order a module is made, `PVDocumentation`, the project declaration that turns the four ArchDoc tabs on for every package whose name shares this project's prefix, and `PVCompileRecording`, one recorded compile of one kernel method with a note per phase and the fixture rows of a real run. It also extends Pharo's `CompiledMethod` with `pvCompileRecording`, so an example can build a recording without naming a class of this package. In the `documentation` group alone |
| `PharoVulkan-Inspector` | 1 | `PVFactRow`, one line of the two-column fact table every inspector view of this project shows, and the one declaration of that table. Depends on nothing, so every other package may require it |

| Test package | Test classes | Fixtures |
|---|---|---|
| `PharoVulkan-Bindings-Tests` | `VkBindingsTest` (341), `VkBindingGeneratorTest` (23), `VkRegistryTest` (11) | `VkRegistryResource` |
| `PharoVulkan-SPIRV-Tests` | `SpvBuilderTest` (42) | — |
| `PharoVulkan-Compiler-Tests` | `PVCompilerTest` (135), `PVSpirvValidatorTest` (33) | `PVBoundParamFixture`, `PVCfgShapeFixture`, `PVMissingToolValidatorStub`, `PVUninferableTypeFixture` |
| `PharoVulkan-Core-Tests` | `VkCoreTest` (75) | `PVQueueFamilyStub` |
| `PharoVulkan-Compute-Tests` | `PVComputeTest` (66) | `PVNoSubgroupArithmeticStub` |
| `PharoVulkan-Graphics-Tests` | `PVGraphicsTest` (215), `VkImageTest` (28) | `PVFailingTriangleSceneStub`, `PVRecordingContextStub`, `PVRecordingWindowStub`, `PVClosingSceneStub`, `PVRefusingVulkanWindowStub`, `PVRecordingCommandBufferStub`, `PVFrameDataSceneStub` |
| `PharoVulkan-Documentation-Tests` | `PVCompilerArchitectureTest` (27), `PVSpirvArchitectureTest` (20), `PVCompileRecordingTest` (8), under the abstract `PVArchDocReadingTest`, which holds the four helpers both readings ask ArchDoc with and no test of its own | — |
| `PharoVulkan-Tests` | `PVArchitectureTest` (29), `PVDocumentationTest` (8), `PVExamplesTest` (7), `PVFactRowTest` (5) | `PVNestedBlockReferenceFixture` |

A test package is named for the package it covers and ends in `-Tests`, which is what Pharo's
tools and Renraku's `ReTestClassNotInPackageWithTestEndingNameRule` expect. Its `Tests` tag holds
test classes and its `Fixtures` tag holds the stubs those tests build.

The class counts are what `package definedClasses size` answers, so a manifest class counts. The
test counts are `testSelectors size` asked of each concrete class, which is the figure that does not
double-count an abstract `TestCase` through its subclasses; `PVArchDocReadingTest` is the one
abstract class here, which is why seventeen classes carry the 1073 tests and the table names seventeen.

### Which package may depend on which

This file does not say. `PVArchitectureTest class >> allowedDependencies` does, with one entry per
package, and twenty-nine tests hold both the code and the baseline to it: eighteen read each
package's own methods — `package methods`, so extension methods on base classes are read too —
four check the table against the organiser, against what the code really references and against
`BaselineOfPharoVulkan`, one proves the scan finds a reference planted inside three nested blocks,
one holds every class comment of the project to CR-only line endings, and one holds every method to
naming the capability and the memory models it passes to `addCapability:` and
`setAddressingModel:memoryModel:` rather than writing their numbers. What a package may name from
*outside* the project is a second table, `allowedExternalDependencies`, and four more tests hold it:
a package absent from it may name no external package at all, a grant must be one the package
really makes, a grant must be declared in the baseline, and the external projects the baseline
requires must be exactly `ArchDoc` and `AlgoTrace`.
`PVDocumentationTest` holds `doc/architecture.md` to the image — a capitalised name it backticks
must be a class of the image, a class the checkout defines in a package this image did not load, a
class variable, a package, or one of the names the class side says the image must not hold — and
`PVExamplesTest` holds the inspector views and the `<sampleInstance>` examples to their shape; both
skip in an image with no checkout. `PVCompilerArchitectureTest` and `PVSpirvArchitectureTest`, in
the `documentation` group, hold the declarations themselves — one for the compile route, one for
the SPIR-V builder: one gate per kind of fault the reading can report, and one that builds every
tab of every documentation object a reader can open. Adding a dependency means stating it in the table and in the baseline, in the commit that
needs it; adding a package means giving it an entry, or the meta test fails.

The baseline's groups: `bindings`, `spirv`, `compiler` (SPIR-V and compiler, no driver code, so it
loads on a machine with no `libvulkan.so.1`), `core`, `compute`, `graphics`, `default` (Bindings,
Core, Compute and Graphics), `generator`, `examples`, `tests` and `documentation` (the two
documentation packages, which no other group names, so no other group fetches ArchDoc). `PharoVulkan-Inspector` is in no
group of its own: the packages that build rows require it, so every group that loads one loads it.

## Working on a phase

1. Read `prompt.md` for the target phase spec before writing any code.
2. Use the Pharo MCP tools to create and verify classes in the live image.
3. Write tests first; a phase is done when its tests pass.
4. Do not start the next phase until the current one is fully testable.
5. Keep generated code in `PharoVulkan-Bindings` and `PharoVulkan-SPIRV`
   separate from hand-written code — regeneration must not destroy edits.
   To bind a structure, an enum or a command, add its registry name to
   `VkBindingGenerator class >> structureNames`, `enumNames` or `commandNames`
   and generate again; never write or edit a method of the `generated`
   protocol by hand. `VkRegistryTest` fails when the two disagree.

## MCP usage

Use `mcp__pharo__evaluate_pharo` to:
- Create classes: `Object subclass: #Foo instanceVariableNames: '...' ...`
- Add methods: `Foo extend [ myMethod [ ... ] ]` or direct method definition
- Run tests: `TestRunner runClass: FooTest`
- Inspect results: evaluate any expression and inspect the result string

Use `mcp__pharo__list_classes` to check what already exists before creating.
Use `mcp__pharo__list_methods` to inspect existing method lists.
Use `mcp__pharo__method_source` to read existing method source.
Use `mcp__pharo__class_definition` to read existing class definitions.

Always verify class creation succeeded by listing classes afterward.

## Coding conventions

These are hard constraints — not suggestions.

- **Idiomatic Pharo Smalltalk.** No Java-style getter/setter pairs; use direct
  accessors. Prefer message sends over conditionals where natural.
- **CR-only line endings in all Pharo source.** LF is forbidden. Every string
  literal that embeds a newline must use `Character cr` or `String cr`. When
  writing method source passed to `compile:classified:` via the MCP tool, use
  `\r` (CR, ASCII 13) as the line separator in the JSON string — NOT `\n` (LF).
  In practice: write multi-line method bodies with `\r` between lines when
  calling `compile:classified:`.
- **Every class has a class comment.** One paragraph: purpose + key methods.
  Write it via the `comment:` class-side message or the class definition.
- **No WHAT comments.** Only WHY comments for non-obvious invariants,
  constraints, or workarounds. Well-named identifiers are self-documenting.
- **All public API covered by tests.** Use SUnit (`TestCase` subclass). One
  test class per package, in that package's `-Tests` package, named for what it
  covers (`VkBindingsTest`, `SpvBuilderTest`).
  Example classes (`*Example`) are acceptable additions but not substitutes.
- **No magic values.** Every numeric or string constant that carries meaning
  must be declared as a named class-side method or a pool constant — never
  written inline. Examples:
  - Wrong: `flags := flags | 16r10000000`
  - Right: `flags := flags | self sdlWindowVulkan`
  - Wrong: `header nextPutAll: #[3 2 35 7]`
  - Right: `header nextPutAll: SpvModule magic`
  This applies to opcodes, bitmasks, enum values, SPIR-V word counts,
  Vulkan structure types, and layout binding indices.
- **Phased discipline.** Each phase must be independently runnable and testable.
  Do not introduce classes from Phase N+1 into Phase N.
- **No modifications to existing Pharo code.** Never edit a method or class
  defined outside this project. Two legitimate extension mechanisms exist:
  - **Class extension methods**: add new methods to an existing class by
    defining them inside a `PharoVulkan-*` package. In Pharo/Iceberg these
    appear with a `*pharovulkan-*` protocol tag. Use this for adding
    accessors or hooks that existing classes do not have.
  - **Subclassing**: when overriding existing behaviour (e.g. a driver
    method), subclass the existing class and register the subclass.
    Never patch or wrap the original method.
  Every extension method must carry a comment naming the target class and
  the reason the extension is here rather than upstream.
  When in doubt, subclass over extending.
- **No third-party Pharo packages in the Vulkan code.** System libraries
  (`libvulkan.so.1`, `libSDL2.so`) are acceptable. Pharo packages from external
  repositories are not — with one exception, decided on 2026-11-30 and bounded
  here: the two documentation libraries, `ArchDoc` and `AlgoTrace`.
  - `ArchDoc` is reachable from `PharoVulkan-Documentation` alone, which is in
    the `documentation` group and in no other. A load of `bindings`, `spirv`,
    `compiler`, `core`, `compute`, `graphics` or `default` fetches nothing new.
  - `AlgoTrace-Core` is named by `PharoVulkan-Compiler`, so a load of
    `compiler` or `default` does fetch it. That is the cost of recording the
    compile route from the inside: the seven stages emit named phases carrying
    the data each one produced, which a MetaLink crossing cannot. The package
    names no user-interface class, so the groups still load in an image with no
    Spec and no `libvulkan.so.1`.
  - Nothing else. A third external package needs this bullet changed again, and
    neither library may be named by `PharoVulkan-Bindings`, `-SPIRV`, `-Core`,
    `-Compute`, `-Graphics` or `-Generator`. `PVArchitectureTest class >>
    allowedDependencies` and `allowedExternalDependencies` are what hold that,
    not this file.

## Key design decisions (frozen)

These were decided in the design notes and must not be revisited without
updating this file.

| Decision | Choice | Reason |
|---|---|---|
| Type annotations | Pragmas: `<gpu>`, `<param: #f32 named: #x>` | Minimal syntax, parsed at compile time |
| `globalId` access | `WorkItem` object passed as method parameter | Clean OOP, no pseudo-globals |
| Sync API | `VK_KHR_synchronization2` only | No legacy sync primitives |
| SSA algorithm | None. `PVSPIRVEmitter` saves and restores its register map at a merge point and writes `OpPhi` itself | The Braun et al. stage of `prompt.md` and `design-notes.md` was an identity function that nothing read; removed 2026-11-06 |
| CFG structuring | Pattern recognizer (not general) | Pharo compiler is sole producer |
| DSL scope | Monomorphic calls only, Phase 1–6 | Eliminates devirtualization |

## SPIR-V binary format

SPIR-V is a little-endian stream of 32-bit words.

Header (5 words):
```
0x07230203   magic
version      0x00010500 = 1.5
generator    0x00000000 (custom)
bound        highest result id + 1
schema       0
```

Instruction encoding: `[(wordCount << 16) | opcode]` then operands.
All types, constants, and decorations must appear before functions.
`spirv-val` must pass on every emitted module — treat failures as compiler bugs.

## Vulkan init sequence (compute, minimal)

```
vkCreateInstance
  → vkEnumeratePhysicalDevices → pick first with compute queue
  → vkGetPhysicalDeviceQueueFamilyProperties → find compute queue family
  → vkCreateDevice (with compute queue)
  → vkGetDeviceQueue
  → vkCreateCommandPool
  → vkCreateDescriptorPool
  → [allocate buffers, map memory, fill data]
  → vkCreateShaderModule (SPIR-V bytes)
  → vkCreateDescriptorSetLayout → vkCreatePipelineLayout → vkCreateComputePipeline
  → vkAllocateDescriptorSets → vkUpdateDescriptorSets
  → vkAllocateCommandBuffers → record (bind pipeline, bind sets, dispatch)
  → vkQueueSubmit2KHR (synchronization2)
  → vkQueueWaitIdle
  → [map result buffer, read back]
  → destroy everything in reverse order
```

## SDL2 Vulkan surface (graphics path, Phase 6)

SDL2 >= 2.0.6 exposes `SDL_Vulkan_*` functions. These are NOT in Pharo's
existing SDL2 bindings and are declared via uFFI in the `SDL2` tag of
`PharoVulkan-Graphics`, which is where the one window this project opens is built.

The integration point is `OSSDL2Driver >> createWindowWithAttributes:osWindow:`.
When `attributes vulkanAttributes` is not nil, add `SDL_WINDOW_VULKAN` to the
flags before calling `SDL2 createWindow:...`. Return an
`OSSDL2VulkanBackendWindow` instead of `OSSDL2BackendWindow`.

`SDL_WINDOW_VULKAN` value: `0x10000000`. Expose as `SDL2Vulkan class >> sdlWindowVulkan`.
