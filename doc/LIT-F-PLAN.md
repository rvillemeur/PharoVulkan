# The lit letter F

One directional light on the solid letter F, as an example of its own beside the coloured and the
textured F. Agreed on 2026-12-23.

## Decisions

1. **A second pushed matrix.** The normals are stored in the letter's own space. The vertex half
   turns them with the turn matrix, pushed after `mvp` in the same block, so the light stays fixed
   while the letter turns. Two matrices take 128 bytes, the smallest `maxPushConstantsSize` Vulkan
   guarantees: the next pushed value needs a uniform buffer.
2. **Brightness is computed in the fragment half.** Normal and colour are the first two values one
   pair of this project passes between its stages.
3. **Six new colours.** The front and the back of the three rectangles of `PVLetterF` get a hue of
   their own, as bright as the sides. The shadow painted into the back goes: darkness comes from the
   light. The coloured F changes with it, since both draw the same letter.
4. **An ambient floor.** `brightness = 0.2 + 0.8 * clamped (normal dot light)`. A face lit head-on
   shows its exact colour, an unlit one a fifth of it.
5. **The light comes from `(-0.6 0 -0.8)`**, a unit vector from the letter towards the light: level,
   beside the viewer, to the left. The letter turns about y only and is seen without perspective, so
   its top and bottom never show and a height would only dim the rest. Off centre, a normal turned
   the wrong way shows in the picture. The direction is a literal of the kernel, and a test holds it
   to the one the pixel rules read.
6. **One list, `attributeComponents`,** declares what a vertex holds for a shader pair. It replaces
   `secondAttributeComponents`, and `VkGraphicsPipeline` works out locations, offsets and stride
   from it.

Not built: a uniform buffer, a camera, several F's, specular light, a light that moves, light on the
textured F.

## Steps

One local commit each.

1. `attributeComponents`.
2. The six colours.
3. The compiler makes several `<pushConstant:named:>` the members of one block, in order.
4. The two kernels, `PVLitFShaders`, and the vertex data with normals.
5. `PVLitFDrawing` and `PVOffscreenLitFScene`, with its pixel rules.
6. `PVWindowLitFScene`.
7. Documents, counts, mutation analysis, design review.

## Record

Steps 1 to 7 are done, on 2026-12-23. The design review of the feature is a plan of its own, agreed
before anything is edited.

- **The compiler.** Several `<pushConstant:named:>` pragmas become the members of one block, in the
  order they are written, each with its offset. `PVTypeAnnotation` shows the block in a tab.
- **The gate.** `PVOffscreenLitFScene` predicts a colour for the middle of every face a viewer sees
  at the turn it stands at. The suite renders it at four turns: square on (0.84 of its colour),
  facing the light (1.0), turned away from it but still seen (0.2), and showing its back.
- **The light is stated twice,** as literals of the kernel and as constants of `PVLitFShaders`,
  because a kernel cannot ask a class for a constant. A test holds the two sets equal.
- **Existing tests changed, each agreed first.** The attribute test of the textured pair (step 1),
  the example counts of `PVCompilerArchitectureTest` (step 3), and the window examples
  `PVExamplesTest` counts and lists (step 6).
- **A shared test helper hid three scenes from the coverage test.** It counts a class as reached
  from a method that both names it and builds a context, so the helper takes the context from its
  caller.
- **Mutation analysis,** with tests that need no device: 93 on the new and changed graphics methods
  (328 of 350 mutants killed, 87 before three tests were added), 99 on the changed compiler methods
  (one of 154 alive). The two kernels, the inspector rows and the attribute descriptions of
  `VkGraphicsPipeline` were left out.

### Design review

Four points, agreed and done on 2026-12-23, one commit each, with the 1001 tests passing after each.

1. `PVOffscreenScene >> clearedRuleAt:` builds the rule of a cleared pixel, which four scenes each
   wrote.
2. `PVMat4 class >> dot:with:` is the one dot product of three coordinates. The face, the projected
   letter and the light of the shaders each had their own.
3. `PVOffscreenLitFScene >> predictedRulesOn:testingDepth:` joins two lists built by a method each:
   the rules of the faces and the rules of the notches.
4. Comments that counted two or four F examples no longer count them.

The mutation score is 93 before and after: 351 of 377 mutants killed, the two pulled-up or moved
methods included.

Left as they are: `pixelRules` written alike in the textured and the lit scene, which is two copies
and not three; the light figures stated in the kernel and in `PVLitFShaders`; and
`PVSPIRVEmitter >> emitPushConstantBlockOf:`, long but one sequence.
