# The Vulkan bindings and their generator

Sources, now deleted; read them with `git show` at `79dfd52`: `LAYOUT-PLAN.md`, `DEFECTS-PLAN.md`, `doc/GENERATOR-PLAN.md`, `doc/REGISTRY-GATE-PLAN.md`.

## Structures

- **Every field is declared, and uFFI computes the offsets.** No offset is counted by hand. Use
  `defineFields`, not `compileFields`.
- **`initialize` writes nothing that depends on data.** uFFI runs it on every read through a pointer,
  `fromHandle:` included, so it would overwrite the memory read. Constants go through
  `initializeConstantFields`, guarded on a null store.
- **A pointer field is one pointer wide**, whatever it points at. A handle is declared as a handle.
- **An array behind a pointer is read by a named stride**, and allocated and freed by paired methods.

## Generator

- **`VkBindingGenerator` owns the protocol `generated` and writes nowhere else.** A method in another
  protocol is written by hand and never replaced.
- **What is bound is named on its class side**: `structureNames`, `enumNames`, `commandNames`. An enum
  gets every value of the registry. Structures held by value and handles follow by themselves.
- **The registry wins on names, order and fixed arrays**, with no exceptions table. A field uFFI would
  place elsewhere than C does is not installed.
- **It compares first and overwrites last.** Bitfields and unions are refused by name.

## The two checks

- `VkRegistryTest` compares the bindings with `vk.xml`: values, member names and order, commands and
  their argument count. A rule maps names; the exceptions stand in the test class with a reason each,
  and a stale exception fails. A registry value with no binding is not a fault.
- `VkBindingsTest` holds sizes and offsets written by hand from the C declarations. Generator and gate
  share one parser, so this is the only independent check. **Never derive its figures from the image.**

Accepted critics: many variables on a structure (one offset a field), many methods on `VkBindingsTest`.
