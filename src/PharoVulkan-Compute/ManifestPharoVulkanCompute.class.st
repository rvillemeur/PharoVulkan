"
Compute dispatch: everything between a kernel and the numbers it answers.

PVComputeKernel is the runner — it compiles a Pharo method carrying <gpu> to SPIR-V through PharoVulkan-Compiler, builds a VkComputePipeline over a descriptor set layout, dispatches on a device from PharoVulkan-Core and reads the result buffers back. The Descriptors and Pipeline tags hold the Vulkan objects that path needs: a pool, the sets allocated from it, the layout a shader names its bindings through, and the pipeline layout both this package and the graphics pipeline build on.

The Kernels tag holds the kernel sources themselves. PVKernelExamples is a library of annotated methods rather than a set of examples: benchmarks, comparisons and the graphics shaders all compile methods out of it. PVSpirvKernel is the superclass of a module built instruction by instruction, which is how a compiled module is checked against one written by hand; PVCooperativeMatrixKernel is one.

Benchmarks holds the tool that times a kernel its caller names: PVBenchmark, the result it reports through, and PVDeviceRun, which owns the buffers of a run. The runs that only demonstrate something, a comparison of two kernels or a probe of the opcodes, are in PharoVulkan-Examples.

This package reaches down to the bindings, the constants, PharoVulkan-Core and the compiler, and nothing reaches it but PharoVulkan-Graphics, the examples and the tests.

"
Class {
	#name : 'ManifestPharoVulkanCompute',
	#superclass : 'PackageManifest',
	#category : 'PharoVulkan-Compute-Manifest',
	#package : 'PharoVulkan-Compute',
	#tag : 'Manifest'
}
