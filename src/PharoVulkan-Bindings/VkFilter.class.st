"
Named constants for VkFilter, how a sampler reads between texels and how a blit scales one mip level into the next. Key methods: nearest (VK_FILTER_NEAREST = 0), which takes the one texel a coordinate falls in, and linear (VK_FILTER_LINEAR = 1), which blends the four around it. A VkValueConstants subclass, so the inherited nameForValue: names a filter for the Sampler tab.
"
Class {
	#name : 'VkFilter',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'reflecting' }
VkFilter class >> constantProtocol [

	^ 'constants'
]

{ #category : 'constants' }
VkFilter class >> linear [
	"VK_FILTER_LINEAR — a blend of the four texels around the coordinate."

	^ 1
]

{ #category : 'constants' }
VkFilter class >> nearest [
	"VK_FILTER_NEAREST — the one texel the coordinate falls in."

	^ 0
]
