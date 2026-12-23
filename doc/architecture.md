# PharoVulkan Architecture

## Overview

PharoVulkan has two independent paths sharing the same binding and core layers:

1. **Compute path** — compile an annotated Pharo method to SPIR-V, dispatch
   on GPU, read back results. No window, no surface.
2. **Graphics path** — render frames via a Vulkan swapchain connected to an
   SDL2 window. The triangle builds its shaders with the SPIR-V IR builder; every
   letter F compiles its shaders from Pharo methods.

---

## Package Layers

An arrow upward in this diagram is a dependency
downward in the layering, and nothing reaches up: `PharoVulkan-Bindings` and `PharoVulkan-SPIRV`
name no other package of this project at all. The two
documentation packages are not drawn: they stand outside the layering, because no package of the project requires them
and they are in the `documentation` group alone.

```
┌─────────────────────────────────────────────────────────────────────┐
│  PharoVulkan-Examples        PharoVulkan-<Name>-Tests (6)           │
│  one <Subject>Examples       one test package per code package,     │
│  class per subject, scenes   plus PharoVulkan-Tests for the         │
│  PharoVulkan-Inspector       architecture, document and example     │
│  PVFactRow, one fact row     gates                                  │
├──────────────────────────────┬──────────────────────────────────────┤
│   PharoVulkan-Graphics       │      PharoVulkan-Compute             │
│  VkSurface  VkSwapchain      │  VkComputePipeline  VkDescriptorPool │
│  VkRenderPass VkFramebuffer  │  VkDescriptorSet  VkDescriptorSet-   │
│  VkGraphicsPipeline          │  Layout  PVComputeKernel             │
│  PVVertexScene, PVDrawing    │  PVCooperativeMatrix                 │
│  PVWindowScene, PVOffscreen- │                                      │
│  Scene, PVOffscreenTarget    │                                      │
│  PVMat4  PVCamera  VkSampler │                                      │
│  SDL2 tag: SDL2Vulkan,       │                                      │
│  PVVulkanDriver,             │                                      │
│  OSSDL2VulkanBackendWindow   │                                      │
├──────────────────────────────┴──────────────────────────────────────┤
│                     PharoVulkan-Core                                │
│  VkContext   VkDevice   VkQueue   VkBuffer   VkPipelineLayout       │
│  VkCommandPool/Buffer   VkShaderModule   VkPhysicalDevice           │
├─────────────────────────────────────────────────────────────────────┤
│              PharoVulkan-Compiler                                   │
│  PVKernelCompiler  PVBytecodeDecoder  PVCFGBuilder                  │
│  PVStackSimulator  PVTypeInferencer                                 │
│  PVStructuredCFGRecognizer  PVSPIRVEmitter  PVSelectorTable         │
├──────────────────────────────┬──────────────────────────────────────┤
│   PharoVulkan-Bindings       │      PharoVulkan-SPIRV              │
│  Vk (FFI commands)           │  SpvModule  SpvBuilder  SpvFunction  │
│  VkStructureType  VkFormat   │  SpvBlock  SpvType hierarchy         │
│  VkShaderStage VkImageLayout │  SpvConstantPool  SpvSerializer      │
│  VkHandle subclasses (_H)    │  SpvValidator  PVTypeError           │
│  VkResult  VkError VkLibrary │                                      │
├──────────────────────────────┴──────────────────────────────────────┤
│              PharoVulkan-Generator  (dev-time only, outside default)│
│  VkBindingGenerator (reads vk.xml)                                  │
│  SpvBuilderGenerator (reads spirv.core.grammar.json)                │
├─────────────────────────────────────────────────────────────────────┤
│              System libraries                                       │
│  libvulkan.so.1          libSDL2.so                                 │
└─────────────────────────────────────────────────────────────────────┘
```

The compiler sits above the SPIR-V builder and beside the bindings rather than on them: it
answers bytes and calls no driver, which is what lets the `compiler` group load on a machine with
no `libvulkan.so.1`. `PharoVulkan-Core` reaches both the bindings it calls through and the SPIR-V
package, because `VkBuffer` raises `PVTypeError`.

### What enforces this

`PVArchitectureTest class >> allowedDependencies` declares the allowed outgoing edges of every
package, and the tests of that class hold the code to that table:

- one test a package reads that package's own methods — `package methods`, so an extension method this project
  adds to `Number` or `SequenceableCollection` is read as well — collects every package of this
  project their literals name, and fails naming each method whose reference the table does not
  grant;
- four hold the table itself to the code: every package has an entry, every edge names a package
  that exists, every edge is one the package really makes, and every edge is declared in
  `BaselineOfPharoVulkan` too, since an edge missing from the baseline loads here and fails for
  whoever loads the project a group at a time;
- one reads a reference planted inside three nested blocks, because a class named inside a block
  lives in the block's literals and not the method's;
- one holds every method of the project to naming the capability, the addressing model and the
  memory model it passes to `addCapability:` and `setAddressingModel:memoryModel:`, rather than
  writing the specification's numbers there;
- one holds every class comment of the project to CR-only line endings, which is what Pharo's own
  tools write and what Tonel reads back unchanged.

`PVArchitectureTest class >> inspectorDependencies:` shows declared and actual edges side by side,
one row per package.

`PVDocumentationTest` holds this document to the image: every name it writes between backticks
outside a fenced block must be a class, a class variable of a code package or a package, and every
qualified form it writes, such as `SpvBuilder >> addCapability:`, must be answered by that
class. `PVExamplesTest` holds the views and the examples to their shape: a view takes the
presenter builder, an example is a one-click class-side method of `PharoVulkan-Examples`, and an
example that opens a window is named `open…` so that no gate runs it. Both skip rather than
fail in an image with no checkout of the repository.

### Baseline groups

| Group | Packages |
|---|---|
| `bindings` | Bindings |
| `spirv` | SPIRV |
| `compiler` | SPIRV, Compiler |
| `core` | Core |
| `compute` | Compute |
| `graphics` | Graphics |
| `documentation` | Documentation, Documentation-Tests |
| `default` | Bindings, Core, Compute, Graphics |
| `generator` | Generator |
| `examples` | Examples |
| `tests` | `default`, Examples, Generator and the seven test packages |

### What the packages say about themselves

`PharoVulkan-Documentation` declares this project's architecture to ArchDoc, which reads the
declarations and draws them. Nothing here is written out in Markdown a second time: the point of
declaring is that the drawing cannot drift from the code, and a diagram copied into this file
would drift on the first rename.

A reader opens it by inspecting a package — `Smalltalk packageOrganizer packageNamed:
'PharoVulkan-Compiler'`, or the package in the browser. Four of its tabs come from the
declarations — *Where to start*, *Neighbours*, *Architecture* and *Components* — above the
*Overwiew* and *Belongs to Baselines* that Pharo shows for any package. Every other code package of
the project answers three of the four: *Components* appears only where a component map claims the
package, which today is the compiler and the SPIR-V builder. A package of Pharo answers none of
them, which is what `PVDocumentation class >> packagePrefix` decides.

`PVCompilerRouteMap` is that map: it cuts the classes of `PharoVulkan-Compiler` into
six parts in the order a compile passes through them, and `ManifestPharoVulkanCompiler class >>
archDocEntryPoints` names the three classes a reader starts at. `PVCompilerArchitectureTest` holds
all of it to the image — one gate per kind of fault the reading can report, and one that builds
every tab of every documentation object a reader can open.

`PVSpirvBuilderMap` is the same altitude over `PharoVulkan-SPIRV`: its classes in seven parts, in the order a module is made, with the constant classes named as one part rather
than left unmapped. `ManifestPharoVulkanSPIRV class >> archDocEntryPoints` names `SpvModule`,
`SpvInstruction` and `SpvSerializer`, and `PVSpirvArchitectureTest` holds that package the way
`PVCompilerArchitectureTest` holds the compiler. Where a slot of that package has no reader, the
declaration is a class-side `archRelations` table, so documenting it added no accessor.

`PVDocumentationExamples`, in `PharoVulkan-Examples`, holds one `<sampleInstance>` example per
documentation object of either package, so each is one click from the browser. Those examples reach their objects
through messages ArchDoc adds to Pharo's `Package` and name no class of the documentation library,
which is what lets the `examples` and `tests` groups keep loading in an image that has no ArchDoc.

### What a compile says about itself

The seven stages of `PharoVulkan-Compiler` emit as they run. Each one sends `phase:data:` to
`AlgoCurrentTracer`, the dynamic variable AlgoTrace holds, which answers a null tracer unless a
recording is running: outside a recording a stage pays one message send and no stage takes a
parameter for it. The emissions are flat, not nested, because the stages are sent one after another
and not one inside the next.

`PVCompileRecording` is one such run. Given a compiled method it compiles it on a fresh
`PVKernelCompiler` inside a recording with itself as the subject, so the six phase notes declared on
its class side are the prose a reader of the trace is shown. Those notes live in
`PharoVulkan-Documentation` and not in the compiler: the stages emit, and the explaining is the
documentation package's work. Its `rows` answer the phase and the shape of what each stage produced
— a count and a class name, never the objects — and `fixtureRowsOfTheClampKernel` pins the ten rows
of one real compile, which a gate compares against a recording made now.

Ten rows over six phases, because `typesInferred` stands five times: once for the parameters and
once per basic block of a structured kernel, since one inferencer accumulates across the blocks.
That is the route's own shape, and the recording says so rather than restating the pipeline from the
source.

`PVKernelCompiler` answers an *Order* tab beside its *Pipeline* tab. *Pipeline* reads the stages out
of the syntax tree of `decode` and says what they are; *Order* records a run when the tab opens and
says what they did, with the line of code each emission came from. The run is made on a compiler of
its own class, never on the inspected one, because a compile fills in the annotation, the register
operations, the type map and the blocks — a view may not change what a reader is looking at. The tab
shows no prose, because `PharoVulkan-Compiler` may not name the package the notes live in; a reader
who wants the prose opens a `PVCompileRecording`. A second gate holds the whole route to answering
the same SPIR-V words whether or not a recording is running.

---

## Key Classes

### PharoVulkan-Bindings

| Class | Role |
|---|---|
| `Vk` | All raw vkXxx FFI calls, class-side |
| `VkLibrary` | Points uFFI at libvulkan.so.1 |
| `VkHandle` | Root of all opaque handle wrappers (`VkDevice_H`, etc.) |
| `VkStructureType` | Named constants for every sType field |
| `VkFormat`, `VkRenderConfig`, `VkShaderStage`, ... | Named constants for all other enums/flags |
| `VkResult`, `VkError` | Result checking and error signalling |

### PharoVulkan-Core

| Class | Role |
|---|---|
| `VkContext` | Owns instance + physical device selection + logical device + queue. Entry point for both paths. |
| `VkDevice` | Logical device wrapper; factory for pools, modules, buffers |
| `VkPhysicalDevice` | Device queries (memory types, queue families) |
| `VkQueue` | Submit compute or graphics work |
| `VkBuffer` | Device buffer + backing VkDeviceMemory; host-mapped |
| `VkCommandPool` / `VkCommandBuffer` | Command recording |
| `VkShaderModule` | Loads SPIR-V bytes into the driver |
| `VkPipelineLayout` | Wraps a descriptor set layout for pipeline creation; both pipeline kinds are built from one, which is why it sits here and not in Compute |

### PharoVulkan-Compute

| Class | Role |
|---|---|
| `VkDescriptorSetLayout` | Declares buffer bindings schema |
| `VkComputePipeline` | Wraps VkPipeline for compute |
| `VkDescriptorPool` / `VkDescriptorSet` | Allocate and bind storage buffers to shader slots |
| `PVComputeKernel` | High-level runner: compile → prepare → dispatch → read-back |

### PharoVulkan-Graphics

| Class | Role |
|---|---|
| `VkSurface` | SDL2 Vulkan surface, wraps `SDL_Vulkan_CreateSurface` |
| `VkSwapchain` | Swapchain images + image views, acquire/present |
| `VkRenderPass` | Single colour attachment, CLEAR/STORE/PRESENT |
| `VkFramebuffer` | Per-swapchain-image framebuffer |
| `VkGraphicsPipeline` | Full graphics pipeline state object |
| `VkFenceWrapper`, `VkSemaphoreWrapper` | CPU/GPU sync primitives |
| `PVVertexScene` | What every scene of this project shares: the pipeline, the vertex buffer and the lifecycle `destroy` walks |
| `PVOffscreenTarget` | Colour image, optional depth image, render pass and framebuffer of a render with no window, with the readback the tests assert on |
| `PVPixelRule` | One rule a render must satisfy at one sampled point: the point, the sentence a reader is shown, and the predicate the suite and the comparison view both ask |
| `PVMat4` | Four-by-four matrix, the projection, translation and rotation the scenes push as a push constant |
| `VkImage` | A device image with its memory and view, its mip levels, the layout transitions and the blit that fills a mip chain |
| `VkSampler` | Linear filtering across every level of a texture, clamped at the edges |
| `PVDrawing` | What a scene draws: the shaders, the vertices and the descriptors |
| `PVNoDescriptors` | The null object of a drawing that reads no descriptor |
| `PVCamera` | The eye, the target and the lens of a perspective, with the one matrix they make |
| `PVCameraDescriptors` | The uniform buffer of the camera with its descriptor set |
| `PVWindowScene` / `PVOffscreenScene` | The two ways a scene shows its drawing: presented to a window, or rendered into an image |
| `PVGlslTriangleShaders` | The shader pair the pipeline lays its vertices out from when its caller names none |

### PharoVulkan-SPIRV

| Class | Role |
|---|---|
| `SpvModule` | Owns the full SPIR-V program; accumulates instructions |
| `SpvBuilder` | High-level facade: emit instructions without tracking IDs manually |
| `SpvModuleEmitter` | Base for emitters; manages the current module |
| `SpvType` hierarchy | `SpvFloatType`, `SpvVectorType`, `SpvPointerType`, ... |
| `SpvConstantPool` | Deduplicates type/constant declarations |
| `SpvAnnotation` hierarchy | `SpvDecorate`, `SpvMemberDecorate`: one entry of the annotation section, each answering the instruction it emits |
| `SpvSerializer` | Writes the 5-word header + instruction stream to ByteArray |
| `SpvValidator` | Checks well-formedness before serialization |

### PharoVulkan-Compiler

| Class | Role |
|---|---|
| `PVKernelCompiler` | Entry point: a `CompiledMethod` in, SPIR-V bytes out, through the seven stages below |
| `PVBytecodeDecoder`, `PVStackSimulator` | Bytecode to a register IR |
| `PVCFGBuilder`, `PVStructuredCFGRecognizer` | Control flow: the basic blocks, and the shapes the emitter accepts |
| `PVTypeInferencer`, `PVTypeAnnotation` | Types, seeded from the `<gpu>` and `<param:named:>` pragmas |
| `PVSPIRVEmitter`, `PVSelectorTable` | Emission, and the table mapping a Pharo selector to a SPIR-V opcode |
| `PVSpirvValidator` | Wraps the external `spirv-val`, and reports the tool as missing rather than failing when it is absent |

### PharoVulkan-Generator

| Class | Role |
|---|---|
| `VkXmlParser` | Reads `vk.xml` into descriptors of its types, enums and commands |
| `VkRegistryLayout` | Works out where C places each member of a structure, without uFFI |
| `VkConstantNamer` | Names the constants of an enum after its entries in `vk.xml` |
| `VkBindingGenerator` | Writes the structures, handles, enums and commands its class side lists, in the protocol `generated` of `PharoVulkan-Bindings`, and leaves every other protocol alone |
| `SpvBuilderGenerator`, `SpvGrammarParser` | Read `spirv.core.grammar.json` and emit the builder |

### PharoVulkan-Examples

One class per subject — `VkContextExamples`, `VkPipelineExamples`, `PVCompilerExamples`,
`PVSceneExamples` and so on — each holding as class-side methods the `<sampleInstance>` examples of
the thing it is named after. An example rebuilds its object on every call, asserts nothing, and
runs from one click in the browser; the inspector views and the tests read them, which is why most
test packages depend on this one. Every `<sampleInstance>` of the project lives here, the ones that
open a window included (`PVSceneExamples class >> openRenderTriangle`, `openGlslRenderTriangle`,
`openTurningColouredF`, `openTurningTexturedF`, `openTurningLitF`, `openLetterCircle`,
`openTurningLetterCircle` and `openSteeredLetterCircle`); `renderTriangle`, `turnTheF`,
`turnTheTexturedF`, `turnTheLitF` and `showTheCircle` themselves stay on the scene classes,
because `doc/glsl-api-tutorial.md` shows a user's own scene inheriting the first, and the others
are the same lifecycle for the letter F. They all draw in a process of their own until the OS close button
is pressed and answer the live scene at once; `PVWindowCloseWatcher` is the window's event handler
that turns the close into a request the frame loop reads between frames, so the window is never
destroyed under a live surface.

The demonstrations these examples show live here too, so a load of the library does not bring them.
The kernels: `PVOpcodeProbeKernel`, which sends every opcode once, `PVTiledMatmulKernel`,
`PVSubgroupDotProduct`, `PVTiledMatmulComparison`, `PVPrecisionComparison` and
`PVCooperativeMatrixComparison`. The scenes:

| Class | Role |
|---|---|
| `PVHelloTriangleScene` | End-to-end triangle demo, in a window |
| `PVLetterF` / `PVLetterFFace` | The solid letter F of the orthographic lesson: three rectangles extruded into thirty-two triangles, a colour per face |
| `PVLetterFShaders` | The vertex and fragment halves the F is drawn with, compiled from Pharo to SPIR-V |
| `PVOffscreenColouredFScene` | The F drawn once into an image of its own, where the depth test is proved against a control that disables it |
| `PVWindowColouredFScene` | The F turning one full revolution in a window |
| `PVCheckerTexture` | The checkerboard the textured F samples, built in Pharo: 256 texels square, 8 squares a side, a mip level per halving |
| `PVLetterFDrawing` / `PVTexturedFDrawing` / `PVLitFDrawing` | The drawings of the letter F: `PVLetterFDrawing` holds the turning letter every F drawing shares, the textured drawing brings the checkerboard, and the lit one pushes the turn alone after the matrix of the letter |
| `PVTextureDescriptors` | The uploaded texture, its sampler and the one descriptor set it is bound through |
| `PVTexturedFShaders` | The vertex and fragment halves of the textured F, the fragment one sampling a combined image sampler |
| `PVProjectedLetterF` / `PVFaceHit` | The F run backwards through the inverse of its matrix: which face, at which texture coordinate, a pixel of a render sees |
| `PVOffscreenTexturedFScene` / `PVOffscreenSteepTexturedFScene` | The textured F drawn once, every pixel rule predicted through the inverse projection; and turned nearly edge on, where the mip chain averages the checkerboard |
| `PVWindowTexturedFScene` | The textured F turning in a window until the OS close button |
| `PVLitFShaders` | The vertex and fragment halves of the lit F: a position, a normal and a colour a vertex, two pushed matrices, and one directional light over an ambient floor |
| `PVOffscreenLitFScene` | The lit F drawn at any turn, every pixel rule predicted from the normal of the face the pixel sees |
| `PVWindowLitFScene` | The lit F turning in a window under a light that stands still |
| `PVCameraOrbit` | The place on a cylinder round the letters where a drag and the wheel have put the eye |
| `PVLetterPlacement` | Where one letter of the circle stands and how far it has turned, as a matrix for the prediction and as five floats for the instance buffer |
| `PVPlacedLitFShaders` | The vertex half that places a letter from the attributes of its instance and reads the camera's matrix from a uniform block; the fragment half is the lit F's |
| `PVPlacedLetterDescriptors` | `PVCameraDescriptors` with a second vertex buffer beside it, five floats a letter, rewritten before each frame |
| `PVLetterCircleDrawing` / `PVTurningLetterCircleDrawing` | Five lit letters on a circle in one instanced draw, standing still or each turning at its own whole speed |
| `PVProjectedLetters` | Every letter of the circle run backwards at once: which letter and which face a pixel sees, and the pixels where one letter hides another or nothing stands |
| `PVLetterProbe` | One pixel the gate of the circle looks at, with the letter and the face that show there |
| `PVOffscreenLetterCircleScene` / `PVOffscreenTurningLetterCircleScene` | The circle drawn into an image of its own, each pixel rule predicted through the camera |
| `PVWindowLetterCircleScene` / `PVWindowTurningLetterCircleScene` / `PVWindowSteeredLetterCircleScene` | The circle in a window: the camera going round, the letters turning as well, or the mouse moving the camera |
| `PVCameraMouseWatcher` | The event handler of the steered window: the close button, the drag of the left button and the wheel |

---

## Compiler Pipeline (Pharo method → SPIR-V bytes)

Entry: `PVKernelCompiler compileMethod: aCompiledMethod`

```
CompiledMethod
    │
    ▼ Stage 1 — PVBytecodeDecoder
    List of PVBytecodeOp
    (push, send, return, jump, ...)
    │
    ▼ Stage 2 — PVStackSimulator
    List of PVRegisterOp
    (converts stack machine → register machine IR)
    │
    ▼ Stage 3 — PVTypeInferencer
    typeMap: reg → SpvType
    (seeded from <gpu> / <param: #f32 named: #x> pragmas)
    │
    ▼ Stage 4 — PVCFGBuilder buildBytecodeBlocks:
    List of PVBytecodeBlock
    (detects whether straight-line, selection, or loop)
    │
    ├── straight-line (1 block) ──────────────────────────────────┐
    │                                                             │
    ▼ Stage 5 — PVStructuredCFGRecognizer                         │
    PVSelectionNode  or  PVLoopNode  or  nil                      │
    │                                                             │
    ▼ Stage 6 — PVSPIRVEmitter                                    │
    SpvModule (built via SpvModuleEmitter superclass)             ◄┘
    │
    ▼ Stage 7 — SpvSerializer + SpvValidator
    ByteArray  (32-bit LE SPIR-V binary, spirv-val clean)
```

There is no SSA stage. `PVSPIRVEmitter` writes the `OpPhi` instructions a merge point needs
itself, by saving its register map before an arm and restoring it after. The recogniser accepts
so few shapes that a general construction would have nothing to do; `doc/decisions/compiler.md` holds
the decision.

### Pragma annotations (compiler input contract)

```smalltalk
myKernel: workItem
    <gpu>
    <param: #u32 named: #n>
    <param: #f32 named: #x>
    ...
```

`<gpu>` marks the method as a GPU kernel.
`<param: type named: name>` declares each parameter's SPIR-V type.
`<uniform: #mat4 named: name set: selector binding: selector>` declares a matrix read from a uniform
buffer; the two selectors name class-side methods that answer the set and the binding.
`PVTypeAnnotation` reads these pragmas and seeds the type inferencer.

---

## Compute Dispatch Flow

```
ctx := VkContext computeContext.
buf := ctx device allocateBuffer: 1024 usage: VkImageUsage storageBit.
buf copyFromByteArray: inputData.

spirv := PVKernelCompiler compileMethod: (MyClass >> #myKernel:).

kernel := PVComputeKernel on: ctx spirv: spirv.
kernel bindBuffer: buf.
kernel prepare.          "builds shader module, descriptors, pipeline"
kernel dispatch: 64 y: 1 z: 1.
result := buf copyToByteArray.
kernel destroy.
ctx destroy.
```

Internally `prepare` wires:

```
VkShaderModule
VkDescriptorSetLayout  →  VkPipelineLayout  →  VkComputePipeline
VkDescriptorPool  →  VkDescriptorSet  (vkUpdateDescriptorSets)
VkCommandPool
```

---

## Graphics Render Loop

```
ctx := VkContext new initializeGraphicsWithExtensions: sdlExtensions.
scene := PVHelloTriangleScene prepare: ctx backendWindow: win.
[ scene renderFrame ] repeat.
```

`renderFrame` each iteration:

```
VkSwapchain acquireNextImage: imageAvailable fence: null
    │
    ▼
VkCommandBuffer record:
    vkCmdBeginRenderPass  (VkRenderPass, VkFramebuffer, clearColor)
    vkCmdBindPipeline     (VkGraphicsPipeline)
    vkCmdSetViewport / vkCmdSetScissor
    vkCmdBindVertexBuffers
    vkCmdDraw
    vkCmdEndRenderPass
    │
    ▼
VkQueue submitGraphics:
    waitSemaphore:   imageAvailable  (stage: COLOR_ATTACHMENT_OUTPUT)
    signalSemaphore: renderFinished
    fence:           inFlightFence
    │
    ▼
VkSwapchain present: idx queue: queue waitSemaphore: renderFinished
```

Graphics shaders are built directly with `SpvModule` / `SpvGlobalVariable`
(no Pharo→SPIR-V compiler involved — only the compute path goes through
`PVKernelCompiler`).

---

## SDL2 Surface Integration

```
OSSDL2Driver createWindowWithAttributes:osWindow:
    │  (PVVulkanDriver subclass overrides this)
    ▼
SDL2 createWindow: ... flags: (SDL_WINDOW_VULKAN | ...)
    │
    ▼
OSSDL2VulkanBackendWindow
    │
    ▼
SDL2Vulkan getInstanceExtensions:  →  fed into initializeGraphicsWithExtensions:
SDL2Vulkan createSurface:          →  VkSurface wraps the result
```

---

## Synchronisation Model

Only `VK_KHR_synchronization2` is used (no legacy `vkQueueSubmit`):

- `vkQueueSubmit2` with `VkSubmitInfo2` / `VkSemaphoreSubmitInfo` / `VkCommandBufferSubmitInfo`
- Stage mask: `VkPipelineStage2 colorAttachmentOutputBit` on both wait and signal semaphores
- Device feature enabled at device creation: `VkPhysicalDeviceSynchronization2Features`

---

## Named-Constant Strategy (no magic numbers)

Every numeric Vulkan constant is a named class-side method:

| Enum family | Class |
|---|---|
| `VkStructureType` | `VkStructureType` |
| `VkFormat` | `VkFormat` |
| `VkShaderStageFlagBits` | `VkShaderStage` |
| `VkDescriptorType` | `VkDescriptorType` |
| `VkMemoryPropertyFlagBits` | `VkMemoryProperty` |
| `VkImageUsageFlagBits` | `VkImageUsage` |
| `VkPipelineStageFlags2` | `VkPipelineStage2` |
| `VkAttachmentLoadOp`, `VkAttachmentStoreOp` | `VkAttachmentLoadOp`, `VkAttachmentStoreOp` |
| `VkImageLayout` | `VkImageLayout` |
| Misc (sampleCount, viewType, ...) | `VkRenderConfig` |
| API version | `VkApiVersion` |
