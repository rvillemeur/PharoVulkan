"
Abstract home of the enumeration constant classes, whose values are whole numbers rather than bits: one constant is the whole answer, so a value maps to at most one name.

The constants of a subclass are written by VkBindingGenerator from vk.xml, all the values of the enum, in the protocol constantProtocol names. Subclasses inherit the reverse lookup, nameForValue:, which derives its answer by reflection rather than from a second table that could drift, and labelForValue:, which a view sends because it shows the number of a value no constant names. A constant this project makes goes in another protocol and names no value.

The bitmask constants are a different shape and live under VkFlagConstants, where a value decodes to several names joined together.
"
Class {
	#name : 'VkValueConstants',
	#superclass : 'Object',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'reflecting' }
VkValueConstants class >> constantProtocol [
	"The protocol of everything VkBindingGenerator writes, spelled here and nowhere else: the
	 bitmasks, the result codes and the generator itself ask for it. The reverse lookup selects
	 on it. A constant this project makes is in another one, so it names no value."

	^ #generated
]

{ #category : 'reflecting' }
VkValueConstants class >> constantSelectors [
	"Selected by protocol rather than by evaluating candidates: performing every unary
	 class-side selector would include this one and recurse until the session dies."

	^ (self class selectorsInProtocol: self constantProtocol) sorted asArray
]

{ #category : 'reflecting' }
VkValueConstants class >> labelForValue: anInteger [
	"What a view shows for that value: the name of its constant, or the number when none carries
	 it."

	^ ((self nameForValue: anInteger) ifNil: [ anInteger ]) asString
]

{ #category : 'reflecting' }
VkValueConstants class >> nameForValue: anInteger [
	"Answers nil for a value no constant carries, so callers can show the raw number. The
	 selectors are not sorted first: a value has one name, and an enum may hold a thousand."

	^ (self class selectorsInProtocol: self constantProtocol)
		  detect: [ :each | (self perform: each) = anInteger ]
		  ifNone: [ nil ]
]
