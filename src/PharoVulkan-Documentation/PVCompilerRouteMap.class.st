"
I am the component map of the compile route: the altitude above the twenty-five classes of `PharoVulkan-Compiler`.

The complaint I answer is that the *Architecture* tab of that package draws twenty-five boxes of class names, which is legible and says nothing about what the compiler is. I say it in six parts, in the order the route runs: a compiled method arrives and is turned into words (`The seven stages`), the pragmas of that method say what it is meant to be (`What the method says it is`), its bytecode is read into operations and blocks (`The bytecode as read`), those are simulated into numbered registers (`The register model`), the blocks are recognised into the shapes SPIR-V can express (`The structured graph`), and every send a kernel writes is looked up in the agreement between Pharo and SPIR-V (`What a selector means on the GPU`).

My parts are declared in the order of the route, which is the order the diagram draws them in. Clicking a box opens the part, with its own classes and its own diagram.

`PVSpirvValidator` belongs to no part of me. It runs the external `spirv-val` binary over words that have already been emitted, so it is no stage of the route. My coverage finding says so out loud, and `PVCompilerArchitectureTest` names that one finding, so any other fails.

```
PVCompilerRouteMap new
```
"
Class {
	#name : 'PVCompilerRouteMap',
	#superclass : 'ArchDocComponentMap',
	#category : 'PharoVulkan-Documentation-Documentation',
	#package : 'PharoVulkan-Documentation',
	#tag : 'Documentation'
}

{ #category : 'declaring' }
PVCompilerRouteMap class >> components [
	"Each row states a component: its name, the class names it holds, and why it exists. The
	 order of the rows is the order of the route, from the compiled method that arrives to the
	 words that leave, and the diagram is laid out in that order.

	 PVSpirvValidator is in no component. It runs the external spirv-val binary over words that
	 have already been emitted, so it is no stage of the route; the coverage finding says so out
	 loud, which is honest, where a part invented to hold it would not be."

	^ {
		  #( 'The seven stages'
		     #( #PVKernelCompiler #PVBytecodeDecoder #PVCFGBuilder #PVStackSimulator
		        #PVStructuredCFGRecognizer #PVTypeInferencer #PVSPIRVEmitter )
		     'the route itself: a compiled method is decoded, cut into blocks, simulated into
		      registers, recognised into a shape, typed, and emitted as words' ).
		  #( 'What the method says it is'
		     #( #PVTypeAnnotation #PVParamAnnotation #PVOutputAnnotation )
		     'the pragmas of the method read into objects: whether it is a kernel or a shader,
		      what its parameters are and what it writes' ).
		  #( 'The bytecode as read'
		     #( #PVBytecodeBlock #PVBytecodeOp )
		     'Pharo bytecode as this compiler sees it: operations, and the blocks between the
		      jumps' ).
		  #( 'The register model'
		     #( #PVRegisterOp #PVBlockSimulation #PVBlockSimulator )
		     'the intermediate form every target emits from: a stack machine simulated into
		      numbered registers, one operation at a time' ).
		  #( 'The structured graph'
		     #( #PVStructuredNode #PVLoopNode #PVNestedLoopNode #PVSelectionNode )
		     'the shapes SPIR-V can express, recognised over the blocks: a loop, a loop in a
		      loop, a selection' ).
		  #( 'What a selector means on the GPU'
		     #( #PVSelectorTable #PVSelectorMapping #PVVec3 #PVWorkItem )
		     'the agreement between Pharo and SPIR-V: which sends a kernel may write, and the
		      objects a kernel writes them against' ) }
]

{ #category : 'declaring' }
PVCompilerRouteMap class >> packageNames [
	"The one package of the compile route. PharoVulkan-SPIRV, which the emitter writes words
	 through, is a library of SPIR-V objects rather than a stage, and it gets its own map when
	 its own slice is written."

	^ #( 'PharoVulkan-Compiler' )
]
