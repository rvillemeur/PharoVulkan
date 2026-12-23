"
I compute where C places the members of a Vulkan structure, from vk.xml alone.

I know nothing of uFFI, so that the layout uFFI gives a binding can be held against mine. The rules are those of a 64-bit C compiler: a member starts at a multiple of its alignment, and a structure is as aligned as its widest member and padded to a multiple of that.

A bitfield and a union are refused, because I would place what follows them wrongly.
"
Class {
	#name : 'VkRegistryLayout',
	#superclass : 'Object',
	#instVars : [
		'parser'
	],
	#category : 'PharoVulkan-Generator-Vulkan',
	#package : 'PharoVulkan-Generator',
	#tag : 'Vulkan'
}

{ #category : 'instance creation' }
VkRegistryLayout class >> on: aVkXmlParser [
	^ self new
		  parser: aVkXmlParser;
		  yourself
]

{ #category : 'constants' }
VkRegistryLayout class >> pointerSize [
	"What a pointer or a handle takes on a 64-bit system."

	^ 8
]

{ #category : 'constants' }
VkRegistryLayout class >> primitiveSizes [
	"The bytes each C type the registry builds on takes on a 64-bit system. Each is as aligned as
	 it is wide."

	^ {
		  ('char' -> 1).
		  ('int8_t' -> 1).
		  ('uint8_t' -> 1).
		  ('int16_t' -> 2).
		  ('uint16_t' -> 2).
		  ('int32_t' -> 4).
		  ('uint32_t' -> 4).
		  ('float' -> 4).
		  ('int64_t' -> 8).
		  ('uint64_t' -> 8).
		  ('double' -> 8).
		  ('size_t' -> 8) } asDictionary
]

{ #category : 'layout' }
VkRegistryLayout >> alignmentOfMember: aMember [
	"An array is as aligned as one of its elements."

	^ aMember isPointer
		  ifTrue: [ self class pointerSize ]
		  ifFalse: [ self alignmentOfTypeNamed: aMember type ]
]

{ #category : 'layout' }
VkRegistryLayout >> alignmentOfTypeNamed: aTypeName [
	"A structure is as aligned as its most aligned member; any other type is as aligned as it is
	 wide."

	^ (self categoryOf: aTypeName) = #struct
		  ifTrue: [ (self typeNamed: aTypeName) members inject: 1 into: [ :widest :each | widest max: (self alignmentOfMember: each) ] ]
		  ifFalse: [ self sizeOfTypeNamed: aTypeName ]
]

{ #category : 'types' }
VkRegistryLayout >> categoryOf: aTypeName [
	"The category of that type, or #primitive for one C itself declares."

	^ (self class primitiveSizes includesKey: aTypeName)
		  ifTrue: [ #primitive ]
		  ifFalse: [ (self typeNamed: aTypeName) category ]
]

{ #category : 'inspecting' }
VkRegistryLayout >> inspectorSizes: aBuilder [
	"How many bytes C gives each structure of the registry."

	<inspectorPresentationOrder: 30 title: 'Sizes'>
	^ PVFactRow
		  tableOf: self structureRows
		  nameColumn: 'Structure'
		  valueColumn: 'Size'
		  in: aBuilder
]

{ #category : 'accessing' }
VkRegistryLayout >> parser: aVkXmlParser [
	parser := aVkXmlParser
]

{ #category : 'types' }
VkRegistryLayout >> primitiveNamed: aTypeName [
	"The C type aTypeName stands for once its typedefs are followed: uint64_t for VkAccessFlags2.
	 C makes an enum an int; the registry's own headers make a bitmask unsigned."

	(self class primitiveSizes includesKey: aTypeName) ifTrue: [ ^ aTypeName ].
	parser enums at: aTypeName ifPresent: [ :enum |
		^ enum type = #bitmask
			  ifTrue: [ 'uint32_t' ]
			  ifFalse: [ 'int32_t' ] ].
	^ self primitiveNamed: ((self typeNamed: aTypeName) baseType ifNil: [
			   self error: 'vk.xml: ' , aTypeName , ' stands for no C type' ])
]

{ #category : 'layout' }
VkRegistryLayout >> rowsOf: aTypeName [
	"One row { member name. offset. bytes } per member of that structure, in declaration order."

	| type end |
	type := self typeNamed: aTypeName.
	type category = #struct ifFalse: [ ^ self error: 'vk.xml: ' , aTypeName , ' is a ' , type category , ' and no structure' ].
	end := 0.
	^ type members asArray collect: [ :each |
		  | offset size |
		  size := self sizeOfMember: each.
		  offset := end roundUpTo: (self alignmentOfMember: each).
		  end := offset + size.
		  { each name. offset. size } ]
]

{ #category : 'layout' }
VkRegistryLayout >> sizeOfMember: aMember [
	| one |
	aMember bitWidth ifNotNil: [ ^ self error: 'vk.xml: ' , aMember name , ' is a bitfield, which has no place of its own' ].
	one := aMember isPointer
		       ifTrue: [ self class pointerSize ]
		       ifFalse: [ self sizeOfTypeNamed: aMember type ].
	^ one * (aMember arrayLength ifNil: [ 1 ])
]

{ #category : 'layout' }
VkRegistryLayout >> sizeOfTypeNamed: aTypeName [
	"The bytes one value of that type takes, the padding at the end of a structure included."

	| last category |
	category := self categoryOf: aTypeName.
	category = #handle ifTrue: [ ^ self class pointerSize ].
	(#( #struct #union ) includes: category) ifFalse: [
		^ self class primitiveSizes at: (self primitiveNamed: aTypeName) ].
	last := (self rowsOf: aTypeName) last.
	^ last second + last third roundUpTo: (self alignmentOfTypeNamed: aTypeName)
]

{ #category : 'inspecting' }
VkRegistryLayout >> structureRows [
	"One row a structure of the registry: its size, or the reason it has none here."

	^ ((parser types values select: [ :each | each category = #struct and: [ each alias isNil ] ]) asArray
		   sorted: [ :a :b | a name <= b name ]) collect: [ :each |
		  PVFactRow
			  name: each name
			  value: ([ (self sizeOfTypeNamed: each name) printString , ' bytes' ]
					   on: Error
					   do: [ :refusal | refusal messageText ]) ]
]

{ #category : 'types' }
VkRegistryLayout >> typeNamed: aTypeName [
	"The descriptor of that type, or of the one it was renamed to."

	| type |
	type := parser types at: aTypeName ifAbsent: [ self error: 'vk.xml declares no type ' , aTypeName ].
	^ type alias
		  ifNil: [ type ]
		  ifNotNil: [ :alias | self typeNamed: alias ]
]
