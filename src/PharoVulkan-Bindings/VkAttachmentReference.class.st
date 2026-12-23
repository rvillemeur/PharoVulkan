"
Which attachment of a render pass a subpass reads, and the layout it reads it in. Carries no chain header and so has no initializer: a reference is read in place, and it is pointed at from a subpass description, whose getter would otherwise write through the pointer. VkRenderPass class >> colorAttachmentReference is its one writer.

Layout: Which attachment of the pass a subpass reads, and the layout it reads it in.
"
Class {
	#name : 'VkAttachmentReference',
	#superclass : 'VkStructure',
	#classVars : [
		'OFFSET_ATTACHMENT',
		'OFFSET_LAYOUT'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'generated' }
VkAttachmentReference class >> fieldsDesc [
	^ #(
		uint32 attachment;
		int32 layout )
]

{ #category : 'accessing - structure variables' }
VkAttachmentReference >> attachment [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_ATTACHMENT
]

{ #category : 'accessing - structure variables' }
VkAttachmentReference >> attachment: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_ATTACHMENT put: anObject
]

{ #category : 'accessing - structure variables' }
VkAttachmentReference >> layout [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_LAYOUT
]

{ #category : 'accessing - structure variables' }
VkAttachmentReference >> layout: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_LAYOUT put: anObject
]
