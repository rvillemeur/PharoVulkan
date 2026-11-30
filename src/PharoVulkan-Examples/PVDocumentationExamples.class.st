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
