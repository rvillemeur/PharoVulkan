# PharoVulkan — CLAUDE.md

Guidance for Claude Code in this repository: commands, constraints and traps. How the code works is
in `doc/architecture.md`; why it is that way is in `doc/decisions/`.

PharoVulkan has two goals: expose Vulkan through uFFI, and compile Pharo methods to SPIR-V for compute
and graphics.

## Loading

```smalltalk
Metacello new
    baseline: 'PharoVulkan';
    repository: 'github://rvillemeur/PharoVulkan:main/src';
    load
```

`README.md` and `doc/architecture.md` list the groups. `spirv` and `compiler` load on a machine with no
`libvulkan.so.1`; `documentation` is the only group that brings ArchDoc.

## Running tests

- Each code package is covered by the package named after it with `-Tests`. `PharoVulkan-Tests` holds
  the gates over the whole project: architecture, document and examples.
- **Never run the whole suite in the development image.** The device classes (`VkCoreTest`,
  `PVComputeTest`, `PVGraphicsTest`, `VkImageTest`) can take it down. Commit first, then run each one
  alone.
- `PVGraphicsTest` opens windows and waits for a display.
- A test that needs a checkout, a device or `spirv-val` skips without it. Read the skips before
  trusting a green run.
- Ask each concrete class for `testSelectors size`: a package-level count adds the tests of the
  abstract `PVArchDocReadingTest` twice.
- `.github/workflows/tests.yml` runs the packages that need no real device.

## Packages

- Source is `src/<PackageName>/` in Tonel, written by Iceberg. Edit through the image, commit from the
  image. A shell `git commit` detaches the image from the branch: `git add` a document, then commit
  from the image.
- `PVArchitectureTest class >> allowedDependencies` says which package may name which, and
  `allowedExternalDependencies` which outside package. This file does not. Add a dependency to the
  table and to `BaselineOfPharoVulkan` in the commit that needs it.
- **Never write or edit a method of the protocol `generated`.** To bind a structure, an enum or a
  command, add its registry name to `VkBindingGenerator class >> structureNames`, `enumNames` or
  `commandNames` and generate again. `VkRegistryTest` fails when bindings and registry disagree.
- **Never derive a figure of `VkBindingsTest` from the image.** Its sizes and offsets are written from
  the C declarations, and are the only check independent of the parser.

## Coding conventions

These are hard constraints — not suggestions.

- **Idiomatic Pharo Smalltalk.** No Java-style getter/setter pairs; use direct
  accessors. Prefer message sends over conditionals where natural.
- **CR-only line endings in all Pharo source.** LF is forbidden. A string literal that holds a newline
  uses `String cr`. `compile_method` converts a real newline; source handed to
  `compile:classified:` must already hold CR.
- **Every class has a class comment.** One paragraph: purpose + key methods.
  Write it via the `comment:` class-side message or the class definition.
- **No WHAT comments.** Only the reason behind an invariant, a constraint or a workaround. A comment
  states a present fact: no phase number, plan section or dated measurement.
- **All public API covered by tests.** One test class per subject, in the `-Tests` package of the code
  it covers. A new subject gets a class of its own rather than more tests in a large one.
- **A compiler test proves the result, not only the shape.** It validates the module, and compares
  what the module computes with what the same method answers in Pharo.
- **A domain object a reader inspects gets an example and an inspector view.** Other classes need the
  test alone. `PVExamplesTest` holds the shape of both.
- **No magic values.** Every numeric or string constant that carries meaning
  must be declared as a named class-side method or a pool constant — never
  written inline. Examples:
  - Wrong: `flags := flags | 16r10000000`
  - Right: `flags := flags | self sdlWindowVulkan`
  - Wrong: `header nextPutAll: #[3 2 35 7]`
  - Right: `header nextPutAll: SpvModule magic`
  This applies to opcodes, bitmasks, enum values, SPIR-V word counts,
  capabilities, addressing and memory models, Vulkan structure types, and layout binding indices.
- **No modifications to existing Pharo code.** Never edit a method or class
  defined outside this project. Two legitimate extension mechanisms exist:
  - **Class extension methods**: add new methods to an existing class by
    defining them inside a `PharoVulkan-*` package. In Pharo/Iceberg these
    appear with a `*pharovulkan-*` protocol tag. Use this for adding
    accessors or hooks that existing classes do not have.
  - **Subclassing**: when overriding existing behaviour (e.g. a driver
    method), subclass the existing class and register the subclass.
    Never patch or wrap the original method.
  Every extension method must carry a comment naming the target class and
  the reason the extension is here rather than upstream.
  When in doubt, subclass over extending.
- **No third-party Pharo packages in the Vulkan code.** System libraries
  (`libvulkan.so.1`, `libSDL2.so`) are acceptable. Pharo packages from external
  repositories are not, with one exception, bounded here: the two documentation libraries, `ArchDoc` and `AlgoTrace`.
  - `ArchDoc` is reachable from `PharoVulkan-Documentation` alone, which is in
    the `documentation` group and in no other. A load of `bindings`, `spirv`,
    `compiler`, `core`, `compute`, `graphics` or `default` fetches nothing new.
  - `AlgoTrace-Core` is named by `PharoVulkan-Compiler`, so a load of
    `compiler` or `default` does fetch it. That is the cost of recording the
    compile route from the inside: the seven stages emit named phases carrying
    the data each one produced, which a MetaLink crossing cannot. The package
    names no user-interface class, so the groups still load in an image with no
    Spec and no `libvulkan.so.1`.
  - Nothing else. A third external package needs this bullet changed again, and
    neither library may be named by `PharoVulkan-Bindings`, `-SPIRV`, `-Core`,
    `-Compute`, `-Graphics` or `-Generator`. `PVArchitectureTest class >>
    allowedDependencies` and `allowedExternalDependencies` are what hold that,
    not this file.

## Key design decisions (frozen)

Do not revisit one without updating this file and the record in `doc/decisions/`.

| Decision | Choice | Reason |
|---|---|---|
| Type annotations | Pragmas: `<gpu>`, `<param: #f32 named: #x>` | Minimal syntax, parsed at compile time |
| `globalId` access | `WorkItem` object passed as method parameter | Clean OOP, no pseudo-globals |
| Sync API | `VK_KHR_synchronization2` only | No legacy sync primitives |
| SSA algorithm | None. `PVSPIRVEmitter` saves and restores its register map at a merge point and writes `OpPhi` itself | The recogniser's few shapes need no general construction |
| CFG structuring | Pattern recognizer (not general) | Pharo compiler is sole producer |
| DSL scope | Monomorphic calls only | Eliminates devirtualization |

## SPIR-V binary format

SPIR-V is a little-endian stream of 32-bit words.

Header (5 words):
```
0x07230203   magic
version      0x00010500 = 1.5
generator    0x00000000 (custom)
bound        highest result id + 1
schema       0
```

Instruction encoding: `[(wordCount << 16) | opcode]` then operands.
All types, constants, and decorations must appear before functions.

`spirv-val` must pass on every module that has an entry point; a failure is a compiler bug. A `<gpu>`
method whose parameters are all scalars is the exception: it compiles to a function with no
`OpEntryPoint`, which the validator rejects. Check such a function by calling it from a kernel that
validates.

## Documents

| File | Holds |
|---|---|
| `README.md` | Loading, first steps, known limits |
| `doc/architecture.md` | Packages, key classes, compile and render flows |
| `doc/*-tutorial.md` | Compute, graphics, and the vector and matrix DSL |
| `doc/decisions/` | What was decided, why, and what was refused |
| `doc/REVIEW-3-PLAN.md` | The live plan, for this repository and VectorGraphics |

A finished plan becomes a one-page record in `doc/decisions/`. No hand-written count in a document
unless a test checks it.
