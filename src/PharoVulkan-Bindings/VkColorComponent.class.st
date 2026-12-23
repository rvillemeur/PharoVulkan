"
Which colour channels of an attachment a fragment is written to, one constant per bit, plus allChannels for the mask of all four, which this project makes and is no enum entry. VkRenderConfig class >> colorWriteMaskRGBA delegates here, so the mask has one home.
"
Class {
	#name : 'VkColorComponent',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkColorComponent class >> aBit [
	"VK_COLOR_COMPONENT_A_BIT"

	^ 8
]

{ #category : 'constants' }
VkColorComponent class >> allChannels [
	"Every colour channel is written, which is what this project asks for: a fragment replaces
	 what is in the attachment, alpha included. Summed from the bits rather than written as
	 fifteen, so the mask cannot disagree with the bits it is made of."

	^ self rBit + self gBit + self bBit + self aBit
]

{ #category : 'generated' }
VkColorComponent class >> bBit [
	"VK_COLOR_COMPONENT_B_BIT"

	^ 4
]

{ #category : 'generated' }
VkColorComponent class >> gBit [
	"VK_COLOR_COMPONENT_G_BIT"

	^ 2
]

{ #category : 'generated' }
VkColorComponent class >> rBit [
	"VK_COLOR_COMPONENT_R_BIT"

	^ 1
]
