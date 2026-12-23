# The graphics path and its scenes

Sources, now deleted; read them with `git show` at `79dfd52`: `GRAPHICS-GPU-PLAN.md`, `doc/LETTER-F-PLAN.md`, `doc/TEXTURED-F-PLAN.md`, `doc/LIT-F-PLAN.md`,
`doc/CAMERA-PLAN.md`.

## What proves a picture

- **Pixels are proved offscreen**, by rendering and reading back. A window proves only that the loop
  runs and closes.
- **The expected pixel is computed in Pharo**, through the inverse projection, never read from a table.
  Scene and prediction ask the same camera and the same `PVPixelRule`. Tolerance is one step.
- **Depth has a control**: the same probe with the depth test off must show the other colour.
- **The mip chain has one probe**, on a side seen at a steep angle, near the mean of both colours.
- **A missing display or capability is a skip with its reason**, never a pass. Every graphics class is
  covered on a device or listed with a reason, and a test holds the list.
- **BGRA is converted in one place**, `PVOffscreenTarget >> pixelAtX:y:`.

## Scenes

- **A drawing is a collaborator of a scene**, not a level of its hierarchy. It answers shaders, vertex
  bytes, constants and bindings, and holds no device object.
- **`attributeComponents` alone declares what a vertex holds**; `VkGraphicsPipeline` derives locations,
  offsets and stride.
- **`PVMat4` is this project's own**, with Vulkan's depth range. PolyMath was refused: no third-party
  package.
- **Pushed constants stop at two matrices**, 128 bytes, the least Vulkan guarantees. More goes into a
  uniform buffer.
- **Lighting is in the fragment shader**: 0.2 + 0.8 times the clamped cosine, light from
  `(-0.6 0 -0.8)`. The kernel cannot ask a class for a constant, so the light is stated twice and a
  test holds both equal.
- **The checkerboard is built in Pharo**, linear format, 256 texels a side in 8 squares: nine mip
  levels, and a mean Pharo can predict. The device builds the levels by linear blits; a format that
  cannot do so gets one level.
- **What differs per letter is a second vertex buffer advanced once an instance.** The DSL has no sine
  or cosine, so the host sends both.
- **One frame is in flight**, so one buffer of each kind is enough.

## Left out

Window resize, several frames in flight, sRGB and anisotropic filtering, images from disk, a moving or
specular light, keyboard control.
