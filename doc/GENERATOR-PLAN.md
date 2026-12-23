# The binding generator

A plan to repair `VkBindingGenerator`, so that the Vulkan bindings can be generated again from
`vk.xml`, the Khronos registry the repository carries at its root.

The generator could not be used. It wrote the old `#((#name #type))` field format, typed enums,
nested structures, handles and fixed arrays as pointers, and wrote enums as subclasses of `Object`.
Of the 665 members of the 82 bound structures it typed 108 as pointers that are not. Every binding
of the last plans was therefore declared by hand, and `VkRegistryTest` compares names only, not
types or layouts.

## Decisions

These were settled in an interview before any code was written. They are the agreement; a change
to one of them changes this document in the same commit.

1. **The generator is repaired**, not retired.
2. **It rewrites existing bindings**, not only new classes.
3. **Hand-written comments move to the class comment.** The generator owns the methods in the
   `generated` protocol and writes nowhere else. A method outside that protocol is written by hand
   and is never replaced, even when the generator would derive one of the same name.
4. **The registry wins on layout.** Field names, field order and fixed arrays are those of the
   registry, with no exceptions table. Accessors such as `blendConstantRed:` stay, written by hand
   over the array. A field uFFI would place at another offset than C does is not installed.
5. **It covers everything**: structures, handles, enums and commands.
6. **A manifest names what is bound**, on the class side of the generator. It starts as what was
   bound on 2026-12-23. A bound enum gets every value the registry gives it. The structures a
   selected structure holds by value, and the handles it or a command names, are added by
   themselves.
7. **Derived names win.** A pointer argument loses its `p` prefix, a constant whose name would
   begin with a digit takes the last word of its enum in front, and a constant may not hide a
   selector every class understands. Selectors that differ are renamed.
8. **Compare first, overwrite last**, one kind of binding at a time.

Bitfields and unions are refused with an error that names the member. Project-made constants, such
as `VkRenderConfig`, are not registry entries and stay written by hand. `SpvBuilderGenerator` is
not part of this plan.

## The independent check

The gate and the generator read the registry through the same `VkXmlParser`, so a parser fault
would write a wrong binding and approve it. The size and offset tests of `VkBindingsTest` were
written by hand from the C declarations. They are the independent check, and their figures do not
change during this work; only a renamed field or selector may change in a test.

## The phases

1. This document.
2. The parser: fixed array lengths, bitfields, the type a typedef stands for, the structure type a
   member must hold, and tests for the gaps the first mutation run found. The mutation score on
   `VkXmlParser` was 75 and may not drop.
3. A layout calculator in plain Pharo, without uFFI, compared in memory with the 82 structures.
4. Structures and handles.
5. Enums.
6. Commands.
7. The gate loses the exceptions that no longer apply, the documents are corrected, and the feature
   gets its design review.

## Record

All seven phases are done, one commit each from phase 2 to phase 7.

- **Structures.** The 82 structures bound by hand are laid out as the calculator says, and every
  size and offset figure of `VkBindingsTest` held.
- **Enums.** A bound enum holds every value of the registry. An alias is not written: it is a second
  spelling of a value that has a name. Three hand names changed in what the views show.
- **Commands.** 87 commands, 47 of them under a new selector. Of the argument types, nine places
  differed from the hand-written ones. The ones that matter are handles that may be null: the
  registry marks them `optional`, and they are passed as `void*`, which takes a handle and a null
  address alike. `Vk class >> destroyInstance:`, written by hand and sent by nothing, is gone.
- **The gate.** `VkRegistryTest` has five tests more. Three say, one a kind of binding, that
  regenerating would write nothing and that the manifest names what is bound; one that a stamped
  `sType` is the one the registry requires; one that no constant hides an inherited selector. Its twelve remaining
  exceptions are all still needed. `enumOverrides` could be read from the manifest, and is not: the
  gate finds the enum of a class by its own rule, which is what lets it check the manifest.
- **The parser.** Its mutation score went from 75 to 89: 828 of 927 mutants killed. The second
  figure leaves out `resolveAliases`, whose mutants alone take longer than all the others.
