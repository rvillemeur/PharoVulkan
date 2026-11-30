"
I hold the examples of this project's documentation: the objects ArchDoc builds when it reads the declarations of the compile route, each one runnable with a click from the browser.

Every example of mine starts from Pharo's package organiser and sends a message the ArchDoc packages add to `Package`. None of them names an ArchDoc class or a class of PharoVulkan-Documentation, and that is deliberate: this package is loaded by the 'examples' and 'tests' groups, which do not fetch ArchDoc, and a class reference would break those loads. The price is that my examples answer nothing useful in an image with no ArchDoc, which is where PharoVulkan-Documentation-Tests exercises them instead.

Key methods: `declaredProjectOfTheCompilerPackage`, the project model a reader of any package of this project opens; and the component map of the compile route.
"
Class {
	#name : 'PVDocumentationExamples',
	#superclass : 'Object',
	#category : 'PharoVulkan-Examples-Documentation',
	#package : 'PharoVulkan-Examples',
	#tag : 'Documentation'
}

{ #category : 'examples' }
PVDocumentationExamples class >> checkerOfTheCompilerPackage [
	"A reading of PharoVulkan-Compiler: the declarations of the compile route, what the examples
	 of the route hold against them, and the arrows the manifest forbids. Inspect me and the
	 Findings tab is empty when the declarations and the code agree.

	 The checker is reached through the package, and the holder of the compiler examples is named
	 because this project keeps every example in one package: the other holders drive the device
	 or the external validator, and a reading may not run those.

	 No class of the documentation library is named here, so this package keeps loading in an
	 image where that library is absent."

	<sampleInstance>
	| checker |
	checker := (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler')
		           archDocChecker.
	checker sampleClasses: { PVCompilerExamples }.
	^ checker
]

{ #category : 'examples' }
PVDocumentationExamples class >> declaredProjectOfTheCompilerPackage [
	"The project model ArchDoc answers for a package of this project. Opening it is what a reader
	 of PharoVulkan-Compiler sees in the Where to start, Neighbours, Components and Architecture
	 tabs.

	 The package is reached through the organiser and the project through a message ArchDoc adds
	 to Package, so this method names no class outside the Vulkan packages — see my class
	 comment for why that matters."

	<sampleInstance>
	^ (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler')
		  archDocProject
]

{ #category : 'examples' }
PVDocumentationExamples class >> packageOfTheCompileRoute [
	"Pharo's own Package object for PharoVulkan-Compiler. Inspect me for the tabs ArchDoc adds to
	 a documented package: Where to start, which heads its table with the three classes the
	 manifest declares, and Architecture, which draws what the declarations say.

	 It is the package and not a model of it, so this package names no class of the documentation
	 library and keeps loading in an image where that library is absent."

	<sampleInstance>
	^ Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler'
]

{ #category : 'examples' }
PVDocumentationExamples class >> routeMapOfTheCompiler [
	"The altitude above the classes of PharoVulkan-Compiler: the compile route in six parts, in
	 the order it runs. Inspect me for the parts, the diagram and the coverage of the package.

	 The map is reached through the package, so this package names no class of the documentation
	 package and keeps loading in an image where the documentation library is absent."

	<sampleInstance>
	^ (Smalltalk packageOrganizer packageNamed: 'PharoVulkan-Compiler')
		  archDocComponentMap
]
