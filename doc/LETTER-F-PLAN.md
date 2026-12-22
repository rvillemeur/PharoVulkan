# The 3D letter F

A plan for two examples that draw the letter F as a solid object, after the F of the
WebGL fundamentals lesson on 3D orthographic projection
(<https://webglfundamentals.org/webgl/lessons/webgl-3d-orthographic.html>). The first draws the F
with a colour per face; the second, which is a later phase, draws it with a texture on its faces.

The lesson is WebGL. This project is Vulkan, so the F is adapted rather than copied: Vulkan's clip
space puts depth in 0 to 1 rather than −1 to 1, and its y axis already points down, so the y flip
the lesson's projection matrix performs is not wanted here.

The lesson's page prints only the flat eighteen-vertex F and the first of its face colours. The
solid F of ninety-six vertices is described there but not listed, so this project computes it from
the flat outline instead of transcribing a table.

## What the triangle path already has, and what it lacks

| Need | State before this plan |
|---|---|
| Depth test | Nothing. No `VkPipelineDepthStencilStateCreateInfo`, no depth attachment in `VkRenderPass`, no depth image in `VkFramebuffer` |
| Matrix to the shader | `VkPipelineLayout` knows push-constant ranges; `Vk class` has no `vkCmdPushConstants` |
| Three-dimensional vertex layout | `PVTriangleScene class >> floatsPerVertex` is 5: x, y, r, g, b |
| Matrices in SPIR-V | `SpvMatrixType`, `opMatrixTimesVector` and `opVectorTimesMatrix` all exist |
| Matrices in the DSL | `#mat4` is a known type and `*` with a `mat4` receiver maps to `OpMatrixTimesVector`; there is no push-constant pragma and the emitter has no push-constant branch |
| Texture sampling in SPIR-V | Nothing. No `OpTypeImage`, `OpTypeSampledImage`, `OpSampledImage` or `OpImageSampleImplicitLod` |
| Sampler bindings | Nothing. No `vkCreateSampler`, no `VkSamplerCreateInfo`, no `VkDescriptorImageInfo` |
| Texture upload | `Vk class >> cmdCopyBufferToImage:…`, `VkImage >> transitionTo:in:` and `VkBufferImageCopy` all exist |
| Descriptor sets | `VkDescriptorSetLayout` and `VkDescriptorPool` exist, in `PharoVulkan-Compute`, which `PharoVulkan-Graphics` may name |

The coloured F is therefore a contained piece of work. The textured F needs new SPIR-V opcodes,
new generated bindings and a descriptor path no graphics scene has used, so it is a second phase
and is not built here.

## Decisions

These were settled before any code was written. They are the agreement; a change to one of them
changes this document in the same commit.

1. **The coloured F comes first, finished end to end**, and the textured F is a second phase built
   on it. The first example is to be real three-dimensional drawing, not a painter's-algorithm
   trick, so the second starts from a working depth path.
2. **The depth path generalises the three shared classes in place.** `VkRenderPass` takes a
   collection of attachments, `VkFramebuffer` a collection of views, and `VkGraphicsPipeline` a
   depth-stencil state, a vertex input and a push-constant range. The triangle's existing
   constructors stay as callers of the general path, so `PVGraphicsTest` and `VkImageTest` keep
   guarding the old behaviour. No parallel class hierarchy, and no create-info plumbing copied into
   a scene.
3. **The matrix reaches the shader as a push constant.** It is where Vulkan puts a per-frame
   matrix, and it lets the window scene turn the F without rewriting the vertex buffer. The
   alternative, a uniform buffer through a descriptor set, is what the textured phase needs for its
   combined image sampler, and it can be added then.
4. **An abstract `PVVertexScene` is inserted above `PVTriangleScene`**, by Pharo's own
   refactorings. The device plumbing — context, command pool, command buffer, shader modules,
   pipeline, vertex buffer, lifecycle report — moves up; `vertexPositionAt:`, `vertexColourAt:` and
   `centroidPosition` stay with the triangle. The F scenes become siblings of the triangle scenes
   rather than subclasses of a class whose name says triangle.
5. **Both scenes are built**, as the triangle has both: an offscreen scene whose pixels the suite
   asserts, and a window scene a reader opens.
6. **The geometry is an object, `PVLetterF`**, which computes the solid from the flat outline. Its
   own tests state the vertex count, the bounds, the winding and the colours. A literal table of
   ninety-six vertices could only be checked by looking at pixels.
7. **The matrix is an object, `PVMat4`**, in the same new geometry tag, writing Vulkan's depth
   range. PolyMath is a third-party package and `CLAUDE.md` forbids it; `Array2D` carries no
   graphics convention.
8. **The depth format is chosen, not assumed.** The scene asks
   `vkGetPhysicalDeviceFormatProperties` for `VK_FORMAT_D32_SFLOAT` and falls back to
   `VK_FORMAT_D16_UNORM`, which the specification guarantees as a depth-stencil attachment on every
   device. The specification promises `D32_SFLOAT` only together with `X8_D24_UNORM_PACK32`, so
   assuming it is wrong.
9. **New bindings are generated from `vk.xml`**, one type at a time through
   `VkBindingGenerator >> generateStruct:` and `generateEnum:`, never `generateAll`, with the class
   comment written by hand as every neighbouring binding has one. The registry gives the field
   order and widths; a hand-written `fieldsDesc` that is too short corrupts object memory without
   raising anything.
10. **The offscreen gate states the shape, the nearest face and a control.** Probes in the column,
    the top rung and the middle rung are opaque and carry their own face's colour; probes in the
    two notches of the F are cleared; at a probe where the rotated F puts a near face over a far
    face, the pixel is the near face's colour. The same scene rendered with the depth test disabled
    shows the far colour at that probe, so a passing test distinguishes the depth attachment from a
    lucky draw order.
11. **The window scene turns the F one full revolution** about the y axis across the three hundred
    frames of `exampleFrameCount`, which is what makes the extruded sides and the depth test
    visible.
12. **The shaders are written in this project's own DSL**, not emitted by hand, which means the
    compiler learns push constants: a `<pushConstant: #mat4 named: #mvp>` pragma, read beside
    `<param:named:>` and `<output:named:location:>`, emitted as one `Block`-decorated struct in the
    push-constant storage class with member 0 decorated `Offset 0`, `ColMajor` and `MatrixStride
    16`. The pragma names the Vulkan mechanism, so a later uniform-buffer pragma is a different
    word.
13. **The F's DSL methods sit beside the triangle's**, on `PVKernelExamples`, and a
    `PVLetterFShaders` class in tag Shaders names them, so both F scenes compile from one source
    and the compiler tests can compile them as they compile the triangle's.
14. **The front faces carry the lesson's colour**, `200, 70, 120`. The back faces carry a darker
    variant and the ten side faces carry ten further colours, every triple a named class-side
    constant, because `CLAUDE.md` forbids an inline value that carries meaning. The sixteen colours
    are distinct, which is what lets a probe say which face it hit.
15. **The scene examples join the triangle's** on `PVSceneExamples`, as `openTurningColouredF` and
    `renderedColouredFOnThisMachine`. A new `PVGeometryExamples` holds the geometry and matrix
    examples, since `PharoVulkan-Examples` groups by subject area.

## Not in this phase

The textured F; mouse interaction, which the lesson offers as sliders; perspective projection,
which is the lesson after this one; index buffers, since ninety-six vertices draw without them; and
a hand-emitted SPIR-V variant of the F shaders beside the DSL one.

## The units

Each unit is finished when its tests pass, its example exists, its inspector view exists and
`run_critics` is clean on what it changed. A unit records below what closed it.

### Unit 1 — the depth and push-constant bindings

Generate `VkPipelineDepthStencilStateCreateInfo`, `VkCompareOp`, `VkPushConstantRange`,
`VkFormatProperties` and `VkFormatFeature` from `vk.xml`. Add `vkCmdPushConstants` and
`vkGetPhysicalDeviceFormatProperties` to `Vk class`. Add `VkFormat class >> d32Sfloat`,
`VkFormat class >> d16Unorm` and `VkImageUsage class >> depthStencilAttachmentBit`.

First failing test: `VkBindingsTest >> testTheTwoDepthFormatsAreNamed`, asserting that
`VkFormat d32Sfloat` is 126 and `VkFormat d16Unorm` is 124.

Done. Eight tests were added to `VkBindingsTest`, each seen red before the code that answers it:
the two depth formats, the depth-stencil image usage and its decoding, `VkCompareOp less`, the
field offsets of `VkPipelineDepthStencilStateCreateInfo` (28, 40 and 100, so the structure is 104
bytes with the two embedded 28-byte `VkStencilOpState`), the structure type it stamps on a new
instance, the twelve bytes each of `VkPushConstantRange` and `VkFormatProperties`, the
`VkFormatFeature depthStencilAttachmentBit` and its decoding, and the two commands. The structures
were declared by hand from the members read out of `vk.xml`, not generated: `VkBindingGenerator`
answers `#pointer` for `depthCompareOp`, `front` and `back`, which would lay the depth bounds over
the driver's stencil state, and it writes enums as `Object` subclasses holding every value rather
than the trimmed `VkValueConstants` this package keeps. `VkBindingsTest` is 303 tests, all green,
and `PVArchitectureTest` and `PVExamplesTest` stay green. Critics are clean on the new classes;
the two that remain on `VkPipelineDepthStencilStateCreateInfo` are `ReExcessiveVariablesRule` over
the offset class variables uFFI generates, which `VkPipelineRasterizationStateCreateInfo` already
raises beside it.

Status: done.

### Unit 2 — `PVMat4`

A four-by-four matrix in the new `PharoVulkan-Graphics-Geometry` tag: class-side
`orthographicLeft:right:bottom:top:near:far:`, `rotationX:`, `rotationY:`, `rotationZ:`,
`translationX:y:z:`, instance-side `*` and `writeInto:at:` for the sixty-four push-constant bytes.
Its tests state the identity, that a product maps a known point where hand arithmetic says it does,
and that the orthographic matrix puts the near plane at depth 0 and the far plane at depth 1.

Done. `PVMat4` holds its sixteen floats column by column, which is the order SPIR-V's `ColMajor`
and a push constant read them in, and `atRow:column:` is the one place that order is written down.
Seven tests were added to `PVGraphicsTest`: the identity, the translation both as a mapping and as
the last four floats, a quarter turn about each axis stated by the axis it sends another to, the
product in the order the shader reads it (`a * b` maps the point through `b` first), the
orthographic box mapping its corners to the clip cube with depth 0 to 1 and no y flip, the
sixty-four little-endian push-constant bytes, and the refusal of anything but sixteen elements.
The matrix also carries `transformX:y:z:`, which answers the four homogeneous coordinates a vertex
shader would compute, `printOn:` which prints four rows rather than one flat run, `matrixRows` and
the `Matrix` inspector view over them, held by a test that builds the view through the presenter
builder. `PVGeometryExamples`, tag Graphics of `PharoVulkan-Examples`, holds three examples: the
projection of the example extent, the quarter turn, and the product a frame would push. Critics are
clean but for `ReExcessiveArgumentsRule` on `orthographicLeft:right:bottom:top:near:far:`, which is
the signature the box is named by everywhere; wrapping six numbers in a box object would add a class
to save nothing. `PVArchitectureTest` and `PVExamplesTest` stay green.

Status: done.

### Unit 3 — `PVLetterF`

The solid: the three rectangles of the flat F — left column (0,0) to (30,150), top rung (30,0) to
(100,30), middle rung (30,60) to (67,90) — extruded over z 0 to 30 into sixteen quads, ninety-six
vertices, each wound counter-clockwise seen from outside, each quad one colour. Its tests state the
vertex count, the bounds in each axis, that every quad faces outward and that no two faces share a
colour.

Done, as `PVLetterF` and `PVLetterFFace` in the Geometry tag. The outline is ten points walked so
the letter's inside stays on the walk's right, which is what makes each side face's normal point
out; the three rectangles give a front and a back face each. A face is wound so the cross product
of its first two edges points out of the solid, and `normal` reads that rather than storing it.
Eight tests were added to `PVGraphicsTest`: the sixteen quads, ninety-six vertices and
thirty-two triangles, counted from the outline and from the faces so the two hold each other; the
box the solid spans in each axis; that every face points away from the solid, asked by stepping a
unit along the normal and seeing whether the step leaves the letter, which a reversed front winding
was checked to fail; that no two of the sixteen colours are alike and every channel is within 0 to
1; six floats per vertex in the declared attribute order; the refusal of anything but four corners;
and the three inspector views, built through the presenter builder. Sixteen colour constants are
named on the class side, the front of the column carrying the lesson's own 200, 70, 120.
`PVGeometryExamples` gains the solid and one of its faces. Critics are clean on both classes, and
`PVArchitectureTest` and `PVExamplesTest` stay green.

Status: done.

### Unit 4 — push constants in SPIR-V and in the DSL

`SpvStorageClass class >> pushConstant`, `SpvDecoration class >> colMajor` and `matrixStride` in
`PharoVulkan-SPIRV`. Then the `<pushConstant: #mat4 named: #mvp>` pragma, read by the pragma reader
and emitted by `PVSPIRVEmitter`. The gate is a compile of a shader method that multiplies a
position by the pushed matrix, checked by `PVSpirvValidator`.

Done. A pushed parameter is read as a parameter of the method like any other, keeping its place
among them so the body reads it by name and the type inferencer needs no change; what tells it
apart is `PVParamAnnotation >> isPushConstant`, which the emitter branches on twice. It takes no
input location, since locations number the vertex attributes the host binds; it becomes a
Block-decorated struct of one member in storage class 9, that member decorated `Offset 0`,
`ColMajor` and `MatrixStride 16`, and the entry block reads it through an access chain to member 0.
The matrix stride is asked of the type rather than written inline, so a second matrix type has one
place to be added. `PVKernelExamples >> pushedPosition:mvp:` is the smallest shader that reads one,
and four tests hold the work: the annotation's reading of the pragma, the storage class and the
three member decorations, the entry point naming the block — which SPIR-V 1.4 requires of every
global variable the shader reaches, and which a probe that left the block out of the interface list
was checked to fail — and the validator's verdict, which skips on a machine without `spirv-val`,
as this one is. `PVCompilerTest` and `SpvBuilderTest` stay green, and so do the architecture and
documentation readings.

Status: done.

### Unit 5 — the F's shaders

The vertex and fragment methods on `PVKernelExamples`, beside `glslTriVertex:color:`, and
`PVLetterFShaders` in `PharoVulkan-Graphics` tag Shaders naming them.

Done. `PVKernelExamples >> letterFVertex:colour:mvp:` places a three-dimensional position with the
pushed matrix and hands the face's colour on unchanged, so every triangle of one face is flat;
`letterFFragment:` writes that colour opaque, with nothing lit and nothing mixed in, which is what
lets a probe read back which face a pixel came from. `PVLetterFShaders` names the pair, as
`PVGlslTriangleShaders` names the triangle's. Four tests hold it: the validator's verdict on both
halves, which skips here; the vertex shader's interface, read from the module as two inputs, one
push-constant block and two outputs, with the floats `PVLetterF` writes per vertex held against the
inputs so the stride cannot drift — a probe that made the matrix an ordinary parameter was checked
to fail it; the fragment shader's one input, one output and no pushed block; and the holder's
class-side view. Two examples on `PVValidationExamples` run the validator over each half.

The gates ask the module through `PVSpirvValidator`, which answers how many variables it holds in a
storage class, rather than reading the words again in a second place. Naming a storage class is what
gave `PharoVulkan-Graphics-Tests` its first edge to `PharoVulkan-SPIRV`, stated in
`allowedDependencies` and in `BaselineOfPharoVulkan` in this commit.

Status: done.

### Unit 6 — depth in the shared graphics classes

`VkRenderPass` with a colour and a depth attachment, `VkFramebuffer` with two views,
`VkGraphicsPipeline` with a depth-stencil state, a vertex input of position and colour in three
dimensions, and a push-constant range. The triangle's constructors keep their signatures and call
the general path. The depth format is chosen by `vkGetPhysicalDeviceFormatProperties` with the
`d16Unorm` fallback.

Done. The three shared classes each took the general case beside the one they already had.
`VkRenderPass` gained `createOffscreenColorAndDepthPassDevice:format:depthFormat:` and its on-screen
twin, which describe a depth attachment after the colour one, give the subpass a depth reference and
answer `hasDepthAttachment` afterwards; the attachment count is read from the depth format rather
than told twice. `VkFramebuffer` now takes a collection of views, in pass order, through
`on:renderPass:imageViews:extent:`, and the single-view constructor delegates to it with one view in
a run. `VkPipelineLayout` is built from a declared `VkPipelineLayoutCreateInfo` instead of a raw
forty-eight byte block with offsets written by hand, and it takes over the push constant range it is
given, so `hasPushConstantRange` answers for the pipeline and `destroy` gives the range back.
`VkGraphicsPipeline` reads the vertex layout and the pushed byte count from the shader pair it is
built for — `PVGlslTriangleShaders` declares two floats of position and no pushed bytes,
`PVLetterFShaders` three and a matrix — and reads whether to test depth from the pass, so neither
fact is stated a second time at the call site. The general path is
`createDevice:renderPass:modules:shaders:`, four keywords where the triangle's was five, and the
triangle's own constructor stays and delegates to it.

The depth format is asked of the device, not assumed: `VkPhysicalDevice >> depthAttachmentFormat`
reads the optimal tiling features of each candidate through `vkGetPhysicalDeviceFormatProperties`
and answers the first that can be a depth-stencil attachment, with `d16Unorm` as the fallback every
Vulkan implementation must support. On this machine it answers `d32Sfloat`.

Eight tests hold the work, five of them against the real driver: a framebuffer request counting the
views it was given, a framebuffer of a colour and a depth view accepted here, a pipeline layout
request naming its push constant range, such a layout accepted here, the pipeline reading its vertex
layout and pushed bytes from the pair, depth tested only where the pass carries a depth attachment,
and the whole letter F pipeline — pass, modules, layout and vertex layout together — accepted by
this machine's driver, which is the one gate that catches a disagreement between the shaders, the
vertex layout and the pass. Two examples on `VkPipelineExamples` build the range and the layout
request. `VkRenderPass >> handleForAttachmentRun:` was split into four steps, one allocation and one
free each, which took its cyclomatic complexity critique away.

The device-coverage gate caught what unit 3 had left open: `PVLetterF` and `PVLetterFFace` were
tagged Graphics and no test put them on a device. Rather than exempt them, the pipeline test now
uploads the geometry — `PVLetterF >> vertexBytes` writes the float run four bytes a float, little
endian, once, where every scene would otherwise have written it — into a real vertex buffer, and
holds the buffer's size against the vertex count times the floats a vertex times four. That closed
the gate honestly and gives the scenes of units 8 and 9 the run they upload.

Status: done.

### Unit 7 — `PVVertexScene`

Insert the abstract superclass above `PVTriangleScene` with Pharo's automated refactorings and move
the device plumbing up.

Done, by Pharo's own refactorings rather than by hand: `RBInsertNewClassRefactoring` put
`PVVertexScene` between `Object` and `PVTriangleScene`, `RePullUpInstanceVariableRefactoring` moved
all eight slots up, and `RePullUpMethodRefactoring` moved the construction, the wait, both release
methods, the lifecycle report, its inspector view, the three accessors and the five class-side
constants. `PVTriangleScene` is left with no slot of its own and only what names a triangle:
`vertexPositionAt:`, `vertexColourAt:`, `centroidPosition`, its vertex count and data size, and the
two hand-built SPIR-V modules.

Four hooks say what a scene draws. The class side's `shaders` answers the shader pair — the
triangle answers `PVGlslTriangleShaders`, whose vertex layout the pipeline reads even though the
triangle's module bytes are built by hand — and `vertexDataSize` how many bytes the vertex buffer
holds; `buildVertexShader` and `buildFragmentShader` answer the pair's own compiled bytes by
default, which the triangle overrides with its hand-built modules; and `buildVertexData` answers the
bytes the buffer is filled with. The two that no default can answer are `subclassResponsibility`,
which the gate holds them to.

The shared constructor lost its `extent:` keyword: the viewport and the scissor are dynamic, so the
extent was read by nobody once the pipeline stopped taking one. Both triangle scenes were updated
in the same step. Two tests hold the split — one naming each slot and each method on the side the
plan put it, one holding a scene to naming its pair — and the eighty-nine tests of
`PVGraphicsTest`, the device ones included, pass unchanged, which is what says the move preserved
behaviour. `run_critics` is clean on the new class but for the `destroy` it inherited, which was
long before the move; the four methods Renraku reported as classified against the superclass's
protocol were reclassified to `hooks`.

Status: done.

### Unit 8 — `PVOffscreenColouredFScene`

The offscreen scene and the pixel rules of decision 10, including the control render with the depth
test disabled.

Done in three layers. `VkCommandBuffer` learnt to begin a pass that clears two attachments:
`clearValuesOutsideObjectMemoryForColour:depth:` writes the four colour floats and the depth float
into one block, `renderPassBeginInfoFor:framebuffer:extent:clearValues:count:` takes the count the
pass needs, and `beginRenderPass:framebuffer:extent:clearColor:clearDepth:` frees the info and then
the values. It also learnt `pushConstants:layout:`, which copies a `ByteArray` into a block of its
own and names the vertex stage and the whole range. `PVOffscreenTarget` carries an optional depth
image: `on:extent:depthFormat:` builds it with the depth-stencil attachment usage and its view,
asks the pass for a colour and depth attachment, hands the framebuffer both views, and clears both
when it begins the pass; `on:extent:` delegates with nil, which is the colour-only target every
test written before this unit still gets.

`PVOffscreenColouredFScene` sits on `PVVertexScene`. It answers `PVLetterFShaders`, fills its
vertex buffer from `PVLetterF >> vertexBytes`, and records bind pipeline, viewport, scissor, the
push of the matrix, bind vertex buffer and a draw of the letter's own vertex count — the same
commands in the same order the window scene records. The matrix is built once, by
`matrixForTurn:`: the solid's centre is moved to the origin, turned a sixth of a revolution about
y, and projected by an orthographic box read from the letter's own size with a fifth more room
around it. A test holds every one of the ninety-six vertices inside clip space after that matrix,
so a projection that clipped a corner could not pass. `PVMat4 >> pushConstantBytes` is the one
spelling of the sixty-four bytes a frame pushes.

The pixel rules of decision 10 are computed, never restated: the probe positions are the centres of
the letter's three rectangles and of its two notches, and the notches themselves are read off the
rectangles by the new `PVLetterF class >> notchRectangles`, with a test holding them inside the
bounding box and clear of every rectangle of the solid. The overlap probe is derived rather than
measured: a step back of half the thickness is a step across of half the thickness times the tangent
of the turn, so the two points of the column that far either side of its middle, one on the front
face and one on the back, land on the same pixel at any turn. The depth-tested render shows the
front colour there and the control render, built with `testingDepth: false` so its target has no
depth attachment at all, shows the back colour — the back faces being recorded after the front
ones. That is what says the depth attachment is read and not merely attached.

Five class-side predicates the two offscreen scenes both need — `fullChannel`, `opaqueAlpha`,
`clearedChannelCeiling`, `isCleared:` and `isOpaque:` — were pulled up to `PVVertexScene` with
`RePullUpMethodRefactoring`; dominance stayed with the triangle, which is the only scene that mixes
colours across a face. `run_critics` is clean on the new class, on `PVLetterF`, on
`PVOffscreenTarget` and on `PVOffscreenTriangleScene`; the two five-keyword methods it reports on
`VkCommandBuffer` are kept for the same reason unit 6 kept the pipeline's request method, each
keyword being one field Vulkan asks for. `PVGraphicsTest` is ninety-five tests and passes, and so
do `VkBindingsTest` (306), `VkCoreTest` (75), `VkImageTest` (17), `PVArchitectureTest` (29),
`PVExamplesTest` (7) and `PVDocumentationTest` (8).

Status: done.

### Unit 9 — `PVWindowColouredFScene`

The window scene, turning the F one full revolution across three hundred frames.

Done. `PVWindowColouredFScene` sits beside the offscreen one under `PVVertexScene` and owns what
only a window needs: the surface, the swapchain, one depth image every framebuffer shares, a
framebuffer over each swapchain view with both attachments, and the semaphores and fence of the
frame cycle. One depth image is enough because the fence lets only one frame be in flight.
`renderFrame` begins the pass clearing colour and depth, pushes the matrix, draws the letter's own
vertex count and answers the swapchain index, so a device test can watch the cycle turn over every
image.

The revolution is a function, not a running step: `turnForFrame:ofCount:` answers two pi times the
frames already behind, over the count, so the first frame shows the F square on, the frame after
the last would be back there, and the run is one revolution however finely it is cut. A unit test
holds exactly that, including the monotonicity, so a fixed step that drifted with the frame count
could not pass.

Two methods moved while this unit was written, each because a second sender appeared.
`matrixForTurn:`, with the projection it reads and the margin around the solid, moved to
`PVLetterF class`: both scenes send it now, and the alternative was the window scene naming the
offscreen one. `vertexByteCount` is new on `PVLetterF class` for the same reason, and both scenes
size their vertex buffer from it. Both F scenes also name the slots `destroy` does not clear —
the letter, the frame counter, the flag and the offscreen target whose pixels outlive its Vulkan
objects — and one device test destroys each scene and holds every other slot to reading released.

`run_critics` is clean on both new classes: the long `destroyPresentation` Renraku reported was
split into `destroyFrameSynchronisation` and `destroySwapchainChain`, which is also the order the
objects were created in. `PVGraphicsTest` is ninety-nine tests, the three new window ones included,
and `PVArchitectureTest` stays at twenty-nine.

Status: done.

### Unit 10 — examples, views and the counts

`openTurningColouredF` and `renderedColouredFOnThisMachine` on `PVSceneExamples`, the new
`PVGeometryExamples`, an inspector view with its context gate on each new class, `run_critics` on
everything changed, the class and test counts in `CLAUDE.md`, and the F in `doc/architecture.md`.

Done. The two scene examples sit beside the triangle's on `PVSceneExamples`:
`renderedColouredFOnThisMachine` renders the F once offscreen, destroys every Vulkan object and
hands back the scene with its readback bytes, so the comparison tab works on the result; and
`openTurningColouredF` sends `turnTheF`, which stays on the scene class because it is the lifecycle
a reader would write on a scene of their own. The example gate reads a declared list of the sends
that open a window, so `turnTheF` and `turnTheFWith:` were added to it, and the window-example
count it pins went from four to five. Nothing else in the gate needed changing: the F's geometry
and matrix examples were written as the units that built them went green, and `PVGeometryExamples`
already holds the solid, a face, the orthographic projection, the quarter turn and the whole matrix
a frame pushes.

Each new class now has its own view. `PVOffscreenColouredFScene` shows expected against measured —
a row per pixel rule, with the rule's own block answering the verdict column, so a rule that failed
on a correct render would paint a red word in the inspector where the suite is green.
`PVWindowColouredFScene` shows where in the revolution it stands, read through `turnReport`, so the
degrees it names are the ones the next frame pushes. Both views mutate nothing: one test holds the
readback bytes equal across the comparison view, another holds the frame count equal across the
turn view. The views of `PVLetterF`, `PVLetterFFace`, `PVMat4` and `PVLetterFShaders` were written
in the units that built those classes, and the lifecycle view every scene shows is inherited from
`PVVertexScene`.

`run_critics` is clean on both scenes, on `PVLetterF`, on `PVExamplesTest` and on `PVGraphicsTest`
but for the excessive-methods count it has carried for a long time; the one new critique,
temporaries read before written, was a real one and the probe is now initialised with the other
local. `PVSceneExamples` reports the unreferenced-class rule every examples class of this project
reports. `CLAUDE.md` carries the new figures — the suite is eight hundred and forty-nine tests over
the same fifteen concrete classes, `PharoVulkan-Graphics` is twenty-six classes and
`PharoVulkan-Examples` twenty-five — and `doc/architecture.md` names the F in its package diagram,
gives a row to each new class in the graphics table and counts three window examples instead of
two. `PVDocumentationTest`, which holds every backticked name of that document to the image, passes.

Status: done.

## Design review

Run with the ten units done and the suite green. The production code the letter F touched was read
for duplication, feature envy, primitive obsession and names that describe the implementation, and
`run_critics` was run on the same classes. Four points came out of it; the user chose which to run.

### Point 1 — the window lifecycle existed twice. Done.

`PVHelloTriangleScene class >> renderTriangleWith:` and `PVWindowColouredFScene class >>
turnTheFWith:` were the same twenty lines but for the names of their temporaries: install the
driver, open the window, build the context, prepare the scene, draw the frames, evaluate the
caller's block, then four nested `ensure:` blocks releasing everything in reverse order.

The part that is really shared is the window, not the drawing, so `PVVertexScene class >>
openWindowTitled:extent:during:` now opens the driver, the window and the context, hands the block
the context and the backend window, and releases all three afterwards. Each scene keeps its own
documented entry point, and keeps the part that is its own: prepare the scene, draw its frames,
release it first.

The first attempt pulled the whole lifecycle up and declared `windowTitle`, `exampleFrameCount` and
`prepare:backendWindow:` as `subclassResponsibility` on `PVVertexScene class`. Renraku was right to
object: the offscreen scenes inherit that class side and have no window to prepare, so three
hierarchy-wide hooks appeared that two of the four scenes could never answer. Parameterising the
shared method instead removed every hook, and critics are clean on the three classes.

### Point 2 — a pixel rule was a three-element array. Done.

Each entry of `pixelRules` was `{ point. sentence. block }`, and every reader indexed it: `rule
first`, `rule second`, `rule third value:` in two scenes, two inspector views and four tests.
`PVPixelRule` now holds the three, answers `position`, `description` and `holdsFor:`, and reports
the selector of the method its predicate was written in, so a reader looking at one rule can find
the list it came from. The pixel is still passed in rather than read by the rule, which is what
lets the same rule serve the render that must pass and the depth-off control that must fail.

This one changed tests, which the refactor step normally forbids. It was put to the user as a
feature change rather than a refactoring, and run with that said out loud: four tests now send
`holdsFor:` and `position` where they indexed an array.

### Point 3 — the offscreen plumbing exists twice. Not done, deliberately.

`PVOffscreenTriangleScene` and `PVOffscreenColouredFScene` both declare a `target` slot and both
define `target`, `pixelAt:`, `destroyPresentation` and the class-side `on:extent:`, the last two
verbatim. Two occurrences are a coincidence, not a rule, and no superclass can hold them without
changing which axis the hierarchy carries. Left alone until a third offscreen scene appears.

### Point 4 — the hierarchy carries the wrong axis. Deferred to the textured F.

Single inheritance makes the hierarchy carry what is drawn — `PVTriangleScene` — so where it is
presented is duplicated: the window plumbing between the two window scenes, the offscreen plumbing
between the two offscreen ones. The inversion is to carry presentation in the hierarchy and make
the drawn thing a collaborator answering its shaders, its vertex bytes, its vertex count and its
push constant. The textured F is the third geometry, so it is the occurrence that earns the
abstraction; doing it now would cost the same work with one less data point.
