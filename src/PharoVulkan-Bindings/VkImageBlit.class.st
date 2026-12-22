"
One region of vkCmdBlitImage: the subresource read and the box it is read from, the subresource written and the box it is scaled into. A mip chain is built with one blit per level, each reading the level above at its full extent and writing this level at half of it. It nests its subresources and offsets by value. No field is fixed by the type, because the structure carries no chain header.
"
Class {
	#name : 'VkImageBlit',
	#superclass : 'VkStructure',
	#classVars : [
		'OFFSET_DSTOFFSETFIRST',
		'OFFSET_DSTOFFSETSECOND',
		'OFFSET_DSTSUBRESOURCE',
		'OFFSET_SRCOFFSETFIRST',
		'OFFSET_SRCOFFSETSECOND',
		'OFFSET_SRCSUBRESOURCE'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'field definition' }
VkImageBlit class >> fieldsDesc [
	"VkImageBlit, one region of vkCmdBlitImage. Vulkan declares each corner pair as an array of
	 two VkOffset3D; an array of two structures has the layout of two structures declared one
	 after the other, so the pair is written as a first and a second offset, which uFFI places
	 without an array type. Sixteen bytes of subresource and twenty-four of offsets per side make
	 eighty."

	^ #(
		VkImageSubresourceLayers srcSubresource;
		VkOffset3D srcOffsetFirst;
		VkOffset3D srcOffsetSecond;
		VkImageSubresourceLayers dstSubresource;
		VkOffset3D dstOffsetFirst;
		VkOffset3D dstOffsetSecond
	)
]

{ #category : 'accessing - structure variables' }
VkImageBlit >> dstOffsetFirst [
	"This method was automatically generated"
	^ VkOffset3D fromHandle: (handle referenceStructAt: OFFSET_DSTOFFSETFIRST length: VkOffset3D byteSize)
]

{ #category : 'accessing - structure variables' }
VkImageBlit >> dstOffsetFirst: anObject [
	"This method was automatically generated"
	handle structAt: OFFSET_DSTOFFSETFIRST put: anObject getHandle length: VkOffset3D byteSize
]

{ #category : 'accessing - structure variables' }
VkImageBlit >> dstOffsetSecond [
	"This method was automatically generated"
	^ VkOffset3D fromHandle: (handle referenceStructAt: OFFSET_DSTOFFSETSECOND length: VkOffset3D byteSize)
]

{ #category : 'accessing - structure variables' }
VkImageBlit >> dstOffsetSecond: anObject [
	"This method was automatically generated"
	handle structAt: OFFSET_DSTOFFSETSECOND put: anObject getHandle length: VkOffset3D byteSize
]

{ #category : 'accessing - structure variables' }
VkImageBlit >> dstSubresource [
	"This method was automatically generated"
	^ VkImageSubresourceLayers fromHandle: (handle referenceStructAt: OFFSET_DSTSUBRESOURCE length: VkImageSubresourceLayers byteSize)
]

{ #category : 'accessing - structure variables' }
VkImageBlit >> dstSubresource: anObject [
	"This method was automatically generated"
	handle structAt: OFFSET_DSTSUBRESOURCE put: anObject getHandle length: VkImageSubresourceLayers byteSize
]

{ #category : 'accessing - structure variables' }
VkImageBlit >> srcOffsetFirst [
	"This method was automatically generated"
	^ VkOffset3D fromHandle: (handle referenceStructAt: OFFSET_SRCOFFSETFIRST length: VkOffset3D byteSize)
]

{ #category : 'accessing - structure variables' }
VkImageBlit >> srcOffsetFirst: anObject [
	"This method was automatically generated"
	handle structAt: OFFSET_SRCOFFSETFIRST put: anObject getHandle length: VkOffset3D byteSize
]

{ #category : 'accessing - structure variables' }
VkImageBlit >> srcOffsetSecond [
	"This method was automatically generated"
	^ VkOffset3D fromHandle: (handle referenceStructAt: OFFSET_SRCOFFSETSECOND length: VkOffset3D byteSize)
]

{ #category : 'accessing - structure variables' }
VkImageBlit >> srcOffsetSecond: anObject [
	"This method was automatically generated"
	handle structAt: OFFSET_SRCOFFSETSECOND put: anObject getHandle length: VkOffset3D byteSize
]

{ #category : 'accessing - structure variables' }
VkImageBlit >> srcSubresource [
	"This method was automatically generated"
	^ VkImageSubresourceLayers fromHandle: (handle referenceStructAt: OFFSET_SRCSUBRESOURCE length: VkImageSubresourceLayers byteSize)
]

{ #category : 'accessing - structure variables' }
VkImageBlit >> srcSubresource: anObject [
	"This method was automatically generated"
	handle structAt: OFFSET_SRCSUBRESOURCE put: anObject getHandle length: VkImageSubresourceLayers byteSize
]
