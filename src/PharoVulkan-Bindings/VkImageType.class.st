"
The dimensionality an image is created with. This project creates type2D only, because every attachment it renders into is a flat colour target.
"
Class {
	#name : 'VkImageType',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkImageType class >> type1D [
	"VK_IMAGE_TYPE_1D"

	^ 0
]

{ #category : 'generated' }
VkImageType class >> type2D [
	"VK_IMAGE_TYPE_2D"

	^ 1
]

{ #category : 'generated' }
VkImageType class >> type3D [
	"VK_IMAGE_TYPE_3D"

	^ 2
]
