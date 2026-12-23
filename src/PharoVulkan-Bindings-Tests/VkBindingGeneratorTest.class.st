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
