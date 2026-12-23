"
How a sampler moves between mip levels. nearest reads the one level nearest the footprint; linear blends the two levels either side of it.
"
Class {
	#name : 'VkSamplerMipmapMode',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkSamplerMipmapMode class >> linear [
	"VK_SAMPLER_MIPMAP_MODE_LINEAR"

	^ 1
]

{ #category : 'generated' }
VkSamplerMipmapMode class >> nearest [
	"VK_SAMPLER_MIPMAP_MODE_NEAREST"

	^ 0
]
