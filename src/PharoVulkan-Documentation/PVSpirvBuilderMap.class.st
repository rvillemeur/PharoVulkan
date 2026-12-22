"
I am the component map of the SPIR-V builder: the altitude above the forty-four classes of `PharoVulkan-SPIRV`.

The complaint I answer is the one `PVCompilerRouteMap` answers for the compiler. The *Architecture* tab of this package draws forty-four boxes of class names, half of them constants, which is legible and says nothing about what the package is. I say it in seven parts, in the order a module is made: a caller builds a module of functions, blocks and instructions (`The module being built`), says what its ids mean beyond their types (`What a word is decorated with`), names the types of the target (`The types SPIR-V has`), which are interned so that one shape is one id (`Kept once, found by shape`), and then asks for the binary (`The words that leave`). Two parts are not steps: the numbers the specification fixes (`The numbers the spec fixes`) and the two ways a module is rejected (`What goes wrong`).

My coverage is total: every class the package defines is in exactly one part. That is the difference between me and the compile route map, which leaves `PVSpirvValidator` out on purpose. Here the twelve constant classes would be the ones left out, and they are two fifths of the package — a reader meets them in every line that emits an instruction, so a part that names them says more than twelve coverage findings would.

`PVSpirvArchitectureTest` holds me to it: the parts, their order, and that nothing is unmapped, ambiguous or missing from the image.

```
PVSpirvBuilderMap new
```

"
Class {
	#name : 'PVSpirvBuilderMap',
	#superclass : 'ArchDocComponentMap',
	#category : 'PharoVulkan-Documentation-Documentation',
	#package : 'PharoVulkan-Documentation',
	#tag : 'Documentation'
}

{ #category : 'declaring' }
PVSpirvBuilderMap class >> components [
	"Each row states a component: its name, the class names it holds, and why it exists. The
	 order of the rows is the order a module is made in, from the objects a caller builds up to
	 the words that leave, and the diagram is laid out in that order.

	 Every class of the package is in exactly one part, the twelve constant classes among them.
	 They hold no state, so no relation is ever declared on them, but they are two fifths of the
	 package and a reader meets them in every line that emits an instruction; left unmapped they
	 would make the coverage finding twelve lines long and say nothing."

	^ {
		  #( 'The module being built'
		     #( #SpvModule #SpvBuilder #SpvBlock #SpvFunction #SpvInstruction
		        #SpvGlobalVariable )
		     'what a caller adds to: a module of functions, a function of blocks, a block of
		      instructions, and the variables that live outside every function' ).
		  #( 'What a word is decorated with'
		     #( #SpvAnnotation #SpvDecorate #SpvMemberDecorate )
		     'what the module says about an id beyond its type: a binding, a descriptor set, an
		      array stride, a member offset, a built-in' ).
		  #( 'The types SPIR-V has'
		     #( #SpvType #SpvVoidType #SpvBoolType #SpvIntType #SpvFloatType #SpvVectorType
		        #SpvMatrixType #SpvArrayType #SpvRuntimeArrayType #SpvStructType
		        #SpvPointerType #SpvFunctionType #SpvImageType #SpvSampledImageType
		        #SpvCooperativeMatrixType
		        #SpvCooperativeMatrixShape )
		     'the type system of the target, from void to a sampled image and a cooperative matrix: every type is an
		      id in a module, and a composite names the types it is made of' ).
		  #( 'Kept once, found by shape'
		     #( #SpvTypeRegistry #SpvConstantPool )
		     'the two tables that intern: a second request for the same type or the same constant
		      answers the first id, which is what keeps a module valid' ).
		  #( 'The words that leave'
		     #( #SpvSerializer #SpvModuleEmitter )
		     'the output: the sections of a SPIR-V binary written in the order the specification
		      fixes, and the front door a caller asks for them through' ).
		  #( 'The numbers the spec fixes'
		     #( #SpvOpcode #SpvDecoration #SpvBuiltIn #SpvStorageClass #SpvExecutionModel
		        #SpvExecutionMode #SpvMemorySemantics #SpvScope #SpvLoopControl
		        #SpvSelectionControl #SpvGroupOperation #GlslStd450 )
		     'the specification as constants: one class per enumeration, each answering the
		      number a word carries, so no literal number appears in the building code' ).
		  #( 'What goes wrong'
		     #( #SpvValidator #SpvValidationError #PVTypeError )
		     'the two ways a module is rejected: the external validator and what it answered, and
		      the error raised when a Pharo value has no SPIR-V type' ) }
]

{ #category : 'declaring' }
PVSpirvBuilderMap class >> packageNames [
	"The one package of the SPIR-V builder. PharoVulkan-Compiler, which emits through it, is the
	 compile route and has a map of its own."

	^ #( 'PharoVulkan-SPIRV' )
]
