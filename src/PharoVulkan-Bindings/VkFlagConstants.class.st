"
Abstract home of the bitmask constant classes, one constant a bit.

The constants of a subclass are written by VkBindingGenerator from vk.xml, all the bits of the enum, in the protocol constantProtocol names. nameForFlags: decodes a flags word into the names of its bits, which namedBits derives from those constants, and surfaces anything left over as raw hex. A mask of several bits this project makes goes in another protocol and is no bit.
"
Class {
	#name : 'VkFlagConstants',
	#superclass : 'Object',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'reflecting' }
VkFlagConstants class >> constantProtocol [
	"The protocol of the constants VkBindingGenerator writes. A mask of several bits this project
	 makes is in another one."

	^ VkValueConstants constantProtocol
]

{ #category : 'reflecting' }
VkFlagConstants class >> constantSelectors [
	"Selected by protocol, for the same reason as in VkValueConstants."

	^ (self class selectorsInProtocol: self constantProtocol) sorted asArray
]

{ #category : 'decoding' }
VkFlagConstants class >> nameForFlags: flags [
	"Joins the names of the bits this class declares; a bit no constant here carries is
	 shown as its raw hex rather than silently dropped, so a view can never hide a
	 property the driver reported. A word of no bits decodes through nameForNoBits, because
	 some enumerations name that word and most do not."

	| remainder names |
	flags = 0 ifTrue: [ ^ self nameForNoBits ].
	names := OrderedCollection new.
	remainder := flags.
	self namedBits do: [ :each |
		(flags bitAnd: each key) = each key ifTrue: [
			names add: each value.
			remainder := remainder bitAnd: each key bitInvert ] ].
	remainder ~= 0 ifTrue: [
		names add: (remainder printPaddedWith: $0 to: 1 base: 16) , 'h' ].
	^ String streamContents: [ :s |
		  names do: [ :n | s nextPutAll: n ] separatedBy: [ s nextPutAll: '|' ] ]
]

{ #category : 'decoding' }
VkFlagConstants class >> nameForNoBits [
	"What a flags word of no bits decodes to. Most flag enumerations carry no name for it, so
	 the answer is nothing at all; one that does name the empty word — a cull mode of none, for
	 instance — overrides this rather than the decoder, so the rule for a word carrying bits
	 stays in one place."

	^ ''
]

{ #category : 'decoding' }
VkFlagConstants class >> namedBits [
	"Value -> name for every single bit this class has a constant for, lowest bit first, asked of
	 the system so that it cannot drift from the constants. A constant of several bits, or of
	 none, is no bit and is left out. The name is the selector without Bit."

	| names |
	names := self constantSelectors
		         collect: [ :each | (self perform: each) -> (each copyReplaceAll: 'Bit' with: '') capitalized ]
		         thenSelect: [ :each | each key isPowerOfTwo ].
	^ (names asSortedCollection: [ :a :b | a key < b key ]) asArray
]
