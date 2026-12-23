# The compiler from Pharo to SPIR-V

Sources, now deleted; read them with `git show` at `79dfd52`: `prompt.md`, `design-notes.md`, `CFG-PLAN.md`, `PHASE7-PLAN.md`, `doc/REVIEW-PLAN.md`,
`doc/REVIEW-2-PLAN.md`.

## Decided

- **It reads bytecode, and calls are monomorphic.** Types come from pragmas, so nothing has to be
  devirtualised. The Pharo compiler is the only producer, so a recogniser of its shapes is enough.
- **The recogniser accepts straight-line code, one selection, one loop, and one nest**: an outer loop
  whose body holds an inner loop. The nest was added after a tiled matrix product, built by hand,
  measured 4.4 times faster than the plain one at 512 a side. Any other shape raises `PVTypeError`
  with `'Unrecognized CFG shape'`.
- **There is no SSA stage.** `PVSPIRVEmitter` saves and restores its register map at a merge and writes
  `OpPhi` itself.
- **A `<gpu>` method with scalar parameters alone is a function, not a kernel.** It gets no
  `OpEntryPoint`, so `spirv-val` rejects it standing alone, and must. The kernel interface is a work
  item plus storage buffers.
- **The matrix order of a kernel is read from the grid** (`wi gridWidth`), so the grid must cover the
  matrix exactly. That saves a buffer of dimensions.
- **`<localSize: #(16 16 1)>` is a pragma**; the default is `#(64 1 1)`. `PVBenchmark` reads the element
  type and the local size from the kernel it is given.
- **A 16-bit matrix product accumulates in 32 bits.** Its gain over 32 bits is at most a tenth.
- **`PVKernelExamples` is a library of kernels**, in `PharoVulkan-Compute`, despite its name.

## Measuring

Benchmarks time the host's clock, report a median and a spread, and never run between window examples.
Intel Gen11 has no cooperative matrix. Lavapipe reports one: it proves correctness, never speed.
`PVCooperativeMatrixSurvey` keeps "somewhere on this machine" apart from "on the device in use".

## Refused

- A general structuriser.
- An entry point for a scalar function.
- Extracting classes from `PVSPIRVEmitter`: every group of its methods touches `module` and `regMap`.
- Deleting SPIR-V vocabulary because nothing sends it: the builder is a library.
