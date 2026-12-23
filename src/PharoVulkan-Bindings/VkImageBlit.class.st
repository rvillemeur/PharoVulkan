"
One region of vkCmdBlitImage: the subresource read and the box it is read from, the subresource written and the box it is scaled into. A mip chain is built with one blit per level, each reading the level above at its full extent and writing this level at half of it. It nests its subresources and offsets by value. No field is fixed by the type, because the structure carries no chain header.

Layout: Each corner pair is an array of two VkOffset3D, as Vulkan declares it. Sixteen bytes of subresource and twenty-four of offsets per side make eighty. srcOffsetFirst, srcOffsetSecond, dstOffsetFirst and dstOffsetSecond answer one corner, as a view on this store.
"
Class {
	#name : 'VkImageBlit',
	#superclass : 'VkStructure',
	#classVars : [
		'OFFSET_DSTOFFSETS',
		'OFFSET_DSTSUBRESOURCE',
		'OFFSET_SRCOFFSETS',
		'OFFSET_SRCSUBRESOURCE'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'generated' }
VkImageBlit class >> fieldsDesc [
	^ #(
		VkImageSubresourceLayers srcSubresource;
		VkOffset3D_2 srcOffsets;
		VkImageSubresourceLayers dstSubresource;
		VkOffset3D_2 dstOffsets )
]

{ #category : 'accessing' }
VkImageBlit >> dstOffsetFirst [
	^ self dstOffsets first
]

{ #category : 'accessing' }
VkImageBlit >> dstOffsetSecond [
	^ self dstOffsets second
]

{ #category : 'generated' }
VkImageBlit >> dstOffsets [
	"One view an element, on my own store."

	^ (1 to: 2) collect: [ :index |
		  VkOffset3D fromHandle: (handle
			   referenceStructAt: OFFSET_DSTOFFSETS + (index - 1 * VkOffset3D byteSize)
			   length: VkOffset3D byteSize) ]
]

{ #category : 'accessing - structure variables' }
VkImageBlit >> dstOffsets: anObject [
	"This method was automatically generated"
	handle replaceFrom: OFFSET_DSTOFFSETS to: OFFSET_DSTOFFSETS + 23 with: anObject getHandle startingAt: 1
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

{ #category : 'accessing' }
VkImageBlit >> srcOffsetFirst [
	^ self srcOffsets first
]

{ #category : 'accessing' }
VkImageBlit >> srcOffsetSecond [
	^ self srcOffsets second
]

{ #category : 'generated' }
VkImageBlit >> srcOffsets [
	"One view an element, on my own store."

	^ (1 to: 2) collect: [ :index |
		  VkOffset3D fromHandle: (handle
			   referenceStructAt: OFFSET_SRCOFFSETS + (index - 1 * VkOffset3D byteSize)
			   length: VkOffset3D byteSize) ]
]

{ #category : 'accessing - structure variables' }
VkImageBlit >> srcOffsets: anObject [
	"This method was automatically generated"
	handle replaceFrom: OFFSET_SRCOFFSETS to: OFFSET_SRCOFFSETS + 23 with: anObject getHandle startingAt: 1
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
