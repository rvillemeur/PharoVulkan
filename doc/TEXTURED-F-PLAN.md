# The textured letter F

A plan for the second phase of `LETTER-F-PLAN.md`: the solid letter F drawn with a texture on its
faces, after the WebGL fundamentals lesson on textures
(<https://webglfundamentals.org/webgl/lessons/webgl-3d-textures.html>). The coloured F and its depth
path are done; this phase builds on them.

Before the texture, it does the refactoring `LETTER-F-PLAN.md` deferred to it as Point 4: the
scene hierarchy is turned round so that it carries where a scene is presented, and what is drawn
becomes a collaborator. The textured F is the third thing drawn, which is the occurrence that earns
the abstraction.

## What exists, and what is missing

| Need | State before this plan |
|---|---|
| Texture sampling in SPIR-V | Nothing. No `OpTypeImage`, `OpTypeSampledImage`, `OpSampledImage` or `OpImageSampleImplicitLod` |
| Samplers | Nothing. No `VkSampler`, `VkSamplerCreateInfo` or `VkDescriptorImageInfo` |
| Mip levels | `VkImage` creates and transitions one level only |
| Mip generation | Nothing. No `vkCmdBlitImage`, no `VkImageBlit` |
| Format features | `Vk class >> getPhysicalDeviceFormatProperties:format:into:`, `VkFormatProperties` and `VkFormatFeature` exist |
| Texture upload | `Vk class >> cmdCopyBufferToImage:…`, `VkImage >> transitionTo:in:` and `VkBufferImageCopy` exist |
| Descriptor sets | Layout, pool, allocate, update and bind exist, used by the compute path only |
| Push constants in the DSL | `<pushConstant: #mat4 named: #mvp>` exists and the F's shaders use it |

## Decisions

These were settled in an interview before any code was written. They are the agreement; a change
to one of them changes this document in the same commit.

1. **Point 4 comes first, as its own refactoring**, before any texture code. Pharo's own
   refactorings do the moves and the suite stays green at each step.
2. **The texture is a checkerboard built in Pharo**, by a new `PVCheckerTexture`. No image file is
   shipped: the lesson's picture is not this project's to copy, and a repository path is not
   reachable under a Metacello load.
3. **Linear filtering with a full mip chain.** The sampler uses linear minification,
   magnification and mipmap modes.
4. **The GPU builds the mip levels**, with `vkCmdBlitImage`, one level from the one above, each with
   its own layout transition, as `gl.generateMipmap` does in the lesson. The scene first asks
   whether the format supports `SAMPLED_IMAGE_FILTER_LINEAR`. Without it the texture is built with
   one level, the scene records that its chain is missing, and the mip probe of the gate reports a
   skip rather than a pass.
5. **Each face's own rectangle maps to the whole texture**, 0 to 1 on both axes, so every face
   shows the full checkerboard. The vertex layout is x, y, z, u, v; the textured F carries no face
   colour.
6. **The shaders are written in the DSL.** The sampler is declared by
   `<combinedImageSampler: #sampler2D named: #checker set: #checkerSet binding: #checkerBinding>`
   and sampled by `checker sampleAt: uv`, which emits `OpImageSampleImplicitLod` so the hardware
   chooses the mip level. A pragma takes literal arguments only, so `set:` and `binding:` name
   class-side constants of the shader class, which the compiler asks for; no bare number stands in
   the pragma. The compiler learns `OpTypeImage`, `OpTypeSampledImage`, the `UniformConstant`
   storage class and the `DescriptorSet` and `Binding` decorations. `spirv-val` passes on every
   module emitted.
7. **The offscreen gate predicts each probe in Pharo.** For a probe, Pharo finds the face hit,
   its (u, v) and the checker square that falls under it, from the geometry and the matrix, through
   the inverse of the projection on `PVMat4`. The rule is computed, never a table.
   - Probes on a face seen straight on, near the middle of a square, are held to that square's
     colour within a small tolerance for linear filtering.
   - A depth-control probe is placed where the near face and the far face predict opposite squares;
     the same render with the depth test disabled shows the other colour there.
   - Probes in the two notches of the F show the clear colour.
   - One probe on a side seen at a steep angle shows a colour near the mean of the two checker
     colours, within a looser tolerance. It is the one check that the blits produced a chain.
8. **The checkerboard is 256 by 256 texels in 8 by 8 squares** of 32 texels, which gives 9 mip
   levels. Its colours are `(230, 230, 230)` and the lesson's `(200, 70, 120)`, both named
   class-side constants. The format is `R8G8B8A8_UNORM`: a linear format, so the mean of two texels
   is their arithmetic mean and Pharo can predict it.
9. **The names the tests use survive the inversion.** New abstract `PVWindowScene` and
   `PVOffscreenScene` sit under `PVVertexScene` and take the window and offscreen plumbing that
   exists twice today. `PVHelloTriangleScene`, `PVOffscreenTriangleScene`,
   `PVWindowColouredFScene` and `PVOffscreenColouredFScene` keep their names, each a small subclass
   naming its drawing. The drawn things are `PVTriangleDrawing`, `PVColouredFDrawing` and
   `PVTexturedFDrawing`, under an abstract `PVDrawing`, each answering its shaders, its vertex
   bytes, its vertex count, its push constant and its descriptor bindings. `PVTriangleScene` stays,
   holding only the helpers the tests send — `bytesPerFloat`, `floatsPerVertex`, `format`,
   `shaders` on the class side and `vertexDataSize` on the instance side — which forward to
   `PVTriangleDrawing`.
10. **One test changes, as a declared feature change.**
    `PVGraphicsTest >> testTheSharedSceneHoldsTheDevicePlumbingAndTheTriangleKeepsItsGeometry`
    states the shape of the old hierarchy — its superclass, its slots and its selectors — which is
    exactly what Point 4 turns round. It is rewritten to state the new shape: the plumbing in
    `PVWindowScene` and `PVOffscreenScene`, the geometry in `PVTriangleDrawing`. No other test
    changes in the refactoring.
11. **The window scene behaves as the coloured F's**: it turns the F in its own process until the
    OS close button, and a bounded `…With:` variant draws at most `exampleFrameCount` frames.
12. **Both scenes are built**, offscreen and window, and their examples join the others on
    `PVSceneExamples` as `openTurningTexturedF` and `renderedTexturedFOnThisMachine`.

## Not in this phase

Mouse interaction, perspective projection, anisotropic filtering, an sRGB texture, and an image
file loaded from disk.

## The phases

Each unit is finished when its tests pass, its example exists, its inspector view exists and
`run_critics` is clean on what it changed. A phase records below what closed it.

### Phase 1 — the inversion (Point 4)

1. `PVWindowScene` and `PVOffscreenScene` under `PVVertexScene`. The window and offscreen plumbing
   moves into them by Pull Up Method, and the duplicates are removed: `target`, `pixelAt:`,
   `destroyPresentation`, the class-side `on:extent:`, and the class-side runs `turnTheF` and
   `renderTriangle` with their bounded variants. The first failing test states that
   `PVOffscreenScene` defines `pixelAt:` and that neither `PVOffscreenTriangleScene` nor
   `PVOffscreenColouredFScene` does.
2. `PVDrawing`, `PVTriangleDrawing` and `PVColouredFDrawing`. The concrete scenes name their
   drawing; `PVTriangleScene` keeps only the forwarding helpers of decision 9.
3. The one declared test change of decision 10.

Then critics, the design review of this phase with its plan waiting for approval, and a commit.

### Phase 2 — bindings

`VkSampler`, `VkSamplerCreateInfo`, `VkDescriptorImageInfo`, `vkCmdBlitImage`, `VkImageBlit`, and
the filter, mipmap-mode and address-mode enums, generated one at a time from `vk.xml` through
`VkBindingGenerator >> generateStruct:` and `generateEnum:`, never `generateAll`, each with a class
comment written by hand.

### Phase 3 — mip levels on `VkImage`

A level count at creation, transitions over a range of levels, the blit chain of decision 4 and its
fallback.

### Phase 4 — `PVCheckerTexture`

The texture of decision 8. Its tests state the texel at any (u, v) at the full-size level and the
mean colour the smaller levels tend to.

### Phase 5 — sampling in SPIR-V and in the DSL

The opcodes, storage class, decorations and pragma of decision 6, with compiler tests that compile
the textured F's shaders and pass them to `spirv-val`.

### Phase 6 — `PVLetterF` texture coordinates and `PVTexturedFDrawing`

Texture coordinates per face, computed from the same outline, the x, y, z, u, v layout, and the
textured F's DSL methods on `PVKernelExamples`, named by `PVLetterFShaders`.

### Phase 7 — the offscreen textured scene and its gate

The scene, the descriptor set holding the combined image sampler, and the gate of decision 7.

### Phase 8 — the window scene, the examples, the documents

The window scene of decision 11, the examples of decision 12 with their inspector views, the
tutorial and architecture documents, the counts in `CLAUDE.md`, and the design review of the
feature.

## Status

All eight phases are done. Every non-device gate passes, and the device gates of Phase 7 and the
window gate of Phase 8 pass on this machine when run forked, one class at a time.

One regression surfaced on the device in Phase 7 and was fixed under the bug workflow: the Phase 5
extraction of `PVSPIRVEmitter >> emitInputParam:at:location:` took a variable's id before
interning its pointer type, so every vertex attribute stood before the type it names and
`vkCreateGraphicsPipelines` refused both letter F pipelines with `VK_ERROR_UNKNOWN`.
`PVCompilerTest >> testEveryVariableOfAShaderIsDeclaredAfterItsPointerType` now walks the words of
the four letter F shader methods. It went unnoticed because `spirv-val` is absent from this
machine, so every validity test of the suite skips.

The design review of the feature is recorded but not executed; the user decides which of its
points to take.
