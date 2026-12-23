"
Runnable examples of this project, one click each, and the demonstrations they show.

Every class-side <sampleInstance> method of PharoVulkan lives here, on a class named after its subject and ending in Examples. Beside them stand the classes that exist to demonstrate something rather than to be built on: the comparisons of two kernels, the subgroup reduction, the module that sends every opcode once, and the scenes of the triangle and of the letter F with their drawings, their shaders and their geometry.

A scene keeps the class-side method that opens its window, such as renderTriangle, because a scene a reader writes inherits it. Load the examples group to subclass one.

Nothing in the project may depend on this package but the tests. It is the top of the dependency order and may reach into any other package.

"
Class {
	#name : 'ManifestPharoVulkanExamples',
	#superclass : 'PackageManifest',
	#category : 'PharoVulkan-Examples-Manifest',
	#package : 'PharoVulkan-Examples',
	#tag : 'Manifest'
}

{ #category : 'code-critics' }
ManifestPharoVulkanExamples class >> ruleReClassNotReferencedRuleV1FalsePositive [
	"An example class is a click target. Nothing sends to it by design: it holds the
	 examples a reader opens from the browser, so a reference from production code would
	 mean an example had become part of the library. The classes listed here are the ones
	 no test happens to name either."

	^ #( #( #( #RGClassDefinition #( #SpvTypeExamples #VkCommandExamples #VkRenderPassExamples #VkFeatureStructureExamples #VkContextExamples #VkDeviceRequestExamples #PVSceneExamples ) ) #'2026-10-16T00:00:00+00:00' ) )
]
