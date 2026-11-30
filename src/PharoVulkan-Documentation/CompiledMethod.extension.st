Extension { #name : 'CompiledMethod' }

{ #category : '*PharoVulkan-Documentation' }
CompiledMethod >> pvCompileRecording [
	"A recording of my compile as a Vulkan kernel, unrun — send #record to it.

	 The message is here, on Pharo's own CompiledMethod, so that an example in
	 PharoVulkan-Examples can build one without naming a class of PharoVulkan-Documentation:
	 PharoVulkan-Documentation-Tests requires PharoVulkan-Examples, and a grant the other way
	 would close a loop. It is the same route the ArchDoc examples take through Package."

	^ PVCompileRecording new kernelMethod: self
]
