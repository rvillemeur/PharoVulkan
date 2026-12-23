"
I name the constants of a bound enum after the entries of vk.xml.

An entry repeats the name of its enum, and I take that off: VK_IMAGE_LAYOUT_GENERAL of VkImageLayout is general. The vendor tag of the enum goes with it, and the tag of another vendor stays in capitals. A name that would begin with a digit takes the last word of the enum in front, and one that would hide what every class understands, or that is a reserved word, takes it behind.

I ask the parser for the vendor tags only, and I write nothing: VkBindingGenerator does.

Usage:
	(VkConstantNamer on: parser) selectorFor: 'VK_IMAGE_LAYOUT_GENERAL' in: 'VkImageLayout'
"
Class {
	#name : 'VkConstantNamer',
	#superclass : 'Object',
	#instVars : [
		'parser'
	],
	#category : 'PharoVulkan-Generator-Vulkan',
	#package : 'PharoVulkan-Generator',
	#tag : 'Vulkan'
}

{ #category : 'instance creation' }
VkConstantNamer class >> on: aVkXmlParser [
	^ self new
		  parser: aVkXmlParser;
		  yourself
]

{ #category : 'inspecting' }
VkConstantNamer >> inspectorNames: aBuilder [
	"What each entry of the registry is called once it is bound."

	<inspectorPresentationOrder: 30 title: 'Names'>
	^ PVFactRow
		  tableOf: self nameRows
		  nameColumn: 'Entry'
		  valueColumn: 'Constant'
		  in: aBuilder
]

{ #category : 'private' }
VkConstantNamer >> isTaken: aSelector [
	"A constant of that name would hide what every class understands, or could not be compiled."

	^ (VkFlagConstants class canUnderstand: aSelector asSymbol) or: [
		  (VkValueConstants class canUnderstand: aSelector asSymbol) or: [
			  #( 'nil' 'true' 'false' 'self' 'super' 'thisContext' 'thisProcess' ) includes: aSelector ] ]
]

{ #category : 'private' }
VkConstantNamer >> lastWordOfStem: aStem [
	"Count for VkSampleCount and Access for VkAccess2."

	^ (aStem copyFrom: (aStem findLast: [ :each | each isUppercase ]) to: aStem size) reject: [ :each | each isDigit ]
]

{ #category : 'inspecting' }
VkConstantNamer >> nameRows [
	"One row an entry, by name, for every enum the parser read, with the constant it becomes.
	 Asks the rule, so the tab cannot say something a generation would not write."

	| rows |
	rows := parser enums associations flatCollect: [ :enum |
		        enum value ownNames asArray collect: [ :each |
			        PVFactRow name: each value: (self selectorFor: each in: enum key) ] ].
	^ rows asArray sorted: [ :a :b | a name <= b name ]
]

{ #category : 'accessing' }
VkConstantNamer >> parser: aVkXmlParser [
	parser := aVkXmlParser
]

{ #category : 'naming' }
VkConstantNamer >> selectorFor: anEntryName in: anEnumName [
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

{ #category : 'private' }
VkConstantNamer >> stemOf: anEnumName [
	"What the entries of an enum repeat of its name: VkAccess2 for VkAccessFlagBits2 and
	 VkColorSpace for VkColorSpaceKHR."

	^ (self withoutVendorTag: anEnumName) copyReplaceAll: 'FlagBits' with: ''
]

{ #category : 'private' }
VkConstantNamer >> vendorTagOf: aName [
	"The vendor tag aName ends with, or an empty string."

	^ parser vendorTags detect: [ :each | aName endsWith: each ] ifNone: [ '' ]
]

{ #category : 'private' }
VkConstantNamer >> withoutVendorTag: aName [
	^ aName allButLast: (self vendorTagOf: aName) size
]

{ #category : 'private' }
VkConstantNamer >> wordFor: aRegistryWord [
	"A vendor tag stays in capitals. A word that begins with a digit is kept as the registry
	 writes it, 2D or 4X4, unless a whole word follows the number: 16BIT is 16Bit."

	| start |
	(parser vendorTags includes: aRegistryWord) ifTrue: [ ^ aRegistryWord ].
	start := aRegistryWord findFirst: [ :each | each isLetter ].
	start = 1 ifTrue: [ ^ aRegistryWord asLowercase capitalized ].
	(start > 0 and: [ start < aRegistryWord size and: [ (aRegistryWord at: start + 1) isLetter ] ]) ifFalse: [ ^ aRegistryWord ].
	^ (aRegistryWord first: start) , (aRegistryWord allButFirst: start) asLowercase
]

{ #category : 'private' }
VkConstantNamer >> wordsOf: anEntryName after: aStem [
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
