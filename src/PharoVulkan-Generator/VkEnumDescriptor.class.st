"
Describes one Vulkan enum or bitmask group as parsed from vk.xml.

type is #enum or #bitmask. values is a Dictionary of valueName String -> Integer, holding the values the top-level <enums> block declares together with those the Vulkan features and the extensions Vulkan supports add to it, aliases included. A bitmask value is the bit itself, not its position.
"
Class {
	#name : 'VkEnumDescriptor',
	#superclass : 'Object',
	#instVars : [
		'name',
		'type',
		'values',
		'aliasNames'
	],
	#category : 'PharoVulkan-Generator-Vulkan',
	#package : 'PharoVulkan-Generator',
	#tag : 'Vulkan'
}

{ #category : 'accessing' }
VkEnumDescriptor >> aliasNames [
	"The names in values that are a second spelling of another one, such as the name an extension
	 value kept after it was promoted."

	^ aliasNames ifNil: [ aliasNames := Set new ]
]

{ #category : 'inspecting' }
VkEnumDescriptor >> describeValue: aNumber [
	"A value in hexadecimal, the sign in front of the radix; a single bit of a bitmask also
	 names its position, which is how vk.xml declares it. The API constants hold floats too."

	| text |
	aNumber isInteger ifFalse: [ ^ aNumber printString ].
	text := aNumber printStringRadix: 16.
	^ (type = #bitmask and: [ aNumber isPowerOfTwo ])
		  ifTrue: [ text , ' (bit ' , (aNumber highBit - 1) printString , ')' ]
		  ifFalse: [ text ]
]

{ #category : 'inspecting' }
VkEnumDescriptor >> inspectorValues: aBuilder [
	"Every value this enum holds once the features and the extensions have added theirs, read
	 from the parsed dictionary without changing it."

	<inspectorPresentationOrder: 30 title: 'Values'>
	^ PVFactRow
		  tableOf: self valueRows
		  nameColumn: 'Name'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'accessing' }
VkEnumDescriptor >> name [
    ^ name
]

{ #category : 'accessing' }
VkEnumDescriptor >> name: aValue [
    name := aValue
]

{ #category : 'accessing' }
VkEnumDescriptor >> ownNames [
	"The names that are no alias, sorted, so each value has the one name the registry prefers."

	^ (values keys reject: [ :each | self aliasNames includes: each ]) sorted asArray
]

{ #category : 'accessing' }
VkEnumDescriptor >> type [
    ^ type
]

{ #category : 'accessing' }
VkEnumDescriptor >> type: aValue [
    type := aValue
]

{ #category : 'inspecting' }
VkEnumDescriptor >> valueRows [
	"One row per name, in the order of the values and then of the names, so a bit and its alias
	 sit together."

	^ (values associations asSortedCollection: [ :a :b |
		   a value = b value
			   ifTrue: [ a key <= b key ]
			   ifFalse: [ a value < b value ] ]) asArray collect: [ :each |
		  PVFactRow name: each key value: (self describeValue: each value) ]
]

{ #category : 'accessing' }
VkEnumDescriptor >> values [
    ^ values
]

{ #category : 'accessing' }
VkEnumDescriptor >> values: aValue [
    values := aValue
]
