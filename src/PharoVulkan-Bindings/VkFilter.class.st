"
How a sampler reads between texels and how a blit scales one mip level into the next. nearest takes the one texel the coordinate falls in; linear blends the four texels around it.
"
Class {
	#name : 'VkFilter',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkFilter class >> cubicEXT [
	"VK_FILTER_CUBIC_EXT"

	^ 1000015000
]

{ #category : 'generated' }
VkFilter class >> linear [
	"VK_FILTER_LINEAR"

	^ 1
]

{ #category : 'generated' }
VkFilter class >> nearest [
	"VK_FILTER_NEAREST"

	^ 0
]
