"
The VkDescriptorImageInfo a VkWriteDescriptorSet points at through pImageInfo when it writes a combined image sampler: the sampler, the image view and the layout the image is in when it is read. No field is fixed by the type, because the structure carries no chain header.

Layout: VkDescriptorImageInfo: which sampler and which image view a combined image sampler descriptor points at, and the layout the image is in when the shader reads it. Two handles, pointer wide, then the layout, which is followed by four bytes of padding to the alignment of the handles, so the structure is twenty-four bytes.
"
Class {
	#name : 'VkDescriptorImageInfo',
	#superclass : 'VkStructure',
	#classVars : [
		'OFFSET_IMAGELAYOUT',
		'OFFSET_IMAGEVIEW',
		'OFFSET_SAMPLER'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'generated' }
VkDescriptorImageInfo class >> fieldsDesc [
	^ #(
		VkSampler_H* sampler;
		VkImageView_H* imageView;
		int32 imageLayout )
]

{ #category : 'accessing - structure variables' }
VkDescriptorImageInfo >> imageLayout [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_IMAGELAYOUT
]

{ #category : 'accessing - structure variables' }
VkDescriptorImageInfo >> imageLayout: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_IMAGELAYOUT put: anObject
]

{ #category : 'accessing - structure variables' }
VkDescriptorImageInfo >> imageView [
	"This method was automatically generated"
	^ExternalData fromHandle: (handle pointerAt: OFFSET_IMAGEVIEW) type: ExternalType void asPointerType
]

{ #category : 'accessing - structure variables' }
VkDescriptorImageInfo >> imageView: anObject [
	"This method was automatically generated"
	handle pointerAt: OFFSET_IMAGEVIEW put: anObject getHandle.
]

{ #category : 'accessing - structure variables' }
VkDescriptorImageInfo >> sampler [
	"This method was automatically generated"
	^ExternalData fromHandle: (handle pointerAt: OFFSET_SAMPLER) type: ExternalType void asPointerType
]

{ #category : 'accessing - structure variables' }
VkDescriptorImageInfo >> sampler: anObject [
	"This method was automatically generated"
	handle pointerAt: OFFSET_SAMPLER put: anObject getHandle.
]
