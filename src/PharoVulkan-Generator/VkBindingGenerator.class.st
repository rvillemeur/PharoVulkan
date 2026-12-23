"
I write the bindings of PharoVulkan-Bindings from a vk.xml a VkXmlParser has read.

Every method I write is in the protocol generatedProtocol names. A method in any other protocol was written by hand, and I neither replace nor remove it. Generating twice writes nothing the second time; changes lists what was written.

What is bound is a choice, and my class side lists it: structureNames holds the structures, enumNames the enums and commandNames the commands. The handles they name and the structures one of them holds by value come with it.

A structure is checked before it is installed: uFFI must place every member where VkRegistryLayout says C does. An enum is written whole, one constant a value, named after its entry without what the enum name already says. An alias is left out, so a value has one name. A command becomes a class-side method of Vk, named after its arguments.

Usage:
	(VkBindingGenerator on: parser)
		generateStructures;
		generateEnums;
		generateCommands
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

{ #category : 'manifest' }
VkBindingGenerator class >> commandNames [
	"The commands bound on purpose. The handles they take are added by themselves."

	^ #(
		'vkAcquireNextImageKHR'
		'vkAllocateCommandBuffers'
		'vkAllocateDescriptorSets'
		'vkAllocateMemory'
		'vkBeginCommandBuffer'
		'vkBindBufferMemory'
		'vkBindImageMemory'
		'vkCmdBeginRenderPass'
		'vkCmdBindDescriptorSets'
		'vkCmdBindPipeline'
		'vkCmdBindVertexBuffers'
		'vkCmdBlitImage'
		'vkCmdCopyBufferToImage'
		'vkCmdCopyImageToBuffer'
		'vkCmdDispatch'
		'vkCmdDraw'
		'vkCmdEndRenderPass'
		'vkCmdFillBuffer'
		'vkCmdPipelineBarrier2'
		'vkCmdPushConstants'
		'vkCmdSetScissor'
		'vkCmdSetViewport'
		'vkCreateBuffer'
		'vkCreateCommandPool'
		'vkCreateComputePipelines'
		'vkCreateDescriptorPool'
		'vkCreateDescriptorSetLayout'
		'vkCreateDevice'
		'vkCreateFence'
		'vkCreateFramebuffer'
		'vkCreateGraphicsPipelines'
		'vkCreateImage'
		'vkCreateImageView'
		'vkCreateInstance'
		'vkCreatePipelineLayout'
		'vkCreateRenderPass'
		'vkCreateSampler'
		'vkCreateSemaphore'
		'vkCreateShaderModule'
		'vkCreateSwapchainKHR'
		'vkDestroyBuffer'
		'vkDestroyCommandPool'
		'vkDestroyDescriptorPool'
		'vkDestroyDescriptorSetLayout'
		'vkDestroyDevice'
		'vkDestroyFence'
		'vkDestroyFramebuffer'
		'vkDestroyImage'
		'vkDestroyImageView'
		'vkDestroyInstance'
		'vkDestroyPipeline'
		'vkDestroyPipelineLayout'
		'vkDestroyRenderPass'
		'vkDestroySampler'
		'vkDestroySemaphore'
		'vkDestroyShaderModule'
		'vkDestroySurfaceKHR'
		'vkDestroySwapchainKHR'
		'vkDeviceWaitIdle'
		'vkEndCommandBuffer'
		'vkEnumerateDeviceExtensionProperties'
		'vkEnumeratePhysicalDevices'
		'vkFreeMemory'
		'vkGetBufferMemoryRequirements'
		'vkGetDeviceQueue'
		'vkGetImageMemoryRequirements'
		'vkGetInstanceProcAddr'
		'vkGetPhysicalDeviceFeatures2'
		'vkGetPhysicalDeviceFormatProperties'
		'vkGetPhysicalDeviceMemoryProperties'
		'vkGetPhysicalDeviceProperties'
		'vkGetPhysicalDeviceProperties2'
		'vkGetPhysicalDeviceQueueFamilyProperties'
		'vkGetPhysicalDeviceSurfaceCapabilitiesKHR'
		'vkGetPhysicalDeviceSurfaceFormatsKHR'
		'vkGetPhysicalDeviceSurfacePresentModesKHR'
		'vkGetPhysicalDeviceSurfaceSupportKHR'
		'vkGetSwapchainImagesKHR'
		'vkMapMemory'
		'vkQueuePresentKHR'
		'vkQueueSubmit2'
		'vkQueueWaitIdle'
		'vkResetCommandPool'
		'vkResetFences'
		'vkUnmapMemory'
		'vkUpdateDescriptorSets'
		'vkWaitForFences' )
]

{ #category : 'manifest' }
VkBindingGenerator class >> enumNames [
	"Class name -> the enum it holds, for every enum bound on purpose. The class name is the one
	 the bindings use, which the enum name alone does not tell."

	^ {
			  ('VkAccess2' -> 'VkAccessFlagBits2').
		  ('VkAttachmentLoadOp' -> 'VkAttachmentLoadOp').
		  ('VkAttachmentStoreOp' -> 'VkAttachmentStoreOp').
		  ('VkBorderColor' -> 'VkBorderColor').
		  ('VkBufferUsage' -> 'VkBufferUsageFlagBits').
		  ('VkColorComponent' -> 'VkColorComponentFlagBits').
		  ('VkColorSpace' -> 'VkColorSpaceKHR').
		  ('VkCommandBufferLevel' -> 'VkCommandBufferLevel').
		  ('VkCommandBufferUsageFlag' -> 'VkCommandBufferUsageFlagBits').
		  ('VkCommandPoolCreateFlag' -> 'VkCommandPoolCreateFlagBits').
		  ('VkCompareOp' -> 'VkCompareOp').
		  ('VkComponentSwizzle' -> 'VkComponentSwizzle').
		  ('VkCompositeAlpha' -> 'VkCompositeAlphaFlagBitsKHR').
		  ('VkCullMode' -> 'VkCullModeFlagBits').
		  ('VkDescriptorType' -> 'VkDescriptorType').
		  ('VkDynamicState' -> 'VkDynamicState').
		  ('VkFenceCreateFlag' -> 'VkFenceCreateFlagBits').
		  ('VkFilter' -> 'VkFilter').
		  ('VkFormat' -> 'VkFormat').
		  ('VkFormatFeature' -> 'VkFormatFeatureFlagBits').
		  ('VkFrontFace' -> 'VkFrontFace').
		  ('VkImageAspect' -> 'VkImageAspectFlagBits').
		  ('VkImageLayout' -> 'VkImageLayout').
		  ('VkImageTiling' -> 'VkImageTiling').
		  ('VkImageType' -> 'VkImageType').
		  ('VkImageUsage' -> 'VkImageUsageFlagBits').
		  ('VkMemoryProperty' -> 'VkMemoryPropertyFlagBits').
		  ('VkPipelineBindPoint' -> 'VkPipelineBindPoint').
		  ('VkPipelineStage2' -> 'VkPipelineStageFlagBits2').
		  ('VkPolygonMode' -> 'VkPolygonMode').
		  ('VkPrimitiveTopology' -> 'VkPrimitiveTopology').
		  ('VkQueueFlag' -> 'VkQueueFlagBits').
		  ('VkResult' -> 'VkResult').
		  ('VkSampleCount' -> 'VkSampleCountFlagBits').
		  ('VkSamplerAddressMode' -> 'VkSamplerAddressMode').
		  ('VkSamplerMipmapMode' -> 'VkSamplerMipmapMode').
		  ('VkShaderStage' -> 'VkShaderStageFlagBits').
		  ('VkStructureType' -> 'VkStructureType').
		  ('VkSubgroupFeature' -> 'VkSubgroupFeatureFlagBits').
		  ('VkSubmitFlag' -> 'VkSubmitFlagBits').
		  ('VkSubpassContents' -> 'VkSubpassContents').
		  ('VkSurfaceTransform' -> 'VkSurfaceTransformFlagBitsKHR').
		  ('VkVertexInputRate' -> 'VkVertexInputRate') }
]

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

{ #category : 'commands' }
VkBindingGenerator >> argumentNameOf: aParameter [
	"The variable a parameter is given in. Vk class has variables of its own, and an argument of
	 the same name would hide one: layout becomes aLayout."

	| word |
	word := self keywordOf: aParameter.
	^ (Vk class allInstVarNames includes: word asSymbol)
		  ifTrue: [ 'a' , word capitalized ]
		  ifFalse: [ word ]
]

{ #category : 'commands' }
VkBindingGenerator >> argumentTypeOf: aParameter [
	"The type an ffiCall writes in front of an argument. uFFI reads the handle variable of an
	 argument typed as a handle class, which a null address has not, so a handle that may be null
	 is an address: void* takes both."

	(self isAddress: aParameter) ifTrue: [ ^ 'void*' ].
	(layout categoryOf: aParameter type) = #handle ifFalse: [
		^ self class uffiNames at: (layout primitiveNamed: aParameter type) ].
	^ aParameter isOptional
		  ifTrue: [ 'void*' ]
		  ifFalse: [ aParameter type , '_H' ]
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

{ #category : 'inspecting' }
VkBindingGenerator >> commandRows [
	"One row a command of the manifest this registry declares, with the state of its method.
	 Nothing is written."

	^ (self class commandNames asArray select: [ :each | parser commands includesKey: each ]) collect: [ :each |
		  PVFactRow name: each value: (self stateOf: (self commandSourceOf: each) in: Vk class) ]
]

{ #category : 'commands' }
VkBindingGenerator >> commandSelectorOf: aCommandName [
	"vkCreateBuffer is createBuffer:createInfo:allocator:buffer:. The first argument is the object
	 the command belongs to, and the command name is its keyword."

	^ (self keywordsOf: aCommandName) inject: '' into: [ :selector :each | selector , each , ':' ]
]

{ #category : 'commands' }
VkBindingGenerator >> commandSourceOf: aCommandName [
	"The class-side method of Vk that calls that command."

	| params |
	params := (parser commands at: aCommandName) params.
	^ String streamContents: [ :stream |
		  (self keywordsOf: aCommandName) with: params asArray do: [ :word :each |
			  stream nextPutAll: word; nextPutAll: ': '; nextPutAll: (self argumentNameOf: each); space ].
		  stream skip: -1; cr; cr; tab;
			  nextPutAll: '^ self ffiCall: #( '; nextPutAll: (self returnTypeOf: aCommandName); space;
			  nextPutAll: aCommandName; nextPutAll: ' ('.
		  params
			  do: [ :each |
				  stream cr; tab; tab;
					  nextPutAll: (self argumentTypeOf: each); space;
					  nextPutAll: (self argumentNameOf: each) ]
			  separatedBy: [ stream nextPut: $, ].
		  stream nextPutAll: ' ) )' ]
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

{ #category : 'constants' }
VkBindingGenerator >> constantSourcesOf: anEnumName [
	"The method of each constant, sorted by selector."

	| names values |
	names := self constantsOf: anEnumName.
	values := (parser enums at: anEnumName) values.
	^ names keys sorted asArray collect: [ :each |
		  | name |
		  name := names at: each.
		  String cr join: { each. String tab , '"' , name , '"'. ''. String tab , '^ ' , (values at: name) printString } ]
]

{ #category : 'constants' }
VkBindingGenerator >> constantsOf: anEnumName [
	"Selector -> registry name, one for each value of the enum. An alias is left out: it is a
	 second spelling of a value that has its name already."

	| names |
	names := Dictionary new.
	(parser enums at: anEnumName) ownNames do: [ :each |
		| selector |
		selector := self selectorFor: each in: anEnumName.
		names at: selector ifPresent: [ :other |
			self error: other , ' and ' , each , ' would both be ' , selector ].
		names at: selector put: each ].
	^ names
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

{ #category : 'inspecting' }
VkBindingGenerator >> enumRows [
	"One row an enum of the manifest this registry declares. Nothing is written."

	^ (self class enumNames select: [ :each | parser enums includesKey: each value ]) collect: [ :each |
		  PVFactRow name: each key value: (self stateOfEnum: each value as: each key) ]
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

{ #category : 'commands' }
VkBindingGenerator >> generateCommands [
	"Every command of the manifest, after the handles they take, and none the manifest no longer
	 names."

	self handlesTakenByCommands do: [ :each | self generateHandleNamed: each ].
	self class commandNames do: [ :each | self compile: (self commandSourceOf: each) in: Vk class ].
	self remove: self leftoverCommands from: Vk class
]

{ #category : 'constants' }
VkBindingGenerator >> generateEnum: anEnumName as: aClassName [
	"Write one constant a value, and take away the constants the registry no longer has. Only the
	 generated protocol is touched, so a mask this project made stays."

	| class |
	class := self
		         classNamed: aClassName
		         under: ((parser enums at: anEnumName) type = #bitmask
				          ifTrue: [ VkFlagConstants ]
				          ifFalse: [ VkValueConstants ]).
	(self constantSourcesOf: anEnumName) do: [ :each | self compile: each in: class class ].
	self remove: (self leftoverConstantsOf: anEnumName in: class) from: class class
]

{ #category : 'constants' }
VkBindingGenerator >> generateEnums [
	"Every enum of the manifest."

	self class enumNames do: [ :each | self generateEnum: each value as: each key ]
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

{ #category : 'commands' }
VkBindingGenerator >> handlesTakenByCommands [
	"The handles the bound commands take by class. One that may always be null is passed as an
	 address and needs no class."

	| names |
	names := Set new.
	self class commandNames do: [ :command |
		(parser commands at: command) params do: [ :each |
			((self argumentTypeOf: each) endsWith: '_H') ifTrue: [ names add: each type ] ] ].
	^ names sorted
]

{ #category : 'initialization' }
VkBindingGenerator >> initialize [
	super initialize.
	changes := OrderedCollection new
]

{ #category : 'inspecting' }
VkBindingGenerator >> inspectorCommands: aBuilder [
	"Whether the method of each bound command is what this registry gives."

	<inspectorPresentationOrder: 50 title: 'Commands'>
	^ PVFactRow
		  tableOf: self commandRows
		  nameColumn: 'Command'
		  valueColumn: 'Method'
		  in: aBuilder
]

{ #category : 'inspecting' }
VkBindingGenerator >> inspectorEnums: aBuilder [
	"Whether the constants of each bound enum are what this registry gives."

	<inspectorPresentationOrder: 40 title: 'Enums'>
	^ PVFactRow
		  tableOf: self enumRows
		  nameColumn: 'Enum'
		  valueColumn: 'Constants'
		  in: aBuilder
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

{ #category : 'commands' }
VkBindingGenerator >> isAddress: aParameter [
	"C passes an array as the address of its first element."

	^ aParameter isPointer or: [ aParameter arrayLength notNil ]
]

{ #category : 'constants' }
VkBindingGenerator >> isTaken: aSelector [
	"A constant of that name would hide what every class understands, or could not be compiled."

	^ (VkFlagConstants class canUnderstand: aSelector asSymbol) or: [
		  (VkValueConstants class canUnderstand: aSelector asSymbol) or: [
			  #( 'nil' 'true' 'false' 'self' 'super' 'thisContext' 'thisProcess' ) includes: aSelector ] ]
]

{ #category : 'commands' }
VkBindingGenerator >> keywordOf: aParameter [
	"The parameter name without the p of a pointer, two of them for a pointer to a pointer. The p
	 is a prefix only in front of a capital: pointCount is a word."

	| start |
	start := aParameter name findFirst: [ :each | each ~= $p ].
	^ (start > 1 and: [ (self isAddress: aParameter) and: [ (aParameter name at: start) isUppercase ] ])
		  ifTrue: [ (aParameter name allButFirst: start - 1) uncapitalized ]
		  ifFalse: [ aParameter name ]
]

{ #category : 'commands' }
VkBindingGenerator >> keywordsOf: aCommandName [
	^ { (aCommandName allButFirst: 2) uncapitalized }
	  , ((parser commands at: aCommandName) params allButFirst collect: [ :each | self keywordOf: each ]) asArray
]

{ #category : 'constants' }
VkBindingGenerator >> lastWordOfStem: aStem [
	"Count for VkSampleCount and Access for VkAccess2."

	^ (aStem copyFrom: (aStem findLast: [ :each | each isUppercase ]) to: aStem size) reject: [ :each | each isDigit ]
]

{ #category : 'commands' }
VkBindingGenerator >> leftoverCommands [
	"The generated commands of Vk the manifest does not name."

	| selectors |
	selectors := self class commandNames collect: [ :each | (self commandSelectorOf: each) asSymbol ].
	^ (Vk class selectorsInProtocol: self class generatedProtocol) reject: [ :each | selectors includes: each ]
]

{ #category : 'constants' }
VkBindingGenerator >> leftoverConstantsOf: anEnumName in: aClass [
	"The generated constants of aClass the registry has no entry for."

	| names |
	names := self constantsOf: anEnumName.
	^ (aClass class selectorsInProtocol: self class generatedProtocol) reject: [ :each | names includesKey: each ]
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

{ #category : 'installing' }
VkBindingGenerator >> remove: someSelectors from: aBehavior [
	someSelectors do: [ :each |
		aBehavior removeSelector: each.
		changes add: aBehavior name , ' >> ' , each , ' removed' ]
]

{ #category : 'commands' }
VkBindingGenerator >> returnTypeOf: aCommandName [
	"A command answers nothing, a number, or the address of a function."

	| type |
	type := (parser commands at: aCommandName) returnType.
	type = 'void' ifTrue: [ ^ type ].
	^ (layout categoryOf: type) = #funcpointer
		  ifTrue: [ 'void*' ]
		  ifFalse: [ self class uffiNames at: (layout primitiveNamed: type) ]
]

{ #category : 'constants' }
VkBindingGenerator >> selectorFor: anEntryName in: anEnumName [
	"The selector of a constant: the entry name without what the enum already says."

	| stem name words selector |
	stem := self stemOf: anEnumName.
	name := (self vendorTagOf: anEnumName) = (self vendorTagOf: anEntryName)
		        ifTrue: [ self withoutVendorTag: anEntryName ]
		        ifFalse: [ anEntryName ].
	words := (self wordsOf: name after: stem) collect: [ :each | self wordFor: each ].
	words first first isDigit ifTrue: [ words := { (self lastWordOfStem: stem) } , words ].
	selector := (String empty join: words) uncapitalized.
	^ ((self isTaken: selector)
		   ifTrue: [ selector , (self lastWordOfStem: stem) ]
		   ifFalse: [ selector ]) asSymbol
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
VkBindingGenerator >> stateOfEnum: anEnumName as: aClassName [
	"#absent, #current, or how many constants generating would write or remove, those a method
	 written by hand keeps out counted too."

	| class stale |
	class := self class environment at: aClassName asSymbol ifAbsent: [ ^ #absent ].
	stale := ((self constantSourcesOf: anEnumName) count: [ :each | (self stateOf: each in: class class) ~= #current ])
	         + (self leftoverConstantsOf: anEnumName in: class) size.
	^ stale = 0
		  ifTrue: [ #current ]
		  ifFalse: [ stale printString , ' constants differ' ]
]

{ #category : 'constants' }
VkBindingGenerator >> stemOf: anEnumName [
	"What the entries of an enum repeat of its name: VkAccess2 for VkAccessFlagBits2 and
	 VkColorSpace for VkColorSpaceKHR."

	^ (self withoutVendorTag: anEnumName) copyReplaceAll: 'FlagBits' with: ''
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

{ #category : 'constants' }
VkBindingGenerator >> vendorTagOf: aName [
	"The vendor tag aName ends with, or an empty string."

	^ parser vendorTags detect: [ :each | aName endsWith: each ] ifNone: [ '' ]
]

{ #category : 'constants' }
VkBindingGenerator >> withoutVendorTag: aName [
	^ aName allButLast: (self vendorTagOf: aName) size
]

{ #category : 'constants' }
VkBindingGenerator >> wordFor: aRegistryWord [
	"A vendor tag stays in capitals. A word that begins with a digit is kept as the registry
	 writes it, 2D or 4X4, unless a whole word follows the number: 16BIT is 16Bit."

	| start |
	(parser vendorTags includes: aRegistryWord) ifTrue: [ ^ aRegistryWord ].
	start := aRegistryWord findFirst: [ :each | each isLetter ].
	start = 1 ifTrue: [ ^ aRegistryWord asLowercase capitalized ].
	(start > 0 and: [ start < aRegistryWord size and: [ (aRegistryWord at: start + 1) isLetter ] ]) ifFalse: [ ^ aRegistryWord ].
	^ (aRegistryWord first: start) , (aRegistryWord allButFirst: start) asLowercase
]

{ #category : 'constants' }
VkBindingGenerator >> wordsOf: anEntryName after: aStem [
	"The words of an entry name once those of the enum are taken off, or all of them when the
	 entry does not repeat the enum: VK_SUCCESS is a VkResult."

	| words rest taken |
	words := anEntryName substrings: '_'.
	rest := aStem asUppercase.
	taken := words detectIndex: [ :each |
		         rest := (rest beginsWith: each asUppercase)
			                 ifTrue: [ rest allButFirst: each size ]
			                 ifFalse: [ ^ words ].
		         rest isEmpty ] ifNone: [ ^ words ].
	^ words allButFirst: taken
]
