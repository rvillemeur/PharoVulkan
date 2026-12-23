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
		'enums',
		'aliases',
		'vendorTags'
	],
	#category : 'PharoVulkan-Generator-Vulkan',
	#package : 'PharoVulkan-Generator',
	#tag : 'Vulkan'
}

{ #category : 'parsing' }
VkXmlParser >> addEntry: entry to: anEnumDescriptor extensionNumber: number [
	"An alias is kept aside: the name it stands for may be read later, in another block."

	| entryName |
	(self isForVulkan: entry) ifFalse: [ ^ self ].
	entryName := (entry at: 'name') ifNil: [ ^ self ].
	(entry at: 'alias') ifNotNil: [ :target | ^ aliases add: { anEnumDescriptor. entryName. target } ].
	(self valueOfEntry: entry extensionNumber: number) ifNotNil: [ :value | anEnumDescriptor values at: entryName put: value ]
]

{ #category : 'parsing' }
VkXmlParser >> addRequiredEnumsOf: block extensionNumber: number [
	"An <enum> of a <require> block without extends declares a constant of its own, such as
	 the extension's name; only the ones extending an enum are values of that enum."

	(block childrenNamed: 'require') do: [ :require |
		((require childrenNamed: 'enum') select: [ :entry | (entry at: 'extends') notNil ]) do: [ :entry |
			self addEntry: entry to: (self enumExtendedBy: entry) extensionNumber: number ] ]
]

{ #category : 'parsing' }
VkXmlParser >> apiConstantNamed: aName [
	"The value of a constant of the registry's own block, which array lengths are written with."

	^ (enums at: 'API Constants' ifPresent: [ :constants | constants values at: aName ifAbsent: [ nil ] ] ifAbsent: [ nil ])
		  ifNil: [ self error: 'vk.xml: no constant gives the array length ' , aName ]
]

{ #category : 'parsing' }
VkXmlParser >> arrayLengthOf: node [
	"The number of elements of a fixed array, or nil. A length is a number in the text or an
	 <enum> child naming a constant; the dimensions are multiplied, since C lays them out in one
	 run."

	| lengths |
	lengths := ((node text asString substrings: '[]') select: [ :each | each isAllDigits ])
		           collect: [ :each | each asInteger ].
	lengths := lengths , ((node childrenNamed: 'enum') collect: [ :each |
			            self apiConstantNamed: each text asString trimBoth ]).
	^ lengths ifNotEmpty: [ lengths inject: 1 into: [ :product :each | product * each ] ] ifEmpty: [ nil ]
]

{ #category : 'parsing' }
VkXmlParser >> bitWidthOf: node [
	"The width C writes after a colon, or nil when the member is no bitfield."

	| text |
	text := node text asString.
	^ (text includes: $:) ifTrue: [ (text copyAfter: $:) trimBoth asInteger ]
]

{ #category : 'parsing' }
VkXmlParser >> commandFrom: cmdEl [
	"The command a <command> element declares, or nil when it declares none: an alias carries
	 no <proto>."

	| desc |
	desc := VkCommandDescriptor new.
	(cmdEl firstChildNamed: 'proto') ifNotNil: [ :proto |
		desc returnType: (self textOfChildNamed: 'type' in: proto).
		desc name: (self textOfChildNamed: 'name' in: proto).
		desc params: (self declarationsNamed: 'param' in: cmdEl) ].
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

{ #category : 'parsing' }
VkXmlParser >> declarationFrom: node [
	| desc |
	desc := VkMemberDescriptor new.
	desc name: (self textOfChildNamed: 'name' in: node).
	desc type: (self textOfChildNamed: 'type' in: node).
	desc pointerDepth: (node text asString occurrencesOf: $*).
	desc arrayLength: (self arrayLengthOf: node).
	desc bitWidth: (self bitWidthOf: node).
	desc requiredValue: (node at: 'values').
	desc isOptional: ((node at: 'optional') notNil and: [ (node at: 'optional') beginsWith: 'true' ]).
	^ desc
]

{ #category : 'parsing' }
VkXmlParser >> declarationsNamed: aTag in: element [
	"The members of a <type> or the parameters of a <command>: vk.xml writes both alike."

	^ ((element childrenNamed: aTag) select: [ :node | self isForVulkan: node ]) collect: [ :node |
		  self declarationFrom: node ]
]

{ #category : 'parsing' }
VkXmlParser >> enumExtendedBy: entry [
	^ enums
		  at: (entry at: 'extends')
		  ifAbsent: [ self error: 'vk.xml: ' , (entry at: 'name') printString , ' extends ' , (entry at: 'extends') , ', which no <enums> block declares' ]
]

{ #category : 'parsing' }
VkXmlParser >> enumFrom: enumsNode [
	"The enum an <enums> block declares, with the values of the block itself, or nil when the
	 block has no name."

	^ (enumsNode at: 'name') ifNotNil: [ :name |
		  | desc |
		  desc := VkEnumDescriptor new.
		  desc name: name.
		  desc type: ((enumsNode at: 'type') ifNil: [ #enum ] ifNotNil: [ :type | type asSymbol ]).
		  desc values: Dictionary new.
		  (enumsNode childrenNamed: 'enum') do: [ :entry |
			  self addEntry: entry to: desc extensionNumber: nil ].
		  desc ]
]

{ #category : 'accessing' }
VkXmlParser >> enums [    ^ enums
]

{ #category : 'parsing' }
VkXmlParser >> extensionValueAt: offset in: extensionNumber negated: isNegated [
	"The registry's rule for an extension value: a base, then one block of values per
	 extension, numbered from 1, then the offset within the block."

	| value |
	value := self extensionValueBase + (extensionNumber - 1 * self extensionValueBlockSize) + offset.
	^ isNegated
		  ifTrue: [ value negated ]
		  ifFalse: [ value ]
]

{ #category : 'constants' }
VkXmlParser >> extensionValueBase [
	"VK_EXT_BASE in the registry's generator scripts: the first value an extension may use."

	^ 1000000000
]

{ #category : 'constants' }
VkXmlParser >> extensionValueBlockSize [
	"VK_EXT_BLOCK_SIZE in the registry's generator scripts: how many values each extension owns."

	^ 1000
]

{ #category : 'parsing' }
VkXmlParser >> isForVulkan: element [
	"vk.xml also describes Vulkan SC. An element marked with an api list that does not name
	 vulkan belongs to that other API; the list is split, because vulkansc contains vulkan."

	^ (element at: 'api') isNil or: [ ((element at: 'api') substrings: ',') includes: 'vulkan' ]
]

{ #category : 'parsing' }
VkXmlParser >> isSupportedByVulkan: extension [
	"An extension lists the APIs it supports, or says disabled; the list is split, because
	 vulkansc contains vulkan."

	^ (((extension at: 'supported') ifNil: [ '' ]) substrings: ',') includes: 'vulkan'
]

{ #category : 'parsing' }
VkXmlParser >> nameOfType: node [
	"A type is named by its name attribute or by a child <name> element, which a function pointer
	 holds in a <proto>."

	| holder |
	(node at: 'name') ifNotNil: [ :name | ^ name ].
	holder := (node firstChildNamed: 'proto') ifNil: [ node ].
	^ (holder firstChildNamed: 'name') ifNotNil: [ :element | element text trimBoth ]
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
	"Build a VkEnumDescriptor for every top-level <enums> block, then add the values the
	 features and extensions extend them with, then give every alias the value it names."

	(xml childrenNamed: 'enums') do: [ :enumsNode |
		(self enumFrom: enumsNode) ifNotNil: [ :desc | enums at: desc name put: desc ] ].
	self parseRequiredEnums.
	self resolveAliases
]

{ #category : 'parsing' }
VkXmlParser >> parseFile: aFilePath [
	"Parse vk.xml at aFilePath. Populates types, commands, and enums dictionaries. The enums come
	 first, because the length of an array member may be one of their constants."

	xml := PVXmlParser parseFile: aFilePath.
	types := Dictionary new.
	commands := Dictionary new.
	enums := Dictionary new.
	aliases := OrderedCollection new.
	self parseVendorTags.
	self parseEnums.
	self parseTypes.
	self parseCommands
]

{ #category : 'parsing' }
VkXmlParser >> parseRequiredEnums [
	"Vulkan 1.1 and later, and every extension, add values to an enum from a <require> block.
	 Only what a Vulkan header declares is read: a Vulkan SC feature, an extension Vulkan SC
	 alone supports and a disabled extension are skipped."

	((xml childrenNamed: 'feature') select: [ :feature | self isForVulkan: feature ]) do: [ :feature |
		self addRequiredEnumsOf: feature extensionNumber: nil ].
	(xml childrenNamed: 'extensions') do: [ :block |
		((block childrenNamed: 'extension') select: [ :extension | self isSupportedByVulkan: extension ]) do: [ :extension |
			self addRequiredEnumsOf: extension extensionNumber: (extension at: 'number') asInteger ] ]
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
				desc baseType: (self textOfChildNamed: 'type' in: node).
				desc members: (self declarationsNamed: 'member' in: node).
				types at: name put: desc ] ] ]
]

{ #category : 'parsing' }
VkXmlParser >> parseVendorTags [
	vendorTags := (xml childrenNamed: 'tags') flatCollect: [ :block |
		              (block childrenNamed: 'tag') collect: [ :tag | tag at: 'name' ] ]
]

{ #category : 'parsing' }
VkXmlParser >> resolveAlias: anAlias [
	"Give the alias { enum descriptor. alias name. target name } the value of its target, and
	 answer whether the target had one yet."

	| values |
	values := anAlias first values.
	values at: anAlias third ifPresent: [ :value |
		values at: anAlias second put: value.
		anAlias first aliasNames add: anAlias second.
		^ true ].
	^ false
]

{ #category : 'parsing' }
VkXmlParser >> resolveAliases [
	"An alias may stand for another alias, so the pending ones are resolved round after round;
	 a round that resolves none leaves an alias naming nothing, which is refused."

	| pending |
	pending := aliases.
	[ pending isEmpty ] whileFalse: [
		| unresolved |
		unresolved := OrderedCollection new.
		pending do: [ :alias |
			(self resolveAlias: alias) ifFalse: [ unresolved add: alias ] ].
		unresolved size = pending size ifTrue: [
			self error: 'vk.xml: the alias ' , unresolved first second printString , ' names '
				, unresolved first third printString , ', which has no value' ].
		pending := unresolved ]
]

{ #category : 'parsing' }
VkXmlParser >> textOfChildNamed: aTag in: element [
	"The text of the first child of element with that tag, or nil when it has none."

	^ (element firstChildNamed: aTag) ifNotNil: [ :child | child text asString ]
]

{ #category : 'accessing' }
VkXmlParser >> types [    ^ types
]

{ #category : 'parsing' }
VkXmlParser >> valueOfEntry: entry extensionNumber: number [
	"A bitmask bit is declared by its position, so its value is the bit that position names. An
	 offset is counted in the range of an extension: its own, or the one extnumber names."

	(entry at: 'offset') ifNotNil: [ :offset |
		^ self
			  extensionValueAt: offset asInteger
			  in: ((entry at: 'extnumber') ifNil: [ number ] ifNotNil: [ :extnumber | extnumber asInteger ])
			  negated: (entry at: 'dir') = '-' ].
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

{ #category : 'accessing' }
VkXmlParser >> vendorTags [
	"The tags the registry gives the authors of extensions, KHR among them, in its order."

	^ vendorTags
]
