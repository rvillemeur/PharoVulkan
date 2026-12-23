# PharoVulkan — third architecture and code review, with the plan that follows from it

Written 2026-12-23, against `bce2a17`. The review read PharoVulkan and VectorGraphics together. This
document holds the PharoVulkan findings, the rules both projects share, and the order of work for
both. The VectorGraphics findings are in `VectorGraphics/doc/REVIEW-2-PLAN.md`.

Points are executed one at a time, each on the user's word. All eight are done.

## Verdict

Both projects are healthy and their architecture is sound. One defect comes first: the compiler
silently miscompiles some loops. After that, the main cost is the volume of documentation and the
rules that make it grow.

**Good, and to be kept:** short methods (median 2 to 3 lines), dependency rules held by tests,
independent oracles (`vk.xml`, live Cairo), few critics, no empty handler, honest measurements,
clear commits.

## Baseline

- Ten driver-free test packages of the two projects, run without instrumentation: 1164 tests, no
  failure, no skip. No device suite and no window suite was run for this review.
- Coverage, methods / statement nodes: `PharoVulkan-SPIRV` 87 / 86 %, `PharoVulkan-Compiler`
  91 / 85 %. Some tests fail only under instrumentation, so these are low estimates.
- Coverage was not measured for Bindings, Core, Compute, Graphics and Generator.

## Findings

### Defects in the compiler

**A. Temporaries that share a value before a loop are merged inside it.**

```smalltalk
a := data at: id x.
s := a.
i := 0.
[ i < 4 ] whileTrue: [ s := s + a. i := i + 1 ].
out at: id x put: s
```

The module computes `s + s`, not `s + a`. `s := a` gives both temporaries one register, and the loop
header then redirects that register to the phi of `s`, so every read of `a` reads `s` too. `spirv-val`
accepts the module. The loop kernels of `PVKernelExamples` all start their carried temporaries from
constants, so none is affected.

**B. A scalar `<gpu>` loop types every phi as its first parameter.** With an `f32` parameter and an
integer counter it emits `OpPhi %float %int_0`, which `spirv-val` refuses. The refusal is hidden
because a scalar function is already reported invalid for having no entry point.

Both passed the suite because the loop tests check the magic word, the validity or the opcode
counts, and never which operands an instruction reads.

### Complexity

- `PVSPIRVEmitter` has 177 methods. `compileLoop:annotation:` is 87 lines with 21 temporaries and
  repeats by hand what the compute path does through shared steps. Defect B lives in that copy.

### Code to remove, move or narrow

- `PVSPIRVEmitter >> compileShaderKernel:` was empty and had no sender. Removed.
- `PVOpcodeProbeKernel`, the comparison classes and the triangle and letter F scenes are
  demonstrations living in library packages.
- Inspector code is a noticeable share of production code: 9 % in one project and 14.5 % in the
  other, with 367 views and 485 examples over both.
- Many comments tell the history of the code instead of stating what holds now.

### Documentation

- About 243 000 words of Markdown, mostly finished plans.
- Six plans at the root of the working directory belong to VectorGraphics: `VECTORCANVAS-PLAN.md`,
  `VECTORCANVAS-PRESENT-PLAN.md`, `FONT-PLAN.md`, `CANVAS-SPLIT-PLAN.md`, `FONTS-LOAD-PLAN.md`,
  `VULKAN-DEP-PLAN.md`.
- `README.md` says "No third-party Pharo packages" with no mention of the ArchDoc and AlgoTrace
  exception.
- The documents of the two projects disagree on whether PharoVulkan is published.
- There is no root licence, no `.gitignore` and no continuous integration.

## Proposed rule changes

For every Pharo project:

1. A view and an example are required for a domain object a reader inspects, not for every class.
2. A comment states a present fact. No unit number, plan section or dated measurement.
3. A finished plan becomes a one-page decision record, in the repository that owns the subject.
4. No hand-written count in a document unless a test checks it.
5. A handler catches the narrowest error class that fits.
6. Coverage and mutation runs happen in a throwaway image.

For PharoVulkan:

1. A compiler test validates the module, and compares what it computes with what the same method
   answers in Pharo.
2. State the scalar exception to "`spirv-val` must pass", or validate scalar functions another way.
3. Delete from `CLAUDE.md` the finished phase instructions, the old MCP recipes and the SDL2
   specification.
4. One test class per subject, instead of one per package.

## Order of work, both projects

| # | Work | Gain | Risk | Status |
|---|---|---|---|---|
| 1 | Failing tests, then fix defects A and B | very high | medium | done |
| 2 | Commit `VectorGraphics-Vulkan`, add the extension gate | high | low | done |
| 3 | Correct false documentation; add licence, `.gitignore`, CI for driver-free groups | high | low | done |
| 4 | Change the rules, archive finished plans | high | low | done |
| 5 | Delete dead code, narrow the broad handler | medium | low | done |
| 6 | Cover `VectorGraphics-Engine` and the SVG commands | medium | low | done |
| 7 | Extract the glyph record reader, split `VGTiledFillEncoding` | medium | medium | done |
| 8 | Move demonstration classes out of library packages | low | medium | done |

Point 2 before anything else that loads `VectorGraphics-Vulkan`: see its section in the other plan.

## Point 1 — the two loop defects

**Tests first**, in `PVCompilerTest` over kernels of `PVCfgShapeFixture`. They read the operands of
the emitted instructions:

- an accumulator started from a value the loop still reads;
- two accumulators started from one value;
- the same sharing at the outer and at the inner entry of a nested loop;
- a scalar loop whose accumulator starts from the parameter it also reads;
- a scalar loop whose counter and accumulator have different types.

**Fix A.** At the end of a loop's entry block, each temporary gets a register of its own. A
temporary that shares one receives a `#move` to a fresh register. A move emits no instruction, so
the modules that were right do not grow.

**Fix B.** `compileLoop:annotation:` uses the simulations, the inferred types and the block steps of
the compute path. Only its parameters and its returned value stay its own.

**Status.** Both fixed.

- Five new tests failed first, for the reasons above, and pass now. The compiled modules of the
  three shapes were also read in `spirv-dis` form, and each addition takes the operands its source
  names.
- Every kernel of `PVKernelExamples` and of the older fixtures that compiled before compiles to the
  same bytes now.
- `PVBlockSimulation >> withOneRegisterPerTemporary` is fix A. `PVSPIRVEmitter >> emitLoopFrom:in:`
  is the one body both loop paths now share, and `compileLoop:annotation:` went from 87 lines to
  18.
- `PVComputeTest >> testLoopsOverSharedValuesOnDevice` compares the numbers the device computes
  with those worked out from the source, and passes.

**Found on the way, fixed: defect C.** A temporary assigned in a loop's condition was not seen by
the body. In `[ t := b at: i. t < 4.0 ] whileTrue: [ s := s + t. ... ]` the body added the value `t`
had before the loop, and `spirv-val` accepted the module.

- The blocks a header leads to are now simulated from the temporaries the header leaves, in the
  single and in the nested loop. They were simulated from those of the entry block.
- In a nested loop, the inner loop takes over no register the outer condition assigned, because the
  exit reads it: `PVBlockSimulation >> withOneRegisterPerTemporaryKeeping:`.
- The tests failed first. Both modules were read in `spirv-dis` form, and every other `<gpu>` method
  loaded in the image, those of VectorGraphics included, compiles to the same bytes as before.
- `PVComputeTest >> testLoopsAssigningInTheirConditionOnDevice` passes on the device.

**Found on the way, not fixed.**

- **D. A scalar function returns the type of its first parameter**, whatever it answers.
  `valueFunctionFor:in:` declares it so. An `i32` parameter with an `f32` result gives a module
  `spirv-val` refuses.

## Point 3 — documentation, licence, continuous integration

**Status.** Done. The VectorGraphics half is in the other plan.

- `README.md` names the published repository, the two Pharo libraries it fetches and the
  `documentation` group. `LICENSE` is MIT.
- `.smalltalk.ston` runs the suites that open no window and dispatch nothing. It was run locally with
  smalltalkCI on Pharo 14 and Mesa's software driver. The GitHub workflow itself has not run before
  the first push.

**Found on the way, fixed.** `VkStructure class >> layoutRows` raised an error in a freshly loaded
image for a structure nothing had instantiated: uFFI writes the offsets only when it compiles the
specification.

**Found on the way, not fixed.** Both are why the two architecture suites are not in the CI list.

- `PVCompilerArchitectureTest >> testEveryDeclaredOppositeOfTheCompilerPackageIsReciprocal` compares
  a list whose order changes from one image to another. It failed in one load and passed in the next.
- Two tests of `PVSpirvArchitectureTest` need a device that reports cooperative matrices.

## Point 8 — demonstrations out of the library packages

**Status.** Done.

- From `PharoVulkan-Compute` to `PharoVulkan-Examples`: the opcode probe, the tiled matmul kernel, the
  subgroup reduction and the three comparisons. `PVBenchmark`, its result and `PVDeviceRun` stay: they
  time a kernel the caller names. `PVKernelExamples` stays: library classes compile methods out of it.
- From `PharoVulkan-Graphics`: every scene, drawing, shader pair, texture and piece of geometry of the
  triangle and of the letter F. What a scene inherits stays.
- `PVGlslTriangleShaders` stays, because `VkGraphicsPipeline` lays its vertices out from it when the
  caller names no pair, and an existing test pins that default.
- `PharoVulkan-Graphics` no longer names `PharoVulkan-SPIRV`.

**Found on the way, not fixed.** The Pipeline tab of `VkGraphicsPipeline` shows the vertex stride and
attribute count of the triangle for every pipeline, whichever shader pair it was built from.
