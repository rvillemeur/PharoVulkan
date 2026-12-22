"
Named constants for VkSamplerMipmapMode, how a sampler moves between mip levels. Key methods: nearest (VK_SAMPLER_MIPMAP_MODE_NEAREST = 0), which reads the one level nearest the footprint, and linear (VK_SAMPLER_MIPMAP_MODE_LINEAR = 1), which blends the two levels either side of it. A VkValueConstants subclass, so the inherited nameForValue: names the mode for the Sampler tab.
"
Class {
	#name : 'VkSamplerMipmapMode',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'reflecting' }
VkSamplerMipmapMode class >> constantProtocol [

	^ 'constants'
]

{ #category : 'constants' }
VkSamplerMipmapMode class >> linear [
	"VK_SAMPLER_MIPMAP_MODE_LINEAR — a blend of the two mip levels either side of the footprint."

	^ 1
]

{ #category : 'constants' }
VkSamplerMipmapMode class >> nearest [
	"VK_SAMPLER_MIPMAP_MODE_NEAREST — the one mip level nearest the footprint."

	^ 0
]
