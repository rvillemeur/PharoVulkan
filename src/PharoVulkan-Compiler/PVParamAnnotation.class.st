"
Parsed representation of a <param: #type named: #name> pragma. Carries the SPIR-V type symbol and parameter name. Extracted from a CompiledMethod by PVKernelCompiler at compile time.
"
Class {
	#name : 'PVParamAnnotation',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'type',
		'name',
		'count',
		'descriptorSet',
		'binding'
	],
	#category : 'PharoVulkan-Compiler-Annotations',
	#package : 'PharoVulkan-Compiler',
	#tag : 'Annotations'
}

{ #category : 'instance creation' }
PVParamAnnotation class >> kind: k type: t name: n [
	^ self new kind: k; type: t; name: n; yourself
]

{ #category : 'instance creation' }
PVParamAnnotation class >> kind: k type: t name: n count: anInteger [
	"A parameter that carries a length: a shared array has to state how many elements it
	 holds, because a workgroup's share of shared memory is fixed when the module is
	 compiled rather than when it is dispatched."

	^ self new
		  kind: k;
		  type: t;
		  name: n;
		  count: anInteger;
		  yourself
]

{ #category : 'instance creation' }
PVParamAnnotation class >> kind: k type: t name: n descriptorSet: aSet binding: aBinding [
	"A parameter the host binds through a descriptor rather than a vertex attribute, a texture
	 or a uniform buffer: it has to say which set and which binding the pipeline layout puts it
	 at."

	^ self new
		  kind: k;
		  type: t;
		  name: n;
		  descriptorSet: aSet;
		  binding: aBinding;
		  yourself
]

{ #category : 'accessing' }
PVParamAnnotation >> binding [
	^ binding
]

{ #category : 'accessing' }
PVParamAnnotation >> binding: anInteger [
	binding := anInteger
]

{ #category : 'accessing' }
PVParamAnnotation >> count [
	^ count
]

{ #category : 'accessing' }
PVParamAnnotation >> count: anInteger [
	count := anInteger
]

{ #category : 'accessing' }
PVParamAnnotation >> descriptorSet [
	^ descriptorSet
]

{ #category : 'accessing' }
PVParamAnnotation >> descriptorSet: anInteger [
	descriptorSet := anInteger
]

{ #category : 'testing' }
PVParamAnnotation >> isCombinedImageSampler [
	"A sampled texture is bound through a descriptor: it takes a set and a binding, and no input
	 location."

	^ kind = PVTypeAnnotation combinedImageSamplerKind
]

{ #category : 'testing' }
PVParamAnnotation >> isPushConstant [
	"A pushed parameter is not bound by the host either: it becomes a member of the module's
	 one push-constant block, so it takes no descriptor and no input location."

	^ kind = PVTypeAnnotation pushConstantKind
]

{ #category : 'testing' }
PVParamAnnotation >> isShared [
	"Shared parameters are not bound by the host: they become Workgroup-storage variables,
	 so they take no descriptor and the host passes nothing for them."

	^ kind = PVTypeAnnotation sharedKind
]

{ #category : 'testing' }
PVParamAnnotation >> isUniform [
	"A uniform matrix is read out of a buffer the host binds through a descriptor: it takes a set
	 and a binding, and no input location."

	^ kind = PVTypeAnnotation uniformKind
]

{ #category : 'accessing' }
PVParamAnnotation >> kind [
^ kind
]

{ #category : 'accessing' }
PVParamAnnotation >> kind: aSymbol [
	kind := aSymbol
]

{ #category : 'accessing' }
PVParamAnnotation >> name [
^ name
]

{ #category : 'accessing' }
PVParamAnnotation >> name: aSymbol [
	name := aSymbol
]

{ #category : 'testing' }
PVParamAnnotation >> takesInputLocation [
	"Locations number the attributes the host binds or the previous stage hands on. A pushed
	 parameter, a sampled texture and a uniform matrix are reached another way, so they take
	 none."

	^ (self isPushConstant or: [ self isCombinedImageSampler or: [ self isUniform ] ]) not
]

{ #category : 'accessing' }
PVParamAnnotation >> type [
^ type
]

{ #category : 'accessing' }
PVParamAnnotation >> type: aSymbol [
	type := aSymbol
]
