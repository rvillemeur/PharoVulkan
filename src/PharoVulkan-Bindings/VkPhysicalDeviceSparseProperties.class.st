"
What a physical device guarantees about sparse resources: the block shapes it uses for each kind of image, whether the mip tail is aligned, and whether an access to memory that is not bound is defined.

Five VkBool32, twenty bytes in all, carried by value at the end of VkPhysicalDeviceProperties. This project binds no sparse resource and only reads them.
"
Class {
	#name : 'VkPhysicalDeviceSparseProperties',
	#superclass : 'VkStructure',
	#classVars : [
		'OFFSET_RESIDENCYALIGNEDMIPSIZE',
		'OFFSET_RESIDENCYNONRESIDENTSTRICT',
		'OFFSET_RESIDENCYSTANDARD2DBLOCKSHAPE',
		'OFFSET_RESIDENCYSTANDARD2DMULTISAMPLEBLOCKSHAPE',
		'OFFSET_RESIDENCYSTANDARD3DBLOCKSHAPE'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'generated' }
VkPhysicalDeviceSparseProperties class >> fieldsDesc [
	^ #(
		uint32 residencyStandard2DBlockShape;
		uint32 residencyStandard2DMultisampleBlockShape;
		uint32 residencyStandard3DBlockShape;
		uint32 residencyAlignedMipSize;
		uint32 residencyNonResidentStrict )
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceSparseProperties >> residencyAlignedMipSize [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_RESIDENCYALIGNEDMIPSIZE
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceSparseProperties >> residencyAlignedMipSize: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_RESIDENCYALIGNEDMIPSIZE put: anObject
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceSparseProperties >> residencyNonResidentStrict [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_RESIDENCYNONRESIDENTSTRICT
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceSparseProperties >> residencyNonResidentStrict: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_RESIDENCYNONRESIDENTSTRICT put: anObject
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceSparseProperties >> residencyStandard2DBlockShape [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_RESIDENCYSTANDARD2DBLOCKSHAPE
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceSparseProperties >> residencyStandard2DBlockShape: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_RESIDENCYSTANDARD2DBLOCKSHAPE put: anObject
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceSparseProperties >> residencyStandard2DMultisampleBlockShape [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_RESIDENCYSTANDARD2DMULTISAMPLEBLOCKSHAPE
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceSparseProperties >> residencyStandard2DMultisampleBlockShape: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_RESIDENCYSTANDARD2DMULTISAMPLEBLOCKSHAPE put: anObject
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceSparseProperties >> residencyStandard3DBlockShape [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_RESIDENCYSTANDARD3DBLOCKSHAPE
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceSparseProperties >> residencyStandard3DBlockShape: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_RESIDENCYSTANDARD3DBLOCKSHAPE put: anObject
]
