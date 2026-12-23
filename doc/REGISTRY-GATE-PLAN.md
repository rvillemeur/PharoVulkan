# The registry gate

A plan to hold the hand-written Vulkan bindings to `vk.xml`, the Khronos registry the repository
carries at its root.

On 2026-12-22 a one-off comparison of every binding against the registry found that
`VkImageUsage class >> transferDstBit` answered 8, the storage bit, where the registry declares the
transfer destination bit at position 1. It had done so since commit `694c8c4`, and no test noticed:
the driver accepted images created with the wrong usage. It was fixed in `aa0078d`. The same
comparison showed that `VkXmlParser`, which the generator reads the registry through, cannot carry
such a check as it stands. This plan repairs the parser and turns the one-off comparison into a
gate the suite runs.

## What exists, and what is missing

| Need | State before this plan |
|---|---|
| Reading the registry | `VkXmlParser` parses types, top-level enums and commands; one test, `VkBindingsTest >> testTheParserReadsTheCommandsOfARegistry`, reads a registry built in memory |
| Bitmask values | The parser stores a `bitpos` entry's position as its value: bit 3 is stored as 3, not 8 |
| Unreadable values | Wrapped in `on: Error do: [ :e | 0 ]`, so a value the parser cannot read becomes 0 without a word |
| Vulkan SC variants | Members and parameters marked `api="vulkansc"` are kept beside their Vulkan twin, so some appear twice (`pStages`, `pCreateInfo`) |
| Promoted and extension values | Only top-level `<enums>` blocks are read. Values that `<feature>` (Vulkan 1.1 to 1.3) and `<extension>` blocks add to an enum are missing: `VkStructureType` parses with 49 values |
| A gate | Nothing. Constants, structure layouts and commands are checked against the registry by no test |
| Inspector views and examples | The generator package has neither, and may not depend on `PharoVulkan-Inspector`; `PharoVulkan-Examples` may not depend on the generator |

## Decisions

These were settled in an interview before any code was written. They are the agreement; a change
to one of them changes this document in the same commit.

1. **The gate reads the registry through `VkXmlParser`, repaired first.** The gate and the
   generator share one reader rather than the gate correcting the parser's output or carrying a
   reader of its own.
2. **The parser reads `<feature>` and `<extension>` blocks**, adding each
   `<require><enum extends=…>` entry to the enum it extends, in all four forms the registry uses:
   `value`, `bitpos`, `offset` (value = 1000000000 + (extension number − 1) × 1000 + offset, the
   extension number being `extnumber` when given, negated when `dir="-"`) and `alias`.
3. **The mapping from a constant to its registry name lives in the test class.** A rule derives the
   enum from the class name (the name itself, or with `FlagBits` appended) and the registry name
   from the selector (the enum's prefix followed by the selector in upper snake case). A class-side
   exceptions table on `VkRegistryTest` lists only what the rule gets wrong — enum overrides,
   selector overrides, classes that are not an enum, with a reason each. No production method is
   added to the constant classes.
4. **The gate checks three things:** every constant equals its registry value; every structure has
   the registry's member names in the registry's order; every `Vk` ffiCall names a registry command
   and passes it as many arguments as the registry declares. Field and argument types are not
   compared — the byte-size tests in `VkBindingsTest` guard the layouts. Structures that split a
   fixed array into fields or add alignment padding (`VkImageBlit`, `VkQueueFamilyProperties`,
   `VkPipelineColorBlendStateCreateInfo`, `VkPhysicalDeviceProperties`) declare it in the
   exceptions table.
5. **The gate is a test class of its own, `VkRegistryTest`, with a `TestResource`,
   `VkRegistryResource`.** The resource parses the checkout's `vk.xml` once per run, found through
   `IceRepository registry` as `PVDocumentationTest` finds its document; with no checkout it holds
   nothing and the gate skips. `VkBindingsTest` stays fast and free of the checkout. This is a
   second test class in `PharoVulkan-Bindings-Tests`, as `PharoVulkan-Graphics-Tests` already has
   two; the class comment says why.
6. **A stale exception fails the gate**, in either form: an entry naming a class, selector or field
   the bindings do not define, and an entry repeating what the rule already derives.
7. **Three artefacts follow the cycle:** an inspector view on `VkEnumDescriptor` listing each name
   with its value in hex (and its bit position for a bitmask); a `VkRegistryExamples` class whose
   `<sampleInstance>` example parses a registry built in memory with one core, one feature and one
   extension enum; and a class-side view on `VkRegistryTest` listing the exceptions table, each
   entry with its reason and whether the rule still needs it, asked of the predicate the stale
   tests use. Two dependency grants make room for them: `PharoVulkan-Generator` on
   `PharoVulkan-Inspector`, and `PharoVulkan-Examples` on `PharoVulkan-Generator`, in
   `PVArchitectureTest class >> allowedDependencies` and in `BaselineOfPharoVulkan`.

## Not in this plan

- No comparison of field or argument types.
- No completeness check from the registry to the image: a registry value the bindings do not
  declare is not a fault.
- No change to the generator's output: its field format, `ffiTypeFor:` and its selector naming stay
  as they are.

A wrong binding the gate finds is fixed under the bug workflow, in its own commit, and reported.

## The phases

### Phase 1 — the parser

Each fix starts with a failing test in `VkBindingsTest` on a registry built in `FileSystem memory`.
The first is `testTheParserReadsABitmaskBitAsItsValue`: a `type="bitmask"` enum with an entry at
`bitpos="3"` is stored as 8. Then: an unreadable value raises an error naming the entry; Vulkan SC
members and parameters are dropped; feature and extension entries are added in each of the four
forms.

### Phase 2 — the view, the example and the grants

`VkEnumDescriptor >> inspectorValues: aBuilder`, the two dependency grants, `VkRegistryExamples`.

### Phase 3 — the gate

`VkRegistryResource`, `VkRegistryTest` with its five tests, its exceptions table and its class-side
view.

### Phase 4 — close-out

Critics on every changed class, the suites with the device run forked, the counts in `CLAUDE.md`.

## Status

Planned 2026-12-22. Done 2026-12-22.

- Phase 1 repaired the parser in `a60d618`, `de6f01a`, `39dd2cd` and `fe33f59`: the real registry
  now parses with `VkStructureType` holding 1488 values.
- Phase 2 added the view, the example and the two grants in `a2f9b5c`.
- Phase 3 added the gate in `69d5f75`. It checks 202 constants, 82 structures and 88 commands, and
  its tables hold 34 entries, all still needed.
- The rule of decision 3 grew in the building, without changing the decision: the enum is the class
  name with one of five suffixes (none, `FlagBits`, `Bits`, `KHR`, `FlagBitsKHR`), and the
  selector is read either after that enum's stem, with the `KHR` tag the enum carries, or as the
  whole name after `VK` (`VkResult vkSuccess`, `VkRenderConfig sharingModeExclusive`). Names are
  compared without underscores and in lower case, so `type2D` and `TYPE_2D` meet without a
  snake-case rule. Beside the constant classes the gate reads the three classes that hold registry
  constants outside the `Constants` tag: `VkStructureType`, `VkResult` and `VkQueueFlags`. The
  design review below left only `VkResult` there.
- The gate found a second wrong binding while it was being built: `VkCommandPoolCreateFlag
  resetCommandBufferBit` answered 1, the transient bit, where the registry declares the reset bit
  at position 1. It was fixed in `0edc4e2`, with
  `VkBindingsTest >> testTheCommandPoolResetBitIsTheOneTheRegistryDeclares`.
- Phase 4: critics are clean on every changed class, the foreground suites pass, the forked device
  set ran 325 tests with no failure, and `CLAUDE.md` gives the suite as 940 tests over sixteen
  concrete test classes.
- Design review, 2026-12-23. `VkQueueFlags` duplicated `VkQueueFlag` and is gone (`ee818dc`), so the
  gate now checks 198 constants and its tables hold 33 entries. `VkStructureType` moved to the
  `Constants` tag (`34c1b7f`). The queue family finders name the bits they test (`674d70e`).
  `VkXmlParser` gained `textOfChildNamed:in:`, `resolveAlias:` and `enumFrom:` (`5f68c71`,
  `32468d1`, `f2fbe8a`), and reads the same types, commands and enums from `vk.xml` as
  before. The exception entries stay arrays judged by `perform:`: one method builds them, and the
  stale tests and the Exceptions tab share the predicates.
