"
Parsed representation of a <gpu> or type pragma on a kernel method. Carries the execution model and any extra type constraints needed by PVTypeInferencer.
"
Class {
	#name : 'PVTypeAnnotation',
	#superclass : 'Object',
	#instVars : [
		'isGPU',
		'params',
		'shaderKind',
		'outputs',
		'localSize'
	],
	#category : 'PharoVulkan-Compiler-Annotations',
	#package : 'PharoVulkan-Compiler',
	#tag : 'Annotations'
}

{ #category : 'constants' }
PVTypeAnnotation class >> combinedImageSamplerKind [
	"The kind marking a parameter that is a texture read through a sampler. One name, so the
	 annotation and the emitter cannot disagree."

	^ #combinedImageSampler
]

{ #category : 'constants' }
PVTypeAnnotation class >> defaultLocalSize [
	"The workgroup shape of a kernel that carries no <localSize:> pragma: 64 invocations
	 along x, which is what every compute kernel written before the pragma assumed."

	^ #( 64 1 1 )

]

{ #category : 'factory' }
PVTypeAnnotation class >> fromMethod: aCompiledMethod [
	| ann |
	ann := self new.
	ann isGPU: false.
	ann params: OrderedCollection new.
	ann outputs: OrderedCollection new.
	ann shaderKind: #compute.
	ann localSize: self defaultLocalSize.
	aCompiledMethod pragmas do: [ :each | ann applyPragma: each ].
	^ ann

]

{ #category : 'constants' }
PVTypeAnnotation class >> paramKind [
	"The kind every parameter the host binds carries."

	^ #param
]

{ #category : 'constants' }
PVTypeAnnotation class >> pushConstantKind [
	"The kind marking a parameter the frame pushes into the command buffer rather than binds.
	 One name, so the annotation and the emitter cannot disagree."

	^ #pushConstant
]

{ #category : 'constants' }
PVTypeAnnotation class >> sharedKind [
	"The kind marking a parameter that stands for a shared array rather than for something
	 the host binds. One name, so the annotation and the emitter cannot disagree."

	^ #shared
]

{ #category : 'constants' }
PVTypeAnnotation class >> uniformKind [
	"The kind marking a matrix read out of a uniform buffer. One name, so the annotation and the
	 emitter cannot disagree."

	^ #uniform
]

{ #category : 'initialization' }
PVTypeAnnotation >> applyPragma: aPragma [
	"One pragma of a kernel method. Unknown pragmas are ignored: a method may carry
	 pragmas that have nothing to do with the GPU."

	| keyword |
	keyword := aPragma keyword.
	keyword = #gpu ifTrue: [ ^ self beGpuOfKind: #compute ].
	keyword = #gpuVertex ifTrue: [ ^ self beGpuOfKind: #vertex ].
	keyword = #gpuFragment ifTrue: [ ^ self beGpuOfKind: #fragment ].
	keyword = #localSize: ifTrue: [ ^ self localSize: (aPragma argumentAt: 1) ].
	keyword = #param:named: ifTrue: [
		^ params add: (PVParamAnnotation
				   kind: self class paramKind
				   type: (aPragma argumentAt: 1)
				   name: (aPragma argumentAt: 2)) ].
	keyword = #pushConstant:named: ifTrue: [
		^ params add: (PVParamAnnotation
				   kind: self class pushConstantKind
				   type: (aPragma argumentAt: 1)
				   name: (aPragma argumentAt: 2)) ].
	keyword = #combinedImageSampler:named:set:binding: ifTrue: [
		^ params add:
			  (self boundParamOfKind: self class combinedImageSamplerKind from: aPragma) ].
	keyword = #uniform:named:set:binding: ifTrue: [
		^ params add: (self boundParamOfKind: self class uniformKind from: aPragma) ].
	keyword = #shared:named:count: ifTrue: [
		^ params add: (PVParamAnnotation
				   kind: self class sharedKind
				   type:
					   (PVSPIRVEmitter sharedTypeOf: (aPragma argumentAt: 1))
				   name: (aPragma argumentAt: 2)
				   count: (aPragma argumentAt: 3)) ].
	keyword = #output:named:builtin: ifTrue: [
		^ outputs add: (PVOutputAnnotation
				   type: (aPragma argumentAt: 1)
				   name: (aPragma argumentAt: 2)
				   builtIn: (aPragma argumentAt: 3)) ].
	keyword = #output:named:location: ifTrue: [
		^ outputs add: (PVOutputAnnotation
				   type: (aPragma argumentAt: 1)
				   name: (aPragma argumentAt: 2)
				   location: (aPragma argumentAt: 3)) ]
]

{ #category : 'initialization' }
PVTypeAnnotation >> beGpuOfKind: aSymbol [
	isGPU := true.
	shaderKind := aSymbol
]

{ #category : 'initialization' }
PVTypeAnnotation >> boundParamOfKind: aKind from: aPragma [
	"The set and the binding are named by the pragma and answered by the class side of the
	 class the shader is written in, because a pragma takes literal arguments only and a bare
	 number there would be a magic value."

	| shaderClass |
	shaderClass := aPragma method methodClass instanceSide.
	^ PVParamAnnotation
		  kind: aKind
		  type: (aPragma argumentAt: 1)
		  name: (aPragma argumentAt: 2)
		  descriptorSet: (shaderClass perform: (aPragma argumentAt: 3))
		  binding: (shaderClass perform: (aPragma argumentAt: 4))
]

{ #category : 'inspecting' }
PVTypeAnnotation >> inspectorPushedBlock: aBuilder [
	"What the host has to push for this kernel, and where each value goes."

	<inspectorPresentationOrder: 10 title: 'Pushed block'>
	^ PVFactRow
		  tableOf: self pushedBlockRows
		  nameColumn: 'Parameter'
		  valueColumn: 'Type and place'
		  in: aBuilder
]

{ #category : 'inspecting' }
PVTypeAnnotation >> inspectorPushedBlockContext: aContext [
	"Most kernels push nothing, and an empty tab would only raise a question."

	aContext active: self pushedParams isNotEmpty
]

{ #category : 'testing' }
PVTypeAnnotation >> isFragment [ ^ shaderKind = #fragment
]

{ #category : 'accessing' }
PVTypeAnnotation >> isGPU [
^ isGPU
]

{ #category : 'accessing' }
PVTypeAnnotation >> isGPU: aBoolean [
	isGPU := aBoolean
]

{ #category : 'testing' }
PVTypeAnnotation >> isVertex [ ^ shaderKind = #vertex
]

{ #category : 'accessing' }
PVTypeAnnotation >> localSize [
	^ localSize
]

{ #category : 'accessing' }
PVTypeAnnotation >> localSize: anArray [
	localSize := anArray
]

{ #category : 'accessing' }
PVTypeAnnotation >> outputs [
	"One annotation per output the method declares. A compute kernel declares none and writes
	 through its buffers instead, so this is empty far more often than not."

	<archRelation: #many to: #PVOutputAnnotation>
	^ outputs
]

{ #category : 'accessing' }
PVTypeAnnotation >> outputs: x [ outputs := x
]

{ #category : 'accessing' }
PVTypeAnnotation >> paramTempDefs [
	"The kernel's parameters occupy the first registers, in declaration order; temp 0 is
	 the first parameter because a kernel method has no receiver on the GPU."

	| defs |
	defs := Dictionary new.
	self params doWithIndex: [ :p :i | defs at: i - 1 put: i ].
	^ defs
]

{ #category : 'accessing' }
PVTypeAnnotation >> params [
	"One annotation per parameter the method declares, in the order of the parameters."

	<archRelation: #many to: #PVParamAnnotation>
	^ params
]

{ #category : 'accessing' }
PVTypeAnnotation >> params: aCollection [
	params := aCollection
]

{ #category : 'push constants' }
PVTypeAnnotation >> pushConstantOffsetOf: aParam [
	"The byte of the push-constant block a pushed parameter starts at: what the ones before it
	 take. The host writes there and the Offset decoration says so."

	^ (self pushedParams copyUpTo: aParam) inject: 0 into: [ :sum :each |
		  sum + (PVSPIRVEmitter matrixByteCountOf: each type) ]
]

{ #category : 'inspecting' }
PVTypeAnnotation >> pushedBlockRows [
	"One row per pushed parameter: its name, its type and the byte it starts at."

	^ self pushedParams collect: [ :each |
		  PVFactRow
			  name: each name
			  value: each type , ' at byte ' , (self pushConstantOffsetOf: each) printString ]
]

{ #category : 'push constants' }
PVTypeAnnotation >> pushedParams [
	"The parameters the frame pushes, in declaration order, which is the order of the members of
	 the one push-constant block."

	^ params select: [ :each | each isPushConstant ]
]

{ #category : 'accessing' }
PVTypeAnnotation >> shaderKind: x [ shaderKind := x
]
