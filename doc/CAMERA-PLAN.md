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
