# Documentation drawn from the code

Sources, now deleted; read them with `git show` at `79dfd52`: `doc/ARCHDOC-PLAN.md`.

## Decided

- **It covers the compile route and the SPIR-V builder**, not the graphics or device route, and not the
  generated bindings.
- **The `documentation` group loads without `libvulkan.so.1`.** It is the only group that brings
  ArchDoc.
- **The compiler names AlgoTrace.** Its stages emit their phases with the data each produced, which a
  MetaLink cannot carry. Outside a recording a stage pays one message send.
- **The parts of the compiler are named for a reader's question**, and `PVSpirvValidator` is
  deliberately outside them.
- **The prose of a recording lives in the documentation package**, not in the stages.

## Refused

- Mermaid or SVG export: a copied picture drifts.
- A second recorded run, until the clamp kernel proves too thin a trace.
