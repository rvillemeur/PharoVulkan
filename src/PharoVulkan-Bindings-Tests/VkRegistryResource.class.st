"
The Khronos registry the repository carries at its root, vk.xml, parsed once for a run of VkRegistryTest. The file belongs to the checkout and not to the image, so it is found through the Iceberg repository named by repositoryName; an image that loaded the packages from Metacello has no checkout, and then parser answers nil and the gate skips. parser is the VkXmlParser that read the file; valuesByName maps every entry name of every enum to its value, which is what a constant is compared with; namesBySqueezedName maps a name written without underscores and in lower case to the entry names written so, which is how a selector is matched to the name it stands for.
"
Class {
	#name : 'VkRegistryResource',
	#superclass : 'TestResource',
	#instVars : [
		'parser',
		'valuesByName',
		'namesBySqueezedName'
	],
	#category : 'PharoVulkan-Bindings-Tests-Fixtures',
	#package : 'PharoVulkan-Bindings-Tests',
	#tag : 'Fixtures'
}

{ #category : 'constants' }
VkRegistryResource class >> registryFileName [
	^ 'vk.xml'
]

{ #category : 'constants' }
VkRegistryResource class >> repositoryName [
	^ 'PharoVulkan'
]

{ #category : 'comparing' }
VkRegistryResource class >> squeezed: aString [
	"An entry name or a selector without underscores and in lower case, the form in which
	 VK_IMAGE_USAGE_TRANSFER_DST_BIT and transferDstBit can be compared."

	^ (aString reject: [ :each | each = $_ ]) asLowercase
]

{ #category : 'accessing' }
VkRegistryResource >> entryNamesSqueezedAs: aString [
	"The registry spells a few names twice, once with an underscore more, as aliases of one
	 value: VK_COLORSPACE_SRGB_NONLINEAR_KHR beside VK_COLOR_SPACE_SRGB_NONLINEAR_KHR."

	^ namesBySqueezedName at: aString ifAbsent: [ #(  ) ]
]

{ #category : 'private' }
VkRegistryResource >> indexEntries [
	valuesByName := Dictionary new.
	parser enums do: [ :enum | valuesByName addAll: enum values ].
	namesBySqueezedName := Dictionary new.
	valuesByName keysDo: [ :entryName |
		(namesBySqueezedName
			 at: (self class squeezed: entryName)
			 ifAbsentPut: [ SortedCollection new ]) add: entryName ]
]

{ #category : 'accessing' }
VkRegistryResource >> parser [
	^ parser
]

{ #category : 'private' }
VkRegistryResource >> registryFile [
	"Answer vk.xml at the root of the checkout, or nil when this image has no checkout of the
	 project or the checkout has no registry."

	| repository file |
	repository := IceRepository registry
		              detect: [ :each | each name = self class repositoryName ]
		              ifNone: [ ^ nil ].
	file := repository location / self class registryFileName.
	^ file exists ifTrue: [ file ] ifFalse: [ nil ]
]

{ #category : 'running' }
VkRegistryResource >> setUp [
	super setUp.
	self registryFile ifNotNil: [ :file |
		parser := VkXmlParser new
			          parseFile: file;
			          yourself.
		self indexEntries ]
]

{ #category : 'accessing' }
VkRegistryResource >> valuesByName [
	^ valuesByName
]
