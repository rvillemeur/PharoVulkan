"
I state what the binding generator derives from vk.xml: the C layout of a structure, the uFFI spelling of a member, the selector of a command and the name of a constant.

The figures come from small registries written in each test, or from a structure whose C layout is worked out in the comment.
"
Class {
	#name : 'VkBindingGeneratorTest',
	#superclass : 'TestCase',
	#category : 'PharoVulkan-Bindings-Tests-Tests',
	#package : 'PharoVulkan-Bindings-Tests',
	#tag : 'Tests'
}

{ #category : 'helpers' }
VkBindingGeneratorTest >> generatorOfCommands: aString [
	"A generator over a registry of those <command> elements and the types they name."

	^ VkBindingGenerator on: (VkRegistryExamples parserOf: '<registry><types><type category="basetype">typedef <type>uint32_t</type> <name>VkFlags</name>;</type><type category="handle"><type>VK_DEFINE_HANDLE</type>(<name>VkDevice</name>)</type><type category="handle"><type>VK_DEFINE_HANDLE</type>(<name>VkFence</name>)</type><type category="handle"><type>VK_DEFINE_HANDLE</type>(<name>VkPipelineLayout</name>)</type><type name="VkResult" category="enum"/></types><commands>' , aString , '</commands><enums name="VkResult" type="enum"><enum value="0" name="VK_SUCCESS"/></enums></registry>')
]

{ #category : 'helpers' }
VkBindingGeneratorTest >> generatorOfEnums: aString [
	"A generator over a registry of those <enums> blocks and two vendor tags."

	^ VkBindingGenerator on: (VkRegistryExamples parserOf: '<registry><tags><tag name="KHR"/><tag name="EXT"/></tags>' , aString , '</registry>')
]

{ #category : 'helpers' }
VkBindingGeneratorTest >> layoutOfMembers: aString [
	"The layout of a structure VkSample holding those <member> elements."

	^ VkRegistryLayout on: (self parserOfTypes:
			   '<type category="struct" name="VkSample">' , aString , '</type>')
]

{ #category : 'helpers' }
VkBindingGeneratorTest >> parserOfTypes: aString [
	"A parser that has read a registry holding those <type> elements, the primitive types vk.xml
	 builds on, and the two enums the tests use."

	| file parser |
	file := FileSystem memory root / 'vk.xml'.
	file writeStreamDo: [ :stream |
		stream
			nextPutAll: '<registry><types><type category="basetype">typedef <type>uint32_t</type> <name>VkFlags</name>;</type><type category="basetype">typedef <type>uint64_t</type> <name>VkFlags64</name>;</type><type category="basetype">typedef <type>uint64_t</type> <name>VkDeviceSize</name>;</type><type name="VkStructureType" category="enum"/><type name="VkSampleFlagBits" category="enum"/><type category="handle"><type>VK_DEFINE_HANDLE</type>(<name>VkDevice</name>)</type>';
			nextPutAll: aString;
			nextPutAll: '</types><enums name="VkStructureType" type="enum"><enum value="7" name="VK_STRUCTURE_TYPE_SAMPLE"/></enums><enums name="VkSampleFlagBits" type="bitmask"><enum bitpos="0" name="VK_SAMPLE_ONE_BIT"/></enums></registry>' ].
	parser := VkXmlParser new.
	parser parseFile: file.
	^ parser
]

{ #category : 'helpers' }
VkBindingGeneratorTest >> removeGeneratedSampleAfter: aBlock [
	"Run aBlock, then take the class it generated out of the image, whatever happened."

	aBlock ensure: [
		self class environment at: #VkGeneratedSample ifPresent: [ :class | class removeFromSystem ] ]
]

{ #category : 'tests - layout' }
VkBindingGeneratorTest >> testABitfieldAUnionAndAnUnknownTypeAreRefused [
	"Each would be laid out wrongly if it were guessed at, and every member after it with it, so
	 the error names the type or the member instead."

	self
		should: [ (self layoutOfMembers: '<member><type>uint32_t</type> <name>mask</name>:8</member>') rowsOf: 'VkSample' ]
		raise: Error
		whoseDescriptionIncludes: 'mask'
		description: 'a bitfield was laid out'.
	self
		should: [ (self layoutOfMembers: '<member><type>VkMissing</type> <name>value</name></member>') rowsOf: 'VkSample' ]
		raise: Error
		whoseDescriptionIncludes: 'VkMissing'
		description: 'an unknown type was laid out'.
	self
		should: [
			(VkRegistryLayout on: (self parserOfTypes: '<type category="union" name="VkClearColorValue"><member><type>float</type> <name>float32</name>[4]</member></type>'))
				rowsOf: 'VkClearColorValue' ]
		raise: Error
		whoseDescriptionIncludes: 'VkClearColorValue'
		description: 'a union was laid out'
]

{ #category : 'tests - commands' }
VkBindingGeneratorTest >> testACommandIsNamedAfterItsArguments [
	"A pointer loses the p the registry puts in front of it, ppData both of them. A name that only
	 begins with p keeps it: pointCount and path are words."

	| generator |
	generator := self generatorOfCommands: '<command><proto><type>VkResult</type> <name>vkMapSample</name></proto><param><type>VkDevice</type> <name>device</name></param><param><type>uint32_t</type> <name>pointCount</name></param><param>const <type>void</type>* <name>pNext</name></param><param><type>void</type>** <name>ppData</name></param><param><type>char</type>* <name>path</name></param></command>'.
	self
		assert: (generator commandSelectorOf: 'vkMapSample')
		equals: #mapSample:pointCount:next:data:path:
]

{ #category : 'tests - commands' }
VkBindingGeneratorTest >> testACommandPassesEachArgumentAsTheRegistryTypesIt [
	"A handle goes by its class, a number by its width, a pointer or an array as an address. A
	 handle that may be null goes as an address too: uFFI reads the handle variable of whatever
	 it is given as a class, and a null address has none."

	| generator |
	generator := self generatorOfCommands: '<command><proto><type>VkResult</type> <name>vkSample</name></proto><param><type>VkDevice</type> <name>device</name></param><param optional="true"><type>VkFence</type> <name>fence</name></param><param optional="true"><type>VkFlags</type> <name>flags</name></param><param optional="false,true"><type>uint32_t</type>* <name>pCount</name></param><param>const <type>float</type> <name>blend</name>[4]</param></command>'.
	self
		assert: (generator commandSourceOf: 'vkSample')
		equals: (String cr join: {
				 'sample: device fence: fence flags: flags count: count blend: blend'.
				 ''.
				 String tab , '^ self ffiCall: #( int32 vkSample ('.
				 String tab , String tab , 'VkDevice_H device,'.
				 String tab , String tab , 'void* fence,'.
				 String tab , String tab , 'uint32 flags,'.
				 String tab , String tab , 'void* count,'.
				 String tab , String tab , 'void* blend ) )' })
]

{ #category : 'tests - constants' }
VkBindingGeneratorTest >> testAConstantIsNamedAfterItsEntryWithoutTheEnum [
	"What the enum name already says is dropped, its vendor tag included; another vendor's tag
	 stays in capitals. A name that would begin with a digit takes the last word of the enum in
	 front. An entry that does not repeat the enum, as a result code does not, keeps its whole
	 name."

	| generator |
	generator := self generatorOfEnums: '<enums name="VkSampleFlagBits2" type="bitmask"><enum bitpos="0" name="VK_SAMPLE_2_HOST_READ_BIT"/><enum bitpos="1" name="VK_SAMPLE_2_HOST_WRITE_BIT_EXT"/></enums><enums name="VkSampleTypeKHR" type="enum"><enum value="0" name="VK_SAMPLE_TYPE_OPAQUE_KHR"/><enum value="1" name="VK_SAMPLE_TYPE_2D_ARRAY_KHR"/><enum value="2" name="VK_SAMPLE_TYPE_INHERIT_EXT"/><enum value="3" name="VK_SAMPLE_TYPE_WITH_16BIT_STORAGE_KHR"/></enums><enums name="VkResult" type="enum"><enum value="-4" name="VK_ERROR_DEVICE_LOST"/></enums>'.
	self assert: (generator selectorFor: 'VK_SAMPLE_2_HOST_READ_BIT' in: 'VkSampleFlagBits2') equals: #hostReadBit.
	self assert: (generator selectorFor: 'VK_SAMPLE_2_HOST_WRITE_BIT_EXT' in: 'VkSampleFlagBits2') equals: #hostWriteBitEXT.
	self assert: (generator selectorFor: 'VK_SAMPLE_TYPE_OPAQUE_KHR' in: 'VkSampleTypeKHR') equals: #opaque.
	self assert: (generator selectorFor: 'VK_SAMPLE_TYPE_2D_ARRAY_KHR' in: 'VkSampleTypeKHR') equals: #type2DArray.
	self assert: (generator selectorFor: 'VK_SAMPLE_TYPE_INHERIT_EXT' in: 'VkSampleTypeKHR') equals: #inheritEXT.
	self assert: (generator selectorFor: 'VK_SAMPLE_TYPE_WITH_16BIT_STORAGE_KHR' in: 'VkSampleTypeKHR') equals: #with16BitStorage.
	self assert: (generator selectorFor: 'VK_ERROR_DEVICE_LOST' in: 'VkResult') equals: #vkErrorDeviceLost
]

{ #category : 'tests - constants' }
VkBindingGeneratorTest >> testAConstantNeverHidesASelectorItsClassUnderstands [
	"A constant named class or new would answer a number to whoever sends the message for what it
	 means everywhere else, so it takes the last word of its enum behind. A reserved word cannot
	 be a selector at all and is treated alike."

	| generator |
	generator := self generatorOfEnums: '<enums name="VkSampleMode" type="enum"><enum value="0" name="VK_SAMPLE_MODE_CLASS"/><enum value="1" name="VK_SAMPLE_MODE_TRUE"/></enums>'.
	self assert: (generator selectorFor: 'VK_SAMPLE_MODE_CLASS' in: 'VkSampleMode') equals: #classMode.
	self assert: (generator selectorFor: 'VK_SAMPLE_MODE_TRUE' in: 'VkSampleMode') equals: #trueMode
]

{ #category : 'tests - constants' }
VkBindingGeneratorTest >> testAConstantTheRegistryNoLongerHasIsRemoved [
	"Only from the generated protocol: a constant this project makes, such as a mask of several
	 bits, is written by hand and stays."

	| generator class |
	generator := self generatorOfEnums: '<enums name="VkSampleMode" type="enum"><enum value="0" name="VK_SAMPLE_MODE_FIRST"/></enums>'.
	self removeGeneratedSampleAfter: [
		class := (VkValueConstants << #VkGeneratedSample package: VkValueConstants package name) install.
		class class compile: 'former ^ 7' classified: VkBindingGenerator generatedProtocol.
		class class compile: 'chosenHere ^ 8' classified: 'constants'.
		generator generateEnum: 'VkSampleMode' as: 'VkGeneratedSample'.
		self assert: class class selectors sorted asArray equals: #( #chosenHere #first ).
		self assert: (class nameForValue: 0) equals: #first.
		self assert: (generator changes includes: 'VkGeneratedSample class >> former removed') ]
]

{ #category : 'tests - structures' }
VkBindingGeneratorTest >> testAFieldThatIsGoneTakesItsAccessorsWithIt [
	"An accessor uFFI wrote for a field the registry no longer has would read an offset nobody
	 maintains, so it goes with the field."

	| generator class |
	generator := VkBindingGenerator on: (self parserOfTypes: '<type category="struct" name="VkGeneratedSample"><member><type>uint32_t</type> <name>count</name></member></type>').
	self removeGeneratedSampleAfter: [
		class := (VkStructure << #VkGeneratedSample package: VkStructure package name) install.
		class class compile: 'fieldsDesc ^ #( uint32 count; uint32 formerField )' classified: VkBindingGenerator generatedProtocol.
		class rebuildFieldAccessors.
		self assert: (class includesSelector: #formerField:).
		generator generateStructureNamed: 'VkGeneratedSample'.
		self deny: (class includesSelector: #formerField).
		self deny: (class includesSelector: #formerField:).
		self deny: (class hasClassVarNamed: #OFFSET_FORMERFIELD).
		self assert: (class includesSelector: #count:) ]
]

{ #category : 'tests - structures' }
VkBindingGeneratorTest >> testAGeneratedStructureIsInstalledOnceAndLaidOutAsC [
	"A structure nobody declared yet: its class is created with its fields, uFFI lays it out as
	 C does, and generating it again changes nothing."

	| generator class written |
	generator := VkBindingGenerator on: (self parserOfTypes: '<type category="struct" name="VkGeneratedSample"><member values="VK_STRUCTURE_TYPE_SAMPLE"><type>VkStructureType</type> <name>sType</name></member><member>const <type>void</type>* <name>pNext</name></member><member><type>float</type> <name>bias</name>[2]</member><member><type>VkDeviceSize</type> <name>size</name></member></type>').
	self removeGeneratedSampleAfter: [
		generator generateStructureNamed: 'VkGeneratedSample'.
		class := self class environment at: #VkGeneratedSample.
		self assert: class superclass equals: VkStructure.
		self assert: class package equals: VkStructure package.
		self assert: (class class >> #fieldsDesc) protocolName equals: VkBindingGenerator generatedProtocol.
		self
			assert: (class layoutRows collect: [ :each | each asArray ]) asArray
			equals: #( #( #sType 0 4 ) #( #pNext 8 8 ) #( #bias 16 8 ) #( #size 24 8 ) ).
		written := generator changes asArray.
		self assert: (written includes: 'VkGeneratedSample class >> fieldsDesc').
		generator generateStructureNamed: 'VkGeneratedSample'.
		self assert: generator changes asArray equals: written ]
]

{ #category : 'tests - structures' }
VkBindingGeneratorTest >> testAMemberIsSpelledAsTheUFFITypeThatHoldsIt [
	"The spelling decides the size uFFI gives the field and the accessor it writes. An enum is
	 signed as in C and a bitmask is not; a 64-bit bitmask keeps its width; a handle is its _H
	 class; a fixed array is a pool variable named after its element and its length."

	| parser generator |
	parser := self parserOfTypes: '<type category="bitmask">typedef <type>VkFlags64</type> <name>VkSampleFlags2</name>;</type><type category="struct" name="VkExtent"><member><type>uint32_t</type> <name>width</name></member></type><type category="struct" name="VkSample"><member><type>VkStructureType</type> <name>sType</name></member><member><type>VkSampleFlagBits</type> <name>bit</name></member><member><type>VkSampleFlags2</type> <name>flags</name></member><member><type>VkDevice</type> <name>device</name></member><member><type>VkExtent</type> <name>extent</name></member><member><type>float</type> <name>bias</name>[2]</member><member><type>char</type> <name>label</name>[256]</member><member><type>size_t</type> <name>count</name></member></type>'.
	generator := VkBindingGenerator on: parser.
	self
		assert: ((parser types at: 'VkSample') members collect: [ :each | generator uffiTypeOf: each ]) asArray
		equals: #( 'int32' 'uint32' 'uint64' 'VkDevice_H*' 'VkExtent' 'Float_2' 'Uint8_256' 'uint64' )
]

{ #category : 'tests - layout' }
VkBindingGeneratorTest >> testAMemberStartsAtAMultipleOfItsAlignment [
	"An int32 at 0 leaves a hole of four bytes before the pointer at 8. The flags are 32 bits
	 wide, so the next 64-bit member starts at 24. The last byte pads the structure to 40, a
	 multiple of its widest member."

	| layout |
	layout := self layoutOfMembers: '<member><type>VkStructureType</type> <name>sType</name></member><member>const <type>void</type>* <name>pNext</name></member><member><type>VkFlags</type> <name>flags</name></member><member><type>VkDeviceSize</type> <name>size</name></member><member><type>uint8_t</type> <name>last</name></member>'.
	self
		assert: (layout rowsOf: 'VkSample')
		equals: #( #( 'sType' 0 4 ) #( 'pNext' 8 8 ) #( 'flags' 16 4 ) #( 'size' 24 8 ) #( 'last' 32 1 ) ).
	self assert: (layout sizeOfTypeNamed: 'VkSample') equals: 40.
	self assert: (layout alignmentOfTypeNamed: 'VkSample') equals: 8
]

{ #category : 'tests - structures' }
VkBindingGeneratorTest >> testAMethodWrittenByHandIsNeverReplaced [
	"The generated protocol is the generator's and every other one is not. A fieldsDesc outside
	 it stays as it was written, even where the registry says something else."

	| generator class |
	generator := VkBindingGenerator on: (self parserOfTypes: '<type category="struct" name="VkGeneratedSample"><member><type>uint32_t</type> <name>count</name></member></type>').
	self removeGeneratedSampleAfter: [
		class := (VkStructure << #VkGeneratedSample package: VkStructure package name) install.
		class class compile: 'fieldsDesc ^ #( uint64 count )' classified: 'by hand'.
		generator generateStructureNamed: 'VkGeneratedSample'.
		self assert: (class class sourceCodeAt: #fieldsDesc) equals: 'fieldsDesc ^ #( uint64 count )'.
		self assert: generator changes isEmpty ]
]

{ #category : 'tests - structures' }
VkBindingGeneratorTest >> testAPointerIsTypedOnlyWhereReadingItWritesNothing [
	"uFFI's getter of a typed pointer initialises the structure pointed at, and a structure of a
	 pNext chain stamps its sType there. Reading a field would write through a pointer that may
	 no longer be good, so such a pointer is a void*. A bound structure with no sType is typed,
	 and so is a string; anything unbound, or a pointer to pointers, is a void*."

	| parser generator |
	parser := self parserOfTypes: '<type category="struct" name="VkDescriptorPoolSize"><member><type>uint64_t</type> <name>size</name></member></type><type category="struct" name="VkSubmitInfo2"><member><type>VkStructureType</type> <name>sType</name></member></type><type category="struct" name="VkUnbound"><member><type>uint32_t</type> <name>x</name></member></type><type category="struct" name="VkSample"><member>const <type>VkDescriptorPoolSize</type>* <name>pRegions</name></member><member>const <type>VkSubmitInfo2</type>* <name>pSubmits</name></member><member>const <type>VkUnbound</type>* <name>pOther</name></member><member>const <type>char</type>* <name>pName</name></member><member>const <type>char</type>* const* <name>ppNames</name></member></type>'.
	generator := VkBindingGenerator on: parser.
	self
		assert: ((parser types at: 'VkSample') members collect: [ :each | generator uffiTypeOf: each ]) asArray
		equals: #( 'VkDescriptorPoolSize*' 'void*' 'void*' 'char*' 'void*' )
]

{ #category : 'tests - commands' }
VkBindingGeneratorTest >> testAnArgumentNeverHidesAVariableOfTheClass [
	"Vk class has variables of its own, layout and name among them, and an argument of the same
	 name would shadow one."

	| generator source |
	generator := self generatorOfCommands: '<command><proto><type>void</type> <name>vkSample</name></proto><param><type>VkPipelineLayout</type> <name>layout</name></param><param>const <type>char</type>* <name>pName</name></param></command>'.
	source := generator commandSourceOf: 'vkSample'.
	self assert: source lines first equals: 'sample: aLayout name: aName'.
	self assert: (source includesSubstring: 'VkPipelineLayout_H aLayout').
	self assert: (source includesSubstring: 'void* aName')
]

{ #category : 'tests - layout' }
VkBindingGeneratorTest >> testAnArrayAndANestedStructureKeepTheAlignmentOfWhatTheyHold [
	"Five bytes and a structure aligned on eight: the structure starts at 8 and not at 5. An
	 array of two of them takes 32 bytes. An array of four floats is aligned on four, so it
	 follows at 56 without a hole."

	| layout |
	layout := VkRegistryLayout on: (self parserOfTypes: '<type category="struct" name="VkInner"><member><type>uint32_t</type> <name>a</name></member><member><type>uint64_t</type> <name>b</name></member></type><type category="struct" name="VkSample"><member><type>uint8_t</type> <name>bytes</name>[5]</member><member><type>VkInner</type> <name>one</name></member><member><type>VkInner</type> <name>two</name>[2]</member><member><type>float</type> <name>four</name>[4]</member></type>').
	self
		assert: (layout rowsOf: 'VkSample')
		equals: #( #( 'bytes' 0 5 ) #( 'one' 8 16 ) #( 'two' 24 32 ) #( 'four' 56 16 ) ).
	self assert: (layout sizeOfTypeNamed: 'VkSample') equals: 72
]

{ #category : 'tests - structures' }
VkBindingGeneratorTest >> testAnArrayOfStructuresAnswersItsElementsInPlace [
	"The getter uFFI writes for such a field fails on its first element, so the generator writes
	 its own. Each element is a view on the store of the structure that holds it."

	| generator region |
	generator := VkBindingGenerator on: (self parserOfTypes: '<type category="struct" name="VkOffset3D"><member><type>int32_t</type> <name>x</name></member><member><type>int32_t</type> <name>y</name></member><member><type>int32_t</type> <name>z</name></member></type><type category="struct" name="VkGeneratedSample"><member><type>uint32_t</type> <name>count</name></member><member><type>VkOffset3D</type> <name>offsets</name>[2]</member></type>').
	self removeGeneratedSampleAfter: [
		generator generateStructureNamed: 'VkGeneratedSample'.
		region := (self class environment at: #VkGeneratedSample) new.
		self assert: region offsets size equals: 2.
		region offsets second x: 9.
		self assert: region offsets second x equals: 9.
		self assert: region offsets first x equals: 0.
		self assert: (region getHandle signedLongAt: 17) equals: 9 ]
]

{ #category : 'tests - constants' }
VkBindingGeneratorTest >> testAnEnumIsGeneratedWithOneConstantAValue [
	"The class is created under the superclass its kind asks for. An alias is a second spelling of
	 a value that has its name already, so it is not written and a value answers one name.
	 Generating again writes nothing."

	| generator class written |
	generator := self generatorOfEnums: '<enums name="VkSampleFlagBits" type="bitmask"><enum bitpos="0" name="VK_SAMPLE_READ_BIT"/><enum bitpos="1" name="VK_SAMPLE_WRITE_BIT"/><enum name="VK_SAMPLE_WRITE_BIT_KHR" alias="VK_SAMPLE_WRITE_BIT"/></enums>'.
	self removeGeneratedSampleAfter: [
		generator generateEnum: 'VkSampleFlagBits' as: 'VkGeneratedSample'.
		class := self class environment at: #VkGeneratedSample.
		self assert: class superclass equals: VkFlagConstants.
		self assert: (class class selectorsInProtocol: VkBindingGenerator generatedProtocol) sorted asArray equals: #( #readBit #writeBit ).
		self assert: class writeBit equals: 2.
		self assert: (class nameForFlags: 3) equals: 'Read|Write'.
		written := generator changes size.
		generator generateEnum: 'VkSampleFlagBits' as: 'VkGeneratedSample'.
		self assert: generator changes size equals: written ]
]

{ #category : 'tests - views' }
VkBindingGeneratorTest >> testTheCommandRowsTellWhatIsCurrent [
	"One row a command of the manifest this registry declares. Reading writes nothing."

	| generator |
	generator := self generatorOfCommands: '<command><proto><type>void</type> <name>vkQueueWaitIdle</name></proto><param><type>VkDevice</type> <name>device</name></param></command><command><proto><type>void</type> <name>vkNeverBound</name></proto><param><type>VkDevice</type> <name>device</name></param></command>'.
	self assert: (generator commandRows collect: [ :each | each name ]) asArray equals: #( 'vkQueueWaitIdle' ).
	self deny: generator commandRows first value equals: #current.
	self assert: generator changes isEmpty.
	self assert: (generator inspectorCommands: SpPresenter new) items size equals: 1
]

{ #category : 'tests - constants' }
VkBindingGeneratorTest >> testTheEnumRowsTellWhatIsCurrent [
	"One row an enum of the manifest this registry declares, asked of the constants themselves.
	 Reading writes nothing."

	| generator |
	generator := self generatorOfEnums: '<enums name="VkFilter" type="enum"><enum value="99" name="VK_FILTER_NEAREST"/></enums>'.
	self assert: (generator enumRows collect: [ :each | each name ]) equals: #( 'VkFilter' ).
	self deny: generator enumRows first value equals: 'current'.
	self assert: generator changes isEmpty.
	self assert: (generator inspectorEnums: SpPresenter new) items size equals: 1
]

{ #category : 'tests - views' }
VkBindingGeneratorTest >> testTheGeneratorSaysWhatItWouldDoWithAMethod [
	"The state of a method against the source the generator has for it. compile:in: and the
	 inspector tab both ask this one rule."

	| generator class |
	generator := VkBindingGenerator on: (self parserOfTypes: '').
	self removeGeneratedSampleAfter: [
		class := (VkStructure << #VkGeneratedSample package: VkStructure package name) install.
		self assert: (generator stateOf: 'sample ^ 1' in: class) equals: #absent.
		class compile: 'sample ^ 1' classified: VkBindingGenerator generatedProtocol.
		self assert: (generator stateOf: 'sample ^ 1' in: class) equals: #current.
		self assert: (generator stateOf: 'sample ^ 2' in: class) equals: #outdated.
		class compile: 'sample ^ 1' classified: 'accessing'.
		self assert: (generator stateOf: 'sample ^ 2' in: class) equals: #byHand ]
]

{ #category : 'tests - views' }
VkBindingGeneratorTest >> testTheLayoutSaysHowBigEachStructureIsOrWhyItRefusesIt [
	"The rows of the inspector tab. A structure holding a union is named with the reason, so a
	 reader sees what the calculator cannot place."

	| parser |
	parser := self parserOfTypes: '<type category="struct" name="VkOffset2D"><member><type>int32_t</type> <name>x</name></member><member><type>int32_t</type> <name>y</name></member></type><type category="struct" name="VkMasked"><member><type>uint32_t</type> <name>mask</name>:8</member></type>'.
	self
		assert: ((VkRegistryLayout on: parser) structureRows collect: [ :each | { each name. each value } ])
		equals: #( #( 'VkMasked' 'vk.xml: mask is a bitfield, which has no place of its own' ) #( 'VkOffset2D' '8 bytes' ) )
]

{ #category : 'tests - constants' }
VkBindingGeneratorTest >> testTheNamerListsWhatItWouldCallEachEntry [
	"The Names tab asks the rule for every entry of the registry, so it shows what a generation
	 would write."

	self
		assert: (VkRegistryExamples constantNamer nameRows collect: [ :each | each name -> each value ])
		equals: {
				('VK_SAMPLE_TYPE_2D_KHR' -> 'type2D').
				('VK_SAMPLE_TYPE_CLASS_KHR' -> 'classType').
				('VK_SAMPLE_TYPE_INHERIT_EXT' -> 'inheritEXT').
				('VK_SAMPLE_TYPE_OPAQUE_KHR' -> 'opaque') }
]

{ #category : 'tests - constants' }
VkBindingGeneratorTest >> testTwoEntriesOfOneNameAreRefused [
	"Two values cannot share a selector: one of them would be lost without a word."

	| generator |
	generator := self generatorOfEnums: '<enums name="VkSampleMode" type="enum"><enum value="0" name="VK_SAMPLE_MODE_A_B"/><enum value="1" name="VK_SAMPLE_MODE_A__B"/></enums>'.
	self
		should: [ generator constantsOf: 'VkSampleMode' ]
		raise: Error
		whoseDescriptionIncludes: 'aB'
		description: 'one of two values was lost'
]

{ #category : 'tests - structures' }
VkBindingGeneratorTest >> testWhatAStructureHoldsByValueIsGeneratedBeforeIt [
	"uFFI needs the size of a nested structure to place what follows it, so the nested one comes
	 first. A structure only pointed at is not needed and is not added."

	| generator |
	generator := VkBindingGenerator on: (self parserOfTypes: '<type category="struct" name="VkSample"><member><type>VkOuter</type> <name>outer</name></member><member>const <type>VkUnbound</type>* <name>pOther</name></member></type><type category="struct" name="VkOuter"><member><type>VkInner</type> <name>inner</name>[2]</member><member><type>VkDevice</type> <name>device</name></member></type><type category="struct" name="VkInner"><member><type>uint32_t</type> <name>x</name></member></type><type category="struct" name="VkUnbound"><member><type>uint32_t</type> <name>x</name></member></type>').
	self
		assert: (generator structuresNeededBy: #( 'VkSample' 'VkInner' )) asArray
		equals: #( 'VkInner' 'VkOuter' 'VkSample' ).
	self
		assert: (generator handlesHeldBy: #( 'VkSample' 'VkOuter' )) asArray
		equals: #( 'VkDevice' )
]
