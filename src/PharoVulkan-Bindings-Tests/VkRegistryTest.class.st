"
Holds the hand-written bindings to vk.xml, the Khronos registry the repository carries at its root: every constant equals the value the registry gives its name, every structure declares the registry's members in the registry's order, and every Vk ffiCall names a registry command and passes it as many arguments as the registry declares. A rule maps a constant to its registry name, and the class-side exceptions tables (enumOverrides, registryNameOverrides, classesOutsideTheRegistry, constantsOutsideTheRegistry, fieldOverrides) list only what the rule gets wrong; two more tests fail when an exception names something the bindings do not define or repeats what the rule derives, and the class-side Exceptions tab shows each entry with its status. This is a second test class in PharoVulkan-Bindings-Tests because it reads a file of the checkout through VkRegistryResource and skips without one, while VkBindingsTest stays fast and needs nothing outside the image.
"
Class {
	#name : 'VkRegistryTest',
	#superclass : 'TestCase',
	#instVars : [
		'registry'
	],
	#category : 'PharoVulkan-Bindings-Tests-Tests',
	#package : 'PharoVulkan-Bindings-Tests',
	#tag : 'Tests'
}

{ #category : 'exceptions' }
VkRegistryTest class >> classesOutsideTheRegistry [
	"Class name -> why none of its constants is an enum entry of the registry."

	^ Dictionary newFrom: {
			  (#VkApiVersion
			   -> 'VK_API_VERSION_1_2 and _1_3 are C macros, which the registry declares as defines and not as enum entries').
			  (#VkPipelineCreation
			   -> 'A count of pipelines per call and the -1 the specification asks for as basePipelineIndex: neither is an enum entry') }
]

{ #category : 'rule' }
VkRegistryTest class >> constantClassesOutsideTheConstantsTag [
	"Classes that hold registry constants without being in the Constants tag, because each also
	 holds behaviour: decoding a result, naming a structure type, naming queue capabilities."

	^ { VkStructureType. VkResult. VkQueueFlags }
]

{ #category : 'rule' }
VkRegistryTest class >> constantProtocols [
	"The class-side protocols that hold a constant of a registry enum. Structure types and result
	 codes sit in protocols of their own because their classes hold more than constants."

	^ #( #constants #'structure-types' #'result-codes' #flags )
]

{ #category : 'exceptions' }
VkRegistryTest class >> constantsOutsideTheRegistry [
	"Class name -> selector -> why the constant is not an enum entry of the registry."

	^ Dictionary newFrom: {
			  (#VkColorComponent -> (Dictionary newFrom:
					    { (#allChannels -> 'The four channel bits together, a mask this project names') })).
			  (#VkMemoryProperty -> (Dictionary newFrom: { (#hostVisibleAndCoherent
					     -> 'Two property bits together, a mask this project names') })).
			  (#VkRenderConfig -> (Dictionary newFrom: {
					    (#colorWriteMaskRGBA -> 'The four channel bits together, a mask this project names').
					    (#clearColorBlackOpaque -> 'Four floats, the colour a render clears to').
					    (#swapchainImagesBeyondMinimum -> 'A count this project chooses').
					    (#clipObscuredPixels -> 'A VkBool32, VK_TRUE, which the registry declares as a define') })) }
]

{ #category : 'exceptions' }
VkRegistryTest class >> enumOverrides [
	"Class name -> the enum it holds constants of, where the rule finds no enum. The registry
	 writes the 2 of synchronization2 after FlagBits, and VkQueueFlags is a plural."

	^ Dictionary newFrom: {
			  (#VkAccess2 -> 'VkAccessFlagBits2').
			  (#VkPipelineStage2 -> 'VkPipelineStageFlagBits2').
			  (#VkQueueFlags -> 'VkQueueFlagBits') }
]

{ #category : 'rule' }
VkRegistryTest class >> enumSuffixes [
	"What the rule appends to a class name to find its enum: VkImageType is an enum, VkImageUsage
	 stands for VkImageUsageFlagBits, VkQueueFlag for VkQueueFlagBits, VkPresentMode for
	 VkPresentModeKHR."

	^ #( '' 'FlagBits' 'Bits' 'KHR' 'FlagBitsKHR' )
]

{ #category : 'exceptions' }
VkRegistryTest class >> fieldOverrides [
	"Structure name -> field -> the registry member it is part of, or padding. uFFI declares a
	 fixed array of a structure or of floats as one field per element, and the two padding
	 fields of VkPhysicalDeviceProperties align its limits as the C compiler does."

	^ Dictionary newFrom: {
			  (#VkImageBlit -> (Dictionary newFrom: {
					    (#srcOffsetFirst -> #srcOffsets).
					    (#srcOffsetSecond -> #srcOffsets).
					    (#dstOffsetFirst -> #dstOffsets).
					    (#dstOffsetSecond -> #dstOffsets) })).
			  (#VkQueueFamilyProperties -> (Dictionary newFrom: {
					    (#minImageTransferGranularityWidth -> #minImageTransferGranularity).
					    (#minImageTransferGranularityHeight -> #minImageTransferGranularity).
					    (#minImageTransferGranularityDepth -> #minImageTransferGranularity) })).
			  (#VkPipelineColorBlendStateCreateInfo -> (Dictionary newFrom: {
					    (#blendConstantRed -> #blendConstants).
					    (#blendConstantGreen -> #blendConstants).
					    (#blendConstantBlue -> #blendConstants).
					    (#blendConstantAlpha -> #blendConstants) })).
			  (#VkPhysicalDeviceProperties -> (Dictionary newFrom: {
					    (#limitsAlignmentPad -> self padding).
					    (#tailAlignmentPad -> self padding) })) }
]

{ #category : 'inspecting' }
VkRegistryTest class >> inspectorExceptions: aBuilder [
	"The exceptions tables, judged by the predicates the stale tests ask, on a registry read
	 for this view alone so that opening it never disturbs a test run's resource."

	<inspectorPresentationOrder: 40 title: 'Exceptions'>
	^ PVFactRow
		  tableOf: (self new
				   registry: (VkRegistryResource new
						    setUp;
						    yourself);
				   exceptionRows)
		  nameColumn: 'Exception'
		  valueColumn: 'Target or reason, and its status'
		  in: aBuilder
]

{ #category : 'rule' }
VkRegistryTest class >> namePrefix [
	^ 'vk'
]

{ #category : 'exceptions' }
VkRegistryTest class >> padding [
	"What a field override maps a field to when the field is alignment padding the registry
	 does not declare."

	^ #padding
]

{ #category : 'exceptions' }
VkRegistryTest class >> registryNameOverrides [
	"Class name -> selector -> the registry entry it stands for, where the selector is not that
	 name after the enum prefix: it repeats the prefix (count1Bit), adds a word (perVertex),
	 spans two enums (VkAttachmentOp) or names a policy (formatRenderedIn)."

	^ Dictionary newFrom: {
			  (#VkAttachmentOp -> (Dictionary newFrom: {
					    (#loadClear -> 'VK_ATTACHMENT_LOAD_OP_CLEAR').
					    (#loadDontCare -> 'VK_ATTACHMENT_LOAD_OP_DONT_CARE').
					    (#storeStore -> 'VK_ATTACHMENT_STORE_OP_STORE').
					    (#storeDiscard -> 'VK_ATTACHMENT_STORE_OP_DONT_CARE') })).
			  (#VkImageType -> (Dictionary newFrom:
					    { (#type2D -> 'VK_IMAGE_TYPE_2D') })).
			  (#VkRenderConfig -> (Dictionary newFrom: {
					    (#formatRenderedIn -> 'VK_FORMAT_B8G8R8A8_UNORM').
					    (#subpassContents -> 'VK_SUBPASS_CONTENTS_INLINE') })).
			  (#VkSampleCount -> (Dictionary newFrom:
					    { (#count1Bit -> 'VK_SAMPLE_COUNT_1_BIT') })).
			  (#VkVertexInputRate -> (Dictionary newFrom: {
					    (#perVertex -> 'VK_VERTEX_INPUT_RATE_VERTEX').
					    (#perInstance -> 'VK_VERTEX_INPUT_RATE_INSTANCE') })) }
]

{ #category : 'accessing' }
VkRegistryTest class >> resources [
	^ { VkRegistryResource }
]

{ #category : 'exceptions' }
VkRegistryTest class >> statusLabels [
	^ Dictionary newFrom: {
			  (#needed -> 'still needed').
			  (#derived -> 'the rule derives it, so the entry is stale').
			  (#undefined -> 'names nothing the bindings or vk.xml define') }
]

{ #category : 'rule' }
VkRegistryTest class >> vendorSuffix [
	"The one vendor tag the bindings use. An enum named with it names its entries with it too:
	 VkCompositeAlphaFlagBitsKHR holds VK_COMPOSITE_ALPHA_OPAQUE_BIT_KHR."

	^ 'KHR'
]

{ #category : 'rule' }
VkRegistryTest >> argumentCountIn: aSignature [
	| arguments |
	arguments := aSignature detect: [ :each | each isArray ].
	^ arguments isEmpty
		  ifTrue: [ 0 ]
		  ifFalse: [ (arguments count: [ :each | each = #, ]) + 1 ]
]

{ #category : 'scope' }
VkRegistryTest >> bindingsPackage [
	^ PackageOrganizer default packageNamed: 'PharoVulkan-Bindings'
]

{ #category : 'scope' }
VkRegistryTest >> commandsUnderTheGate [
	^ self bindingsPackage methods select: [ :method |
		  (self ffiCallOf: method) notNil ]
]

{ #category : 'exceptions' }
VkRegistryTest >> constantClassNamed: aName [
	^ self constantClasses detect: [ :each | each name = aName ] ifNone: [ nil ]
]

{ #category : 'scope' }
VkRegistryTest >> constantClasses [
	^ (self bindingsPackage definedClasses select: [ :each |
		   each packageTag name = #Constants ]) asArray
	  , self class constantClassesOutsideTheConstantsTag
]

{ #category : 'scope' }
VkRegistryTest >> constantMethodsOf: aClass [
	"Only the methods this package defines: another project may extend a constant class with a
	 constant of its own, under its own protocol."

	^ aClass class methods select: [ :method |
		  method numArgs = 0 and: [
			  method package = self bindingsPackage and: [
				  self class constantProtocols includes: method protocolName ] ] ]
]

{ #category : 'scope' }
VkRegistryTest >> constantsUnderTheGate [
	^ (self constantClasses reject: [ :each |
		   self class classesOutsideTheRegistry includesKey: each name ])
		  flatCollect: [ :each |
			  (self constantMethodsOf: each) reject: [ :method |
				  self isOutsideTheRegistry: method selector in: each ] ]
]

{ #category : 'exceptions' }
VkRegistryTest >> definesConstant: aSelector in: aClass [
	^ aClass notNil and: [
		  (self constantMethodsOf: aClass) anySatisfy: [ :method | method selector = aSelector ] ]
]

{ #category : 'exceptions' }
VkRegistryTest >> entriesOf: aTable judgedBy: aSelector into: entries [
	aTable keysAndValuesDo: [ :class :targetsByKey |
		targetsByKey keysAndValuesDo: [ :key :target |
			entries add: { aSelector. class. key. target } ] ]
]

{ #category : 'rule' }
VkRegistryTest >> entryNameSqueezedAs: aString [
	"The entry name aString stands for, or nil. A name the registry spells twice is accepted
	 only when both spellings carry one value."

	| names |
	names := registry entryNamesSqueezedAs: (VkRegistryResource squeezed: aString).
	names isEmpty ifTrue: [ ^ nil ].
	^ (names collect: [ :each | registry valuesByName at: each ]) asSet size = 1
		  ifTrue: [ names first ]
		  ifFalse: [ nil ]
]

{ #category : 'rule' }
VkRegistryTest >> enumFor: aClass [
	^ self class enumOverrides
		  at: aClass name
		  ifPresent: [ :name | registry parser enums at: name ifAbsent: [ nil ] ]
		  ifAbsent: [ self ruleEnumFor: aClass ]
]

{ #category : 'exceptions' }
VkRegistryTest >> exceptionEntries [
	"Every entry of the exceptions tables as { status selector. class name. key. target }, the
	 key being nil for an entry about a whole class. The status selector is the predicate that
	 judges the entry, so the stale tests and the class-side view ask the same one."

	| entries |
	entries := OrderedCollection new.
	self class enumOverrides keysAndValuesDo: [ :class :enum |
		entries add: { #statusOfEnumOverride:. class. nil. enum } ].
	self class classesOutsideTheRegistry keysAndValuesDo: [ :class :reason |
		entries add: { #statusOfClassOutside:. class. nil. reason } ].
	self entriesOf: self class registryNameOverrides judgedBy: #statusOfNameOverride: into: entries.
	self entriesOf: self class constantsOutsideTheRegistry judgedBy: #statusOfConstantOutside: into: entries.
	self entriesOf: self class fieldOverrides judgedBy: #statusOfFieldOverride: into: entries.
	^ entries asArray
]

{ #category : 'inspecting' }
VkRegistryTest >> exceptionRows [
	"One row per exception: its subject, then its target or reason and what the stale tests
	 would say of it."

	registry parser ifNil: [
		^ { (PVFactRow
			   name: VkRegistryResource registryFileName
			   value: 'absent: this image has no checkout of the project') } ].
	^ (self exceptionEntries collect: [ :entry |
		   PVFactRow
			   name: (self subjectOf: entry)
			   value: entry fourth asString , ', '
				   , (self class statusLabels at: (self statusOf: entry)) ]) sorted: [ :a :b |
		  a name <= b name ]
]

{ #category : 'faults' }
VkRegistryTest >> faultOfCommand: aMethod [
	| signature name command count |
	signature := self ffiCallOf: aMethod.
	name := self functionNameIn: signature.
	command := registry parser commands
		           at: name
		           ifAbsent: [ ^ aMethod printString , ' calls ' , name , ', which vk.xml does not declare' ].
	count := self argumentCountIn: signature.
	^ count = command params size
		  ifTrue: [ nil ]
		  ifFalse: [
			  aMethod printString , ' passes ' , count printString , ' arguments to ' , name
			  , ', which takes ' , command params size printString ]
]

{ #category : 'faults' }
VkRegistryTest >> faultOfConstant: aMethod [
	| class name expected actual |
	class := aMethod methodClass instanceSide.
	name := self registryNameOf: aMethod selector in: class.
	name ifNil: [ ^ aMethod printString , ' stands for no entry of vk.xml' ].
	expected := registry valuesByName at: name ifAbsent: [ nil ].
	actual := class perform: aMethod selector.
	^ actual = expected
		  ifTrue: [ nil ]
		  ifFalse: [
			  aMethod printString , ' answers ' , actual printString , ' where ' , name
			  , ' is ' , expected printString ]
]

{ #category : 'faults' }
VkRegistryTest >> faultOfStructure: aStructure [
	| type expected actual |
	type := registry parser types
		        at: aStructure name
		        ifAbsent: [ ^ aStructure name , ' is not a type of vk.xml' ].
	expected := (type members collect: [ :each | each name asSymbol ]) asArray.
	actual := self registryMembersOf: aStructure.
	^ actual = expected
		  ifTrue: [ nil ]
		  ifFalse: [
			  aStructure name , ' declares ' , actual printString , ' where vk.xml has '
			  , expected printString ]
]

{ #category : 'scope' }
VkRegistryTest >> ffiCallOf: aMethod [
	"The function signature literal of the ffiCall aMethod makes, or nil when it makes none."

	^ aMethod ast allChildren
		  detect: [ :node |
			  node isMessage and: [
				  (node selector beginsWith: 'ffiCall:') and: [
					  node arguments first isLiteralNode ] ] ]
		  ifFound: [ :node | node arguments first value ]
		  ifNone: [ nil ]
]

{ #category : 'rule' }
VkRegistryTest >> functionNameIn: aSignature [
	"The name is the literal before the argument array, since a return type such as void* may
	 take two literals."

	^ aSignature at: (aSignature findFirst: [ :each | each isArray ]) - 1
]

{ #category : 'scope' }
VkRegistryTest >> isOutsideTheRegistry: aSelector in: aClass [
	^ (self class constantsOutsideTheRegistry at: aClass name ifAbsent: [ Dictionary new ])
		  includesKey: aSelector
]

{ #category : 'rule' }
VkRegistryTest >> nameAfterEnumStem: aSelector in: aClass [
	^ (self enumFor: aClass) ifNotNil: [ :enum |
		  (self entryNameSqueezedAs: (self stemOf: enum name) , aSelector
			   , (self vendorTailOf: enum name for: aSelector)) ifNotNil: [ :name |
			  (enum values includesKey: name) ifTrue: [ name ] ifFalse: [ nil ] ] ]
]

{ #category : 'rule' }
VkRegistryTest >> nameOnItsOwn: aSelector [
	"The selector read as the whole entry name: sharingModeExclusive is VK_SHARING_MODE_EXCLUSIVE
	 and vkSuccess is VK_SUCCESS, whatever class holds them."

	| whole |
	whole := (aSelector asLowercase beginsWith: self class namePrefix)
		         ifTrue: [ aSelector ]
		         ifFalse: [ self class namePrefix , aSelector ].
	^ (self entryNameSqueezedAs: whole) ifNil: [
		  self entryNameSqueezedAs: whole , self class vendorSuffix ]
]

{ #category : 'initialization' }
VkRegistryTest >> registry: aRegistryResource [
	"Lets the class-side view build a gate on a resource of its own, outside a test run."

	registry := aRegistryResource
]

{ #category : 'rule' }
VkRegistryTest >> registryMembersOf: aStructure [
	"The fields of aStructure read as registry members: an override maps a field, padding is
	 dropped, and the fields of one split array collapse into that array."

	| overrides members |
	overrides := self class fieldOverrides at: aStructure name ifAbsent: [ Dictionary new ].
	members := OrderedCollection new.
	aStructure fieldSpec fieldNames do: [ :field |
		| member |
		member := overrides at: field ifAbsent: [ field ].
		(member = self class padding or: [
			 member ~= field and: [ members notEmpty and: [ members last = member ] ] ])
			ifFalse: [ members add: member ] ].
	^ members asArray
]

{ #category : 'rule' }
VkRegistryTest >> registryNameOf: aSelector in: aClass [
	^ (self class registryNameOverrides at: aClass name ifAbsent: [ Dictionary new ])
		  at: aSelector
		  ifAbsent: [ self ruleRegistryNameOf: aSelector in: aClass ]
]

{ #category : 'rule' }
VkRegistryTest >> ruleEnumFor: aClass [
	^ self class enumSuffixes
		  detect: [ :suffix | registry parser enums includesKey: aClass name , suffix ]
		  ifFound: [ :suffix | registry parser enums at: aClass name , suffix ]
		  ifNone: [ nil ]
]

{ #category : 'rule' }
VkRegistryTest >> ruleRegistryNameOf: aSelector in: aClass [
	^ (self nameAfterEnumStem: aSelector in: aClass) ifNil: [ self nameOnItsOwn: aSelector ]
]

{ #category : 'running' }
VkRegistryTest >> setUp [
	super setUp.
	registry := VkRegistryResource current.
	registry parser ifNil: [
		self skip: 'This image has no checkout of the project, so there is no vk.xml to read.' ]
]

{ #category : 'exceptions' }
VkRegistryTest >> statusOf: anEntry [
	"#needed while the rule gets the entry's subject wrong, #derived once it gets it right,
	 #undefined when the entry names a class, selector, field, enum or member nothing defines."

	^ self perform: anEntry first with: anEntry
]

{ #category : 'exceptions' }
VkRegistryTest >> statusOfClassOutside: anEntry [
	| class constants |
	class := self constantClassNamed: anEntry second.
	class ifNil: [ ^ #undefined ].
	constants := self constantMethodsOf: class.
	constants ifEmpty: [ ^ #undefined ].
	^ (constants allSatisfy: [ :method |
		   (self ruleRegistryNameOf: method selector in: class) notNil ])
		  ifTrue: [ #derived ]
		  ifFalse: [ #needed ]
]

{ #category : 'exceptions' }
VkRegistryTest >> statusOfConstantOutside: anEntry [
	| class |
	class := self constantClassNamed: anEntry second.
	(self definesConstant: anEntry third in: class) ifFalse: [ ^ #undefined ].
	^ (self ruleRegistryNameOf: anEntry third in: class)
		  ifNil: [ #needed ]
		  ifNotNil: [ #derived ]
]

{ #category : 'exceptions' }
VkRegistryTest >> statusOfEnumOverride: anEntry [
	| class |
	class := self constantClassNamed: anEntry second.
	(class isNil or: [ (registry parser enums includesKey: anEntry fourth) not ])
		ifTrue: [ ^ #undefined ].
	^ ((self ruleEnumFor: class) ifNotNil: [ :enum | enum name ]) = anEntry fourth
		  ifTrue: [ #derived ]
		  ifFalse: [ #needed ]
]

{ #category : 'exceptions' }
VkRegistryTest >> statusOfFieldOverride: anEntry [
	| structure members |
	structure := self structuresUnderTheGate
		             detect: [ :each | each name = anEntry second ]
		             ifNone: [ ^ #undefined ].
	members := (registry parser types at: anEntry second ifAbsent: [ ^ #undefined ]) members
		           collect: [ :each | each name asSymbol ].
	((structure fieldSpec fieldNames includes: anEntry third) and: [
		 anEntry fourth = self class padding or: [ members includes: anEntry fourth ] ])
		ifFalse: [ ^ #undefined ].
	^ (members includes: anEntry third)
		  ifTrue: [ #derived ]
		  ifFalse: [ #needed ]
]

{ #category : 'exceptions' }
VkRegistryTest >> statusOfNameOverride: anEntry [
	| class |
	class := self constantClassNamed: anEntry second.
	((self definesConstant: anEntry third in: class) and: [
		 registry valuesByName includesKey: anEntry fourth ]) ifFalse: [ ^ #undefined ].
	^ (self ruleRegistryNameOf: anEntry third in: class) = anEntry fourth
		  ifTrue: [ #derived ]
		  ifFalse: [ #needed ]
]

{ #category : 'rule' }
VkRegistryTest >> stemOf: anEnumName [
	"What the entry names of an enum begin with: VkAccessFlagBits2 gives VkAccess2,
	 VkColorSpaceKHR gives VkColorSpace."

	| vendor |
	vendor := self class vendorSuffix.
	^ ((anEnumName endsWith: vendor)
		   ifTrue: [ anEnumName allButLast: vendor size ]
		   ifFalse: [ anEnumName ]) copyReplaceAll: 'FlagBits' with: ''
]

{ #category : 'scope' }
VkRegistryTest >> structuresUnderTheGate [
	^ self bindingsPackage definedClasses select: [ :each |
		  (each inheritsFrom: FFIExternalStructure) and: [
			  each class includesSelector: #fieldsDesc ] ]
]

{ #category : 'exceptions' }
VkRegistryTest >> subjectOf: anEntry [
	^ anEntry third
		  ifNil: [ anEntry second asString ]
		  ifNotNil: [ :key | anEntry second , ' >> ' , key ]
]

{ #category : 'tests' }
VkRegistryTest >> testEveryCommandIsARegistryCommandWithItsArgumentCount [
	| faults |
	faults := OrderedCollection new.
	self commandsUnderTheGate do: [ :method |
		(self faultOfCommand: method) ifNotNil: [ :fault | faults add: fault ] ].
	self
		assert: faults isEmpty
		description: [ 'Commands that disagree with vk.xml: ' , (faults joinUsing: '; ') ]
]

{ #category : 'tests' }
VkRegistryTest >> testEveryConstantEqualsItsRegistryValue [
	| faults |
	faults := OrderedCollection new.
	self constantsUnderTheGate do: [ :method |
		(self faultOfConstant: method) ifNotNil: [ :fault | faults add: fault ] ].
	self
		assert: faults isEmpty
		description: [ 'Constants that disagree with vk.xml: ' , (faults joinUsing: '; ') ]
]

{ #category : 'tests' }
VkRegistryTest >> testEveryExceptionNamesSomethingTheBindingsDefine [
	| stale |
	stale := self exceptionEntries select: [ :entry |
		         (self statusOf: entry) = #undefined ].
	self
		assert: stale isEmpty
		description: [
			'Exceptions naming nothing the bindings or vk.xml define: '
			, ((stale collect: [ :entry | self subjectOf: entry ]) joinUsing: '; ') ]
]

{ #category : 'tests' }
VkRegistryTest >> testEveryStructureHasTheRegistryMembersInTheirOrder [
	| faults |
	faults := OrderedCollection new.
	self structuresUnderTheGate do: [ :structure |
		(self faultOfStructure: structure) ifNotNil: [ :fault | faults add: fault ] ].
	self
		assert: faults isEmpty
		description: [ 'Structures that disagree with vk.xml: ' , (faults joinUsing: '; ') ]
]

{ #category : 'tests' }
VkRegistryTest >> testNoExceptionRepeatsWhatTheRuleDerives [
	| stale |
	stale := self exceptionEntries select: [ :entry |
		         (self statusOf: entry) = #derived ].
	self
		assert: stale isEmpty
		description: [
			'Exceptions the rule no longer needs: '
			, ((stale collect: [ :entry | self subjectOf: entry ]) joinUsing: '; ') ]
]

{ #category : 'tests' }
VkRegistryTest >> testTheExceptionsViewShowsEachEntryWithItsStatus [
	"The class-side Exceptions tab lists one row per entry of the tables, named by its subject,
	 and every row of a green gate says the entry is still needed."

	| rows |
	rows := (self class inspectorExceptions: SpPresenter new) items.
	self assert: rows size equals: self exceptionEntries size.
	self assert: ((rows collect: [ :each | each name ]) includes: 'VkAttachmentOp >> storeDiscard').
	self assert: (rows allSatisfy: [ :each | each value endsWith: 'still needed' ])
]

{ #category : 'rule' }
VkRegistryTest >> vendorTailOf: anEnumName for: aSelector [
	"The vendor tag an entry name ends with, unless the selector already carries it, as
	 VkColorSpace srgbNonlinearKHR does."

	| vendor |
	vendor := self class vendorSuffix.
	^ ((anEnumName endsWith: vendor) and: [
		   (aSelector asLowercase endsWith: vendor asLowercase) not ])
		  ifTrue: [ vendor ]
		  ifFalse: [ '' ]
]
