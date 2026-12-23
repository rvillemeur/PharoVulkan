"
VkFormatProperties: what one device can do with one format, in three feature words — as a linearly tiled image, as an optimally tiled image and as a buffer. Three four-byte fields, so the structure is twelve bytes, and VkFormatFeature names the bits.

The driver writes it and nothing here does, so there is no structure type to stamp. A scene asks for it through Vk class >> getPhysicalDeviceFormatProperties:format:formatProperties: before it picks a depth format: the specification guarantees VK_FORMAT_D16_UNORM as a depth-stencil attachment and promises VK_FORMAT_D32_SFLOAT only together with VK_FORMAT_X8_D24_UNORM_PACK32, so the preferred format has to be asked for rather than assumed.

Layout: What a device can do with one format, in three feature words: as a linearly tiled image, as an optimally tiled image, and as a buffer. The driver writes this structure and nothing here writes it, so there is no structure type to stamp.
"
Class {
	#name : 'VkFormatProperties',
	#superclass : 'VkStructure',
	#classVars : [
		'OFFSET_BUFFERFEATURES',
		'OFFSET_LINEARTILINGFEATURES',
		'OFFSET_OPTIMALTILINGFEATURES'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'generated' }
VkFormatProperties class >> fieldsDesc [
	^ #(
		uint32 linearTilingFeatures;
		uint32 optimalTilingFeatures;
		uint32 bufferFeatures )
]

{ #category : 'accessing - structure variables' }
VkFormatProperties >> bufferFeatures [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_BUFFERFEATURES
]

{ #category : 'accessing - structure variables' }
VkFormatProperties >> bufferFeatures: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_BUFFERFEATURES put: anObject
]

{ #category : 'accessing - structure variables' }
VkFormatProperties >> linearTilingFeatures [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_LINEARTILINGFEATURES
]

{ #category : 'accessing - structure variables' }
VkFormatProperties >> linearTilingFeatures: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_LINEARTILINGFEATURES put: anObject
]

{ #category : 'accessing - structure variables' }
VkFormatProperties >> optimalTilingFeatures [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_OPTIMALTILINGFEATURES
]

{ #category : 'accessing - structure variables' }
VkFormatProperties >> optimalTilingFeatures: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_OPTIMALTILINGFEATURES put: anObject
]
