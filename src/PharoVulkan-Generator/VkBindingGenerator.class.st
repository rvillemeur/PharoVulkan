"
I write the bindings of PharoVulkan-Bindings from a vk.xml a VkXmlParser has read.

Every method I write is in the protocol generatedProtocol names. A method in any other protocol was written by hand, and I neither replace nor remove it. Generating twice writes nothing the second time; changes lists what was written.

What is bound is a choice, and my class side lists it: structureNames holds the structures. The handles and the structures one of them holds by value come with it.

A structure is checked before it is installed: uFFI must place every member where VkRegistryLayout says C does.

Usage:
	(VkBindingGenerator on: parser) generateStructures
"
Class {
	#name : 'VkBindingGenerator',
	#superclass : 'Object',
	#instVars : [
		'parser',
		'layout',
		'changes'
	],
	#category : 'PharoVulkan-Generator-Vulkan',
	#package : 'PharoVulkan-Generator',
	#tag : 'Vulkan'
}

{ #category : 'constants' }
VkBindingGenerator class >> generatedProtocol [
	"The protocol of every method the generator writes. A method in any other protocol was written
	 by hand, and the generator leaves it alone."

	^ #generated
]

{ #category : 'instance creation' }
VkBindingGenerator class >> on: aVkXmlParser [
	^ self new
		  parser: aVkXmlParser;
		  yourself
]

{ #category : 'manifest' }
VkBindingGenerator class >> structureNames [
	"The structures bound on purpose. What one of them holds by value is added by itself, see
	 structuresNeededBy:."

	^ #(
		'VkApplicationInfo'
		'VkAttachmentDescription'
		'VkAttachmentReference'
		'VkBaseOutStructure'
		'VkBufferCreateInfo'
		'VkBufferImageCopy'
		'VkCommandBufferAllocateInfo'
		'VkCommandBufferBeginInfo'
		'VkCommandBufferSubmitInfo'
		'VkCommandPoolCreateInfo'
		'VkComponentMapping'
		'VkComputePipelineCreateInfo'
		'VkDependencyInfo'
		'VkDescriptorBufferInfo'
		'VkDescriptorImageInfo'
		'VkDescriptorPoolCreateInfo'
		'VkDescriptorPoolSize'
		'VkDescriptorSetAllocateInfo'
		'VkDescriptorSetLayoutBinding'
		'VkDescriptorSetLayoutCreateInfo'
		'VkDeviceCreateInfo'
		'VkDeviceQueueCreateInfo'
		'VkExtent2D'
		'VkExtent3D'
		'VkFenceCreateInfo'
		'VkFormatProperties'
		'VkFramebufferCreateInfo'
		'VkGraphicsPipelineCreateInfo'
		'VkImageBlit'
		'VkImageCreateInfo'
		'VkImageMemoryBarrier2'
		'VkImageSubresourceLayers'
		'VkImageSubresourceRange'
		'VkImageViewCreateInfo'
		'VkInstanceCreateInfo'
		'VkMemoryAllocateInfo'
		'VkMemoryBarrier2'
		'VkMemoryRequirements'
		'VkOffset2D'
		'VkOffset3D'
		'VkPhysicalDevice16BitStorageFeatures'
		'VkPhysicalDeviceCooperativeMatrixFeaturesKHR'
		'VkPhysicalDeviceFeatures'
		'VkPhysicalDeviceFeatures2'
		'VkPhysicalDeviceLimits'
		'VkPhysicalDeviceProperties'
		'VkPhysicalDeviceProperties2'
		'VkPhysicalDeviceShaderFloat16Int8Features'
		'VkPhysicalDeviceSubgroupProperties'
		'VkPhysicalDeviceSynchronization2Features'
		'VkPhysicalDeviceVulkanMemoryModelFeatures'
		'VkPipelineColorBlendAttachmentState'
		'VkPipelineColorBlendStateCreateInfo'
		'VkPipelineDepthStencilStateCreateInfo'
		'VkPipelineDynamicStateCreateInfo'
		'VkPipelineInputAssemblyStateCreateInfo'
		'VkPipelineLayoutCreateInfo'
		'VkPipelineMultisampleStateCreateInfo'
		'VkPipelineRasterizationStateCreateInfo'
		'VkPipelineShaderStageCreateInfo'
		'VkPipelineVertexInputStateCreateInfo'
		'VkPipelineViewportStateCreateInfo'
		'VkPresentInfoKHR'
		'VkPushConstantRange'
		'VkQueueFamilyProperties'
		'VkRect2D'
		'VkRenderPassBeginInfo'
		'VkRenderPassCreateInfo'
		'VkSamplerCreateInfo'
		'VkSemaphoreCreateInfo'
		'VkSemaphoreSubmitInfo'
		'VkShaderModuleCreateInfo'
		'VkStencilOpState'
		'VkSubmitInfo2'
		'VkSubpassDescription'
		'VkSurfaceCapabilitiesKHR'
		'VkSurfaceFormatKHR'
		'VkSwapchainCreateInfoKHR'
		'VkVertexInputAttributeDescription'
		'VkVertexInputBindingDescription'
		'VkViewport'
		'VkWriteDescriptorSet' )
]

{ #category : 'constants' }
VkBindingGenerator class >> uffiNames [
	"The name uFFI gives each C type the registry builds on. A char array is read as bytes, and a
	 size_t is 64 bits wide on the systems this project runs on."

	^ {
		  ('char' -> 'uint8').
		  ('int8_t' -> 'int8').
		  ('uint8_t' -> 'uint8').
		  ('int16_t' -> 'int16').
		  ('uint16_t' -> 'uint16').
		  ('int32_t' -> 'int32').
		  ('uint32_t' -> 'uint32').
		  ('float' -> 'float').
		  ('int64_t' -> 'int64').
		  ('uint64_t' -> 'uint64').
		  ('double' -> 'double').
		  ('size_t' -> 'uint64') } asDictionary
]

{ #category : 'array types' }
VkBindingGenerator >> arrayTypesSource [
	"The method that gives every variable of the pool its array type. The name says which: Float_4
	 is four floats and VkOffset3D_2 two VkOffset3D."

	^ String streamContents: [ :stream |
		  stream nextPutAll: 'initialize'; cr; tab; nextPutAll: '"The fixed arrays the structures hold, each named after its element and its length."'; cr.
		  VkTypes classVarNames sorted
			  do: [ :each |
				  | element |
				  element := each copyUpToLast: $_.
				  stream cr; tab;
					  nextPutAll: each;
					  nextPutAll: ' := FFIArray ofType: ';
					  nextPutAll: ((element beginsWith: 'Vk') ifTrue: [ element ] ifFalse: [ '#' , element uncapitalized ]);
					  nextPutAll: ' size: ';
					  nextPutAll: (each copyAfterLast: $_) ]
			  separatedBy: [ stream nextPut: $. ] ]
]

{ #category : 'accessing' }
VkBindingGenerator >> changes [
	"The methods and the classes this generator wrote, one string each, in order. Generating what
	 is already there adds none."

	^ changes
]

{ #category : 'structures' }
VkBindingGenerator >> checkLayoutOf: aTypeName [
	"Refuse a structure uFFI would lay out otherwise than C, before anything is installed. The
	 field list is read by uFFI's own parser, and its sizes and alignments are uFFI's."

	| spec end rows |
	spec := FFIExternalStructureFieldParser new
		        parseFields: (self class compiler evaluate: (self fieldsLiteralFor: aTypeName))
		        structure: VkStructure.
	end := 0.
	rows := OrderedCollection new.
	spec fieldsAndTypesDo: [ :field :type |
		| offset |
		offset := end roundUpTo: type typeAlignment.
		end := offset + type typeSize.
		rows add: { field asString. offset. type typeSize } ].
	rows asArray = (layout rowsOf: aTypeName) ifFalse: [
		self error: 'uFFI does not lay ' , aTypeName , ' out as C does' ]
]

{ #category : 'installing' }
VkBindingGenerator >> classNamed: aName under: aSuperclass [
	"The class of that name, created beside its superclass when the image has none."

	^ self class environment at: aName asSymbol ifAbsent: [
		  (aSuperclass << aName asSymbol)
			  tag: aSuperclass packageTag name;
			  package: aSuperclass package name;
			  install ]
]

{ #category : 'installing' }
VkBindingGenerator >> compile: aSource in: aBehavior [
	"Write that method in the generated protocol, unless it is there already or was written by
	 hand. Answer whether anything was written."

	(#( #current #byHand ) includes: (self stateOf: aSource in: aBehavior)) ifTrue: [ ^ false ].
	changes add: aBehavior name , ' >> ' , (aBehavior compile: aSource classified: self class generatedProtocol).
	^ true
]

{ #category : 'structures' }
VkBindingGenerator >> compileArrayGettersOf: aTypeName in: aClass [
	"The getter uFFI writes for an array of structures loses their class and fails on the first
	 element read. Mine answers one view an element, on the store of the structure itself."

	((layout typeNamed: aTypeName) members select: [ :each |
		 each arrayLength notNil and: [ (layout categoryOf: each type) = #struct ] ]) do: [ :each |
		aClass removeSelector: each name asSymbol.
		self
			compile: (String streamContents: [ :stream |
					 stream
						 nextPutAll: each name; cr;
						 tab; nextPutAll: '"One view an element, on my own store."'; cr; cr;
						 tab; nextPutAll: '^ (1 to: '; print: each arrayLength; nextPutAll: ') collect: [ :index |'; cr;
						 tab; tab; nextPutAll: '  '; nextPutAll: each type; nextPutAll: ' fromHandle: (handle'; cr;
						 tab; tab; tab; nextPutAll: '   referenceStructAt: '; nextPutAll: (aClass offsetVariableNameFor: each name);
						 nextPutAll: ' + (index - 1 * '; nextPutAll: each type; nextPutAll: ' byteSize)'; cr;
						 tab; tab; tab; nextPutAll: '   length: '; nextPutAll: each type; nextPutAll: ' byteSize) ]' ])
			in: aClass ]
]

{ #category : 'array types' }
VkBindingGenerator >> ensureArrayTypesOf: aTypeName [
	"A fieldsDesc names a fixed array by a variable of the VkTypes pool, so the variable has to
	 exist, and hold the array type, before the structure is read."

	((layout typeNamed: aTypeName) members select: [ :each | each arrayLength notNil ]) do: [ :each |
		| variable |
		variable := (self uffiTypeOf: each) asSymbol.
		(VkTypes hasClassVarNamed: variable) ifFalse: [ VkTypes addClassVarNamed: variable ] ].
	(self compile: self arrayTypesSource in: VkTypes class) ifTrue: [ VkTypes initialize ]
]

{ #category : 'structures' }
VkBindingGenerator >> fieldsLiteralFor: aTypeName [
	"The literal array a fieldsDesc answers, one member a line."

	^ String streamContents: [ :stream |
		  stream nextPutAll: '#('.
		  (layout typeNamed: aTypeName) members
			  do: [ :each |
				  stream cr; tab; tab;
					  nextPutAll: (self uffiTypeOf: each);
					  space;
					  nextPutAll: each name ]
			  separatedBy: [ stream nextPut: $; ].
		  stream nextPutAll: ' )' ]
]

{ #category : 'structures' }
VkBindingGenerator >> fieldsSourceFor: aTypeName [
	^ 'fieldsDesc' , String cr , String tab , '^ ' , (self fieldsLiteralFor: aTypeName)
]

{ #category : 'handles' }
VkBindingGenerator >> generateHandleNamed: aTypeName [
	"The class a handle is passed as. The _H keeps it apart from the class that wraps the object."

	self classNamed: aTypeName , '_H' under: VkHandle
]

{ #category : 'structures' }
VkBindingGenerator >> generateStructureNamed: aTypeName [
	"Write the class of that structure, and its accessors when its fields changed. Only a class
	 created here gets its sType stamped: whether an existing one may stamp it was decided by
	 hand, because a structure nested by value would be written to on every read."

	| isNew class |
	self ensureArrayTypesOf: aTypeName.
	self checkLayoutOf: aTypeName.
	isNew := (self class environment includesKey: aTypeName asSymbol) not.
	class := self classNamed: aTypeName under: VkStructure.
	(self compile: (self fieldsSourceFor: aTypeName) in: class class) ifTrue: [
		self rebuildAccessorsOf: class.
		self compileArrayGettersOf: aTypeName in: class ].
	isNew ifTrue: [ self stampStructureTypeOf: aTypeName in: class ]
]

{ #category : 'structures' }
VkBindingGenerator >> generateStructures [
	"Every structure of the manifest, after the handles and the structures it holds."

	| names |
	names := self structuresNeededBy: self class structureNames.
	(self handlesHeldBy: names) do: [ :each | self generateHandleNamed: each ].
	names do: [ :each | self generateStructureNamed: each ]
]

{ #category : 'handles' }
VkBindingGenerator >> handlesHeldBy: someStructureNames [
	"The handles those structures hold by value, in the order of their names."

	| names |
	names := Set new.
	someStructureNames do: [ :structure |
		(layout typeNamed: structure) members do: [ :each |
			(each isPointer not and: [ (layout categoryOf: each type) = #handle ]) ifTrue: [ names add: each type ] ] ].
	^ names sorted
]

{ #category : 'initialization' }
VkBindingGenerator >> initialize [
	super initialize.
	changes := OrderedCollection new
]

{ #category : 'inspecting' }
VkBindingGenerator >> inspectorStructures: aBuilder [
	"Whether the field list of each bound structure is what this registry gives."

	<inspectorPresentationOrder: 30 title: 'Structures'>
	^ PVFactRow
		  tableOf: self structureRows
		  nameColumn: 'Structure'
		  valueColumn: 'Field list'
		  in: aBuilder
]

{ #category : 'accessing' }
VkBindingGenerator >> parser: aVkXmlParser [
	parser := aVkXmlParser.
	layout := VkRegistryLayout on: aVkXmlParser
]

{ #category : 'structures' }
VkBindingGenerator >> rebuildAccessorsOf: aClass [
	"Have uFFI write the accessors again, once those of a field that is gone are removed: they
	 would read an offset nobody maintains."

	| fields |
	fields := aClass fieldSpec fieldNames.
	(aClass selectorsInProtocol: aClass generatedFieldProtocolName)
		reject: [ :each | fields includes: (each copyWithout: $:) asSymbol ]
		thenDo: [ :each | aClass removeSelector: each ].
	aClass rebuildFieldAccessors
]

{ #category : 'structures' }
VkBindingGenerator >> stampStructureTypeOf: aTypeName in: aClass [
	"A structure of a pNext chain says in its sType which structure it is, and the registry gives
	 the value. VkStructure sends the method whenever it allocates one."

	(layout typeNamed: aTypeName) members
		detect: [ :each | each requiredValue notNil ]
		ifFound: [ :member |
			self
				compile: 'initializeConstantFields' , String cr , String tab , '"' , member requiredValue , '"' , String cr , String cr
					, String tab , 'self ' , member name , ': '
					, ((parser enums at: member type) values at: member requiredValue) printString
				in: aClass ]
]

{ #category : 'installing' }
VkBindingGenerator >> stateOf: aSource in: aBehavior [
	"What the image has for the method aSource defines: #absent, #current, #outdated, or #byHand
	 when its protocol is not the generated one, which puts it out of the generator's reach."

	| method |
	method := aBehavior compiledMethodAt: (RBParser parseMethod: aSource) selector ifAbsent: [ ^ #absent ].
	method protocolName = self class generatedProtocol ifFalse: [ ^ #byHand ].
	^ method sourceCode = aSource
		  ifTrue: [ #current ]
		  ifFalse: [ #outdated ]
]

{ #category : 'inspecting' }
VkBindingGenerator >> structureRows [
	"One row a structure of the manifest this registry declares, with the state of its fieldsDesc.
	 Nothing is written."

	^ (self class structureNames asArray select: [ :each | parser types includesKey: each ]) collect: [ :each |
		  PVFactRow
			  name: each
			  value: (self class environment at: each asSymbol
					   ifPresent: [ :class | self stateOf: (self fieldsSourceFor: each) in: class class ]
					   ifAbsent: [ #absent ]) ]
]

{ #category : 'structures' }
VkBindingGenerator >> structuresNeededBy: someNames [
	"Those structures and every structure one of them holds by value, each after what it holds."

	| ordered visit |
	ordered := OrderedCollection new.
	visit := nil.
	visit := [ :name |
	         (ordered includes: name) ifFalse: [
		         ((layout typeNamed: name) members select: [ :each |
			          each isPointer not and: [ (layout categoryOf: each type) = #struct ] ])
			         do: [ :each | visit value: each type ].
		         ordered add: name ] ].
	someNames do: visit.
	^ ordered
]

{ #category : 'structures' }
VkBindingGenerator >> uffiPointerTypeOf: aMember [
	"uFFI's getter of a typed pointer initialises the structure pointed at, which stamps its sType.
	 Reading a field must write nothing, so only a bound structure without an sType is typed."

	aMember pointerDepth = 1 ifFalse: [ ^ 'void*' ].
	aMember type = 'char' ifTrue: [ ^ 'char*' ].
	^ ((self class structureNames includes: aMember type) and: [
		   ((parser types at: aMember type) members anySatisfy: [ :each | each isStructureType ]) not ])
		  ifTrue: [ aMember type , '*' ]
		  ifFalse: [ 'void*' ]
]

{ #category : 'structures' }
VkBindingGenerator >> uffiTypeOf: aMember [
	"The type a fieldsDesc writes in front of that member."

	| value |
	aMember isPointer ifTrue: [ ^ self uffiPointerTypeOf: aMember ].
	value := self uffiValueTypeNamed: aMember type.
	^ aMember arrayLength
		  ifNil: [ value ]
		  ifNotNil: [ :length | value capitalized , '_' , length printString ]
]

{ #category : 'structures' }
VkBindingGenerator >> uffiValueTypeNamed: aTypeName [
	| category |
	category := layout categoryOf: aTypeName.
	category = #struct ifTrue: [ ^ aTypeName ].
	category = #handle ifTrue: [ ^ aTypeName , '_H*' ].
	^ self class uffiNames at: (layout primitiveNamed: aTypeName)
]
