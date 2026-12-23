# Several F's and a camera

Five lit letter F's on a circle, seen in perspective through a camera, as three window examples: the
camera circles, the letters turn as well, and the reader moves the camera with the mouse. The two new
Vulkan notions are per-instance vertex data and a uniform buffer. Agreed on 2026-12-23.

## Decisions

1. **The scene is a circle of five F's.** It asks for a perspective, a look-at view and letters that
   hide one another, with the least data an instance can carry.
2. **What differs per letter comes from a second vertex buffer, advanced once per instance.** Five
   floats: `place`, and `heading`, the cosine and the sine of the letter's own turn, because the DSL
   has neither function. The host rewrites the hundred bytes each frame. The shader reads them as
   plain parameters, so the DSL does not change for them.
3. **The uniform block holds one matrix, `viewProjection`,** declared by a pragma of its own:
   `<uniform: #mat4 named: #viewProjection set: #cameraSet binding: #cameraBinding>`. Several
   members in one block wait until something needs them.
4. **`PVCamera` holds the eye, the target and the lens.** The scenes, the uniform buffer and the
   pixel rules ask the same camera, so prediction and picture cannot disagree. `PVMat4` gains the
   perspective and the look-at matrix.
5. **The mouse orbits.** A drag turns and raises the eye, the wheel brings it nearer, within limits.
6. **One new vertex kernel serves the three examples.** The fragment half is the lit F's, unchanged.
7. **The gate probes chosen pixels.** Each letter is a `PVProjectedLetterF` under the camera's
   matrix times its own, all of them share the ray of a pixel, and the nearest hit over the letters
   says what the pixel shows.
8. **A drawing still holds no device object.** The uniform and the instance buffers belong to a
   descriptors class, and a scene calls one hook before it records a frame. The hook does nothing
   for a drawing that has nothing to rewrite. One frame is in flight, so one buffer of each is enough.

Not built: a light that moves or that sits in the uniform block, keyboard control or free flight, a
matrix per instance, several frames in flight, textured F's on the circle.

## Steps

One local commit each.

1. `PVMat4`: perspective and look-at. `PVProjectedLetterF >> pixelOf:` divides by the fourth
   coordinate.
2. `PVCamera`.
3. The `uniform:` pragma.
4. The uniform buffer in the descriptor layout and set.
5. The instance binding of the pipeline, the bind of two buffers and the instanced draw.
6. The kernel, the shader pair, the placements and the hook before each frame.
7. `PVProjectedLetters` and the offscreen scene with its pixel rules.
8. The window with the circling camera.
9. The letters that turn, in a window and offscreen.
10. The mouse.
11. Documents, counts, mutation analysis, design review.

## Record

Steps 1 to 11 are done, on 2026-12-23. The design review of the feature is a plan of its own, agreed
before anything is edited.

- **Examples.** `openLetterCircle`, `openTurningLetterCircle` and `openSteeredLetterCircle` of
  `PVSceneExamples` open the three windows; `renderedLetterCircleOnThisMachine` renders the circle
  with no window.
- **The turning letters go round a whole number of times for one of the camera,** so the run ends on
  the picture it began with. Their offscreen render proves that each heading reaches its own letter,
  which the still circle cannot: there a heading follows from a place.
- **The mouse.** A scene class answers the handler of its window from `newWatcher`, and a run hands
  that handler to the scene. The camera moves on a cylinder, within 500 above and below the letters
  and between 325 and 1200 from the middle. The tests build the events in memory; no test moves a
  real mouse.
- **Existing tests changed, as agreed.** `PVExamplesTest` lists `showTheCircle` and counts ten window
  examples.
- **Mutation analysis,** with tests that need no device: 97 on the cameras, the mouse, the placements
  and the drawings (593 mutants), 96 on the changed compiler methods (232), 90 on
  `PVProjectedLetters` (238) and 94 on the offscreen scene (71). Eight tests were added for what it
  found. The kernel, the inspector rows, the descriptors and the pipeline were left out. Most
  survivors change nothing a caller can see; one real gap is left, that a gap probe lies halfway
  between its two letters and not merely where nothing stands.
- **Design review,** agreed and done on the same day, in four commits. `writePlacements:` fills its
  buffer through `VkBuffer >> putF32s:` instead of a loop of its own. The rules of the circle read
  the turn of a letter from the projection, which holds the placements already. A probe is a
  `PVLetterProbe` with a pixel, a letter and a face, where it was a pair inside a pair; five tests of
  this feature were rewritten for it, as agreed, and one was added. `VkPipelineExamples` shows the
  binding that advances an instance at a time. Left alone: the messages the circle scenes inherit
  from the single lit letter and do not use, and `showTheCircle`, which follows the other scenes.
