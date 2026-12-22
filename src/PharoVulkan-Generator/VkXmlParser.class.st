"
Parses vk.xml (Khronos Vulkan API registry) and produces structured descriptor objects.
No Pharo class generation happens here — output is plain descriptor objects.
Key methods: parseFile: aFilePath, types, commands, enums.
"
Class {
	#name : 'VkXmlParser',
	#superclass : 'Object',
	#instVars : [
		'xml',
		'types',
		'commands',
		'enums'
	],
	#category : 'PharoVulkan-Generator-Vulkan',
	#package : 'PharoVulkan-Generator',
	#tag : 'Vulkan'
}

{ #category : 'parsing' }
VkXmlParser >> commandFrom: cmdEl [
	"The command a <command> element declares, or nil when it declares none: an alias carries
	 no <proto>."

	| desc |
	desc := VkCommandDescriptor new.
	cmdEl children detect: [ :c | c tag = 'proto' ] ifFound: [ :proto |
		proto children detect: [ :c | c tag = 'type' ] ifFound: [ :type | desc returnType: type text asString ].
		proto children detect: [ :c | c tag = 'name' ] ifFound: [ :name | desc name: name text asString ].
		desc params: (self parseParamsFrom: cmdEl) ].
	^ desc name ifNotNil: [ desc ]
]

{ #category : 'accessing' }
VkXmlParser >> commands [ ^ commands
]

{ #category : 'parsing' }
VkXmlParser >> complementOf: text [
	"(~nU) is the complement of n as an unsigned 32-bit integer, (~nULL) as a 64-bit one."

	| literal width |
	literal := text copyFrom: 3 to: text size - 1.
	width := (literal endsWith: 'ULL') ifTrue: [ 64 ] ifFalse: [ 32 ].
	^ (1 bitShift: width) - 1 - (literal select: [ :each | each isDigit ]) asInteger
]

{ #category : 'accessing' }
VkXmlParser >> enums [    ^ enums
]

{ #category : 'parsing' }
VkXmlParser >> isForVulkan: element [
	"vk.xml also describes Vulkan SC. An element marked with an api list that does not name
	 vulkan belongs to that other API; the list is split, because vulkansc contains vulkan."

	^ (element at: 'api') isNil or: [ ((element at: 'api') substrings: ',') includes: 'vulkan' ]
]

{ #category : 'parsing' }
VkXmlParser >> nameOfType: node [
	"A type is named by its name attribute or, for most of them, by a child <name> element."

	^ (node at: 'name') ifNil: [ (node firstChildNamed: 'name') ifNotNil: [ :element | element text trimBoth ] ]
]

{ #category : 'parsing' }
VkXmlParser >> parseCommands [
	| cmdsEl |
	cmdsEl := xml children detect: [ :c | c tag = 'commands' ] ifNone: [ ^ self ].
	cmdsEl children do: [ :cmdEl |
		(cmdEl tag = 'command' and: [ self isForVulkan: cmdEl ]) ifTrue: [
			(self commandFrom: cmdEl) ifNotNil: [ :desc | commands at: desc name put: desc ] ] ]
]

{ #category : 'parsing' }
VkXmlParser >> parseEnums [
	"Iterate top-level <enums> nodes and build VkEnumDescriptor objects."

	(xml childrenNamed: 'enums') do: [ :enumsNode |
		(enumsNode at: 'name') ifNotNil: [ :name |
			| desc |
			desc := VkEnumDescriptor new.
			desc name: name.
			desc type: ((enumsNode at: 'type') ifNil: [ #enum ] ifNotNil: [ :type | type asSymbol ]).
			desc values: Dictionary new.
			(enumsNode childrenNamed: 'enum') do: [ :entry |
				| entryName value |
				entryName := entry at: 'name'.
				value := self valueOfEntry: entry.
				(entryName notNil and: [ value notNil ]) ifTrue: [ desc values at: entryName put: value ] ].
			enums at: name put: desc ] ]
]

{ #category : 'parsing' }
VkXmlParser >> parseFile: aFilePath [
    "Parse vk.xml at aFilePath. Populates types, commands, and enums dictionaries."
    xml := PVXmlParser parseFile: aFilePath.
    types    := Dictionary new.
    commands := Dictionary new.
    enums    := Dictionary new.
    self parseTypes.
    self parseCommands.
    self parseEnums
]

{ #category : 'parsing' }
VkXmlParser >> parseMembersFrom: typeEl [
    | members |
    members := OrderedCollection new.
    typeEl children do: [ :mNode |
        (mNode tag = 'member' and: [ self isForVulkan: mNode ]) ifTrue: [
            | desc raw |
            desc := VkMemberDescriptor new.
            mNode children detect: [ :c | c tag = 'name' ] ifFound: [ :n |
                desc name: n text asString ].
            mNode children detect: [ :c | c tag = 'type' ] ifFound: [ :t |
                desc type: t text asString ].
            raw := mNode text asString.
            desc isPointer: (raw includesSubstring: '*').
            members add: desc ] ].
    ^ members
]

{ #category : 'parsing' }
VkXmlParser >> parseParamsFrom: cmdEl [
    | params |
    params := OrderedCollection new.
    cmdEl children do: [ :pNode |
        (pNode tag = 'param' and: [ self isForVulkan: pNode ]) ifTrue: [
            | desc raw |
            desc := VkMemberDescriptor new.
            pNode children detect: [ :c | c tag = 'name' ] ifFound: [ :n |
                desc name: n text asString ].
            pNode children detect: [ :c | c tag = 'type' ] ifFound: [ :t |
                desc type: t text asString ].
            raw := pNode text asString.
            desc isPointer: (raw includesSubstring: '*').
            params add: desc ] ].
    ^ params
]

{ #category : 'parsing' }
VkXmlParser >> parseTypes [
	"Iterate <types> nodes and build VkTypeDescriptor objects."

	(xml childrenNamed: 'types') do: [ :typesNode |
		((typesNode childrenNamed: 'type') select: [ :each | self isForVulkan: each ]) do: [ :node |
			(self nameOfType: node) ifNotNil: [ :name |
				| desc |
				desc := VkTypeDescriptor new.
				desc name: name.
				desc category: ((node at: 'category') ifNil: [ #basetype ] ifNotNil: [ :category | category asSymbol ]).
				desc requires: (node at: 'requires').
				desc alias: (node at: 'alias').
				desc members: (self parseMembersFrom: node).
				types at: name put: desc ] ] ]
]

{ #category : 'accessing' }
VkXmlParser >> types [    ^ types
]

{ #category : 'parsing' }
VkXmlParser >> valueOfEntry: entry [
	"A bitmask bit is declared by its position, so its value is the bit that position names."

	(entry at: 'bitpos') ifNotNil: [ :position | ^ 1 bitShift: position asInteger ].
	^ (entry at: 'value') ifNotNil: [ :text | self valueOfLiteral: text named: (entry at: 'name') ]
]

{ #category : 'parsing' }
VkXmlParser >> valueOfLiteral: text named: entryName [
	"The registry writes a value as C does: decimal, hexadecimal, a complement of an unsigned
	 zero, or a float. Anything else is refused rather than read as 0, which a generator would
	 write out and a gate would compare against; Pharo's readers stop at the first character
	 they cannot use, so a value is also refused when it does not print back as it was written."

	| refuse decimal |
	refuse := [ ^ self error: 'vk.xml: cannot read the value ' , text , ' of ' , entryName printString ].
	(text beginsWith: '(~') ifTrue: [ ^ self complementOf: text ].
	(text beginsWith: '0x') ifTrue: [ ^ Integer readFrom: (text allButFirst: 2) radix: 16 ].
	('fF' includes: text last) ifTrue: [ ^ (Number readFrom: text allButLast ifFail: refuse) asFloat ].
	decimal := Integer readFrom: text ifFail: refuse.
	decimal printString = text ifFalse: refuse.
	^ decimal
]
