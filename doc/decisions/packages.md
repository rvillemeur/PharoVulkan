# How the project is cut into packages

Sources, now deleted; read them with `git show` at `79dfd52`: `PACKAGE-PLAN.md`, `doc/REVIEW-PLAN.md`, `doc/REVIEW-2-PLAN.md`.

## Decided

- **The compiler and the SPIR-V builder never name Vulkan**, so they load without `libvulkan.so.1`.
- **A thing two layers need lives below both.** `PVTypeError` is in SPIRV, `VkPipelineLayout` in Core,
  the policy constants in `VkRenderConfig`.
- **`Vk`, the foreign calls, stands beside its structures** in Bindings.
- **The Pharo twin of a DSL selector lives with what it names**: `asF32`, `subgroupSum` and `clamp:to:`
  in Compiler, `asF16` in Core, the cooperative matrix pair in Compute.
- **A dependency is stated twice**, in `PVArchitectureTest class >> allowedDependencies` and in the
  baseline, and a test compares the two.
- **Compute-Tests may require Compiler-Tests**, for `PVCfgShapeFixture`.
- **A fixture and a method the user is told to write stay with their subject**; other examples are in
  `PharoVulkan-Examples`.
- **A demonstration is not library code**: the triangle and letter F scenes, the kernel comparisons
  and the opcode probe are in `PharoVulkan-Examples`. What a scene inherits stays in Graphics.
- **`PVGlslTriangleShaders` stays in Graphics**: it is the pair `VkGraphicsPipeline` lays vertices out
  from when its caller names none, and tests read that layout by name.

## Traps when moving code

- Move a class through the image, handing the package object, not its name.
- Rename with `PackageOrganizer >> renamePackage:to:`.
- A scan of dependencies asks `package methods`, which includes extension methods, and descends into
  nested blocks.
- A test over a population first asserts that the population is not empty.

## Refused

- One home for the byte masks five packages repeat: they may not depend on each other.
- Splitting `VkBindingsTest`, and renaming protocols for uniformity.
