# The third review, read over both projects

Source, now deleted; read it with `git show` at `f79de30`: `doc/REVIEW-3-PLAN.md`. The VectorGraphics
half is in that project's `doc/decisions/second-review.md`.

## Decided

- **At the end of a loop's entry block, each temporary has a register of its own.** Two temporaries
  that shared one were merged by the loop header, and `spirv-val` accepted the wrong module.
  `PVBlockSimulation >> withOneRegisterPerTemporary` does it with moves, which emit no instruction.
- **The blocks a loop header leads to are simulated from the temporaries the header leaves**, not
  from those of the entry block, so a temporary assigned in the condition reaches the body.
- **Both loop paths, scalar and compute, share one body**: `PVSPIRVEmitter >> emitLoopFrom:in:`.
- **A compiler test reads operands or compares computed values.** Validity and opcode counts let all
  three defects through.
- **The demonstrations left the library packages.** What stays, and why, is in `packages.md`.
- **The licence is MIT**, and continuous integration runs only the suites that need no real device.
- **The rules that made documentation grow were changed**: a view and an example only for an object a
  reader inspects, comments that state a present fact, finished plans reduced to a record.

## Measured

Coverage of the driver-free packages, methods / statement nodes: SPIRV 87 / 86 %, Compiler 91 / 85 %.
Some tests fail only under instrumentation, so these are low estimates. Bindings, Core, Compute,
Graphics and Generator were not measured.

## Known and not fixed

- A scalar `<gpu>` function returns the type of its first parameter, whatever it answers:
  `valueFunctionFor:in:` declares it so. An `i32` parameter with an `f32` result gives a module
  `spirv-val` refuses.
- The Pipeline tab of `VkGraphicsPipeline` shows the vertex stride and attribute count of the triangle
  for every pipeline.
- `PVCompilerArchitectureTest >> testEveryDeclaredOppositeOfTheCompilerPackageIsReciprocal` depends on
  the order of a list, which changes between images. Two tests of `PVSpirvArchitectureTest` need a
  device that reports cooperative matrices. Both suites stay out of continuous integration for that.
