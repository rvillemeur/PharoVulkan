"
How a surface's alpha channel is combined with whatever is behind the window, VkCompositeAlphaFlagBitsKHR. The driver reports which modes a surface accepts; this project asks for opaqueBit. VkRenderConfig class >> compositeAlphaOpaqueBit delegates here so the value has one home.
"
Class {
	#name : 'VkCompositeAlpha',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkCompositeAlpha class >> inheritBit [
	"VK_COMPOSITE_ALPHA_INHERIT_BIT_KHR"

	^ 8
]

{ #category : 'generated' }
VkCompositeAlpha class >> opaqueBit [
	"VK_COMPOSITE_ALPHA_OPAQUE_BIT_KHR"

	^ 1
]

{ #category : 'generated' }
VkCompositeAlpha class >> postMultipliedBit [
	"VK_COMPOSITE_ALPHA_POST_MULTIPLIED_BIT_KHR"

	^ 4
]

{ #category : 'generated' }
VkCompositeAlpha class >> preMultipliedBit [
	"VK_COMPOSITE_ALPHA_PRE_MULTIPLIED_BIT_KHR"

	^ 2
]
