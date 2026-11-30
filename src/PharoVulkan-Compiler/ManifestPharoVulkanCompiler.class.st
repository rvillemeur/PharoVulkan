"
Compiles a Pharo method into SPIR-V. `PVKernelCompiler compileMethod:` is the front door: it decodes the method's Sista bytecode, turns the stack machine into a register IR, infers the types the registers carry, splits the bytecode into basic blocks, recognises the loop and selection shapes the Pharo compiler produces, and hands the result to `PVSPIRVEmitter`, which writes the module through `PharoVulkan-SPIRV`. Nothing here talks to a driver: the package answers bytes, and `PharoVulkan-Compute` and `PharoVulkan-Graphics` are what load them onto a device.

The registers are never put into SSA form, and there is no SSA stage. `PVSPIRVEmitter` writes the `OpPhi` instructions a merge point needs itself, by saving its register map before an arm and restoring it after, so nothing downstream would read an SSA graph if one were built.

The tags follow the stages. `Pipeline` holds the seven stage classes, in the order they run: `PVBytecodeDecoder`, `PVStackSimulator`, `PVTypeInferencer`, `PVCFGBuilder`, `PVStructuredCFGRecognizer`, `PVSPIRVEmitter` and the `PVKernelCompiler` that drives them. `Bytecode` and `Registers` hold what the early stages pass between them, `Graph` the loop and selection nodes a recogniser answers, `Annotations` the three pragma readers that carry a kernel's declared parameter and output types, `Selectors` the table mapping a Pharo message send to a SPIR-V operation, `Types` the host-side type tokens and `PVWorkItem` — a kernel method runs on the host against these to produce the reference result a device run is compared against — and `Validation` the wrapper around the `spirv-val` command-line tool.

The package depends on `PharoVulkan-SPIRV` alone. It may not reference a driver class or a kernel: the one edge into `PharoVulkan-Compute` was the cooperative matrix order, which decision D3 moved down to `SpvCooperativeMatrixShape class >> canonicalOrder`.
"
Class {
	#name : 'ManifestPharoVulkanCompiler',
	#superclass : 'PackageManifest',
	#category : 'PharoVulkan-Compiler-Manifest',
	#package : 'PharoVulkan-Compiler',
	#tag : 'Manifest'
}

{ #category : 'documentation' }
ManifestPharoVulkanCompiler class >> archDocEntryPoints [
	"Where a reader of this package starts, in the order to read them, which is the prose of the
	 route said in a form a tool can read. PVKernelCompiler runs the whole route and names every
	 stage of it, PVBytecodeDecoder reads the Pharo bytecode the route starts from, and
	 PVSPIRVEmitter writes the words it ends at. What is between those two is understood once
	 both ends are.

	 A pragma-free literal array on the manifest, which is where Pharo already keeps what a
	 package says about itself, so this package names no class of the documentation library."

	^ #( #PVKernelCompiler #PVBytecodeDecoder #PVSPIRVEmitter )
]

{ #category : 'code-critics' }
ManifestPharoVulkanCompiler class >> ruleClassNotReferencedRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGClassDefinition #(#PVVec3)) #'2026-11-06T18:06:30.502851-05:00') )
]
