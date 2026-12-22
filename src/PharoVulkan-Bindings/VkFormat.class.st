"
Named constants for VkFormat enum values covering the surface, vertex-attribute and depth formats used in this project. Key methods: b8g8r8a8Unorm (swapchain color), r32g32Sfloat (vec2 position), r32g32b32Sfloat (vec3 position or colour), d32Sfloat and d16Unorm (the two depth formats a scene chooses between, the second guaranteed by the specification on every device).
"
Class {
	#name : 'VkFormat',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'constants' }
VkFormat class >> b8g8r8a8Unorm [
	^ 44
]

{ #category : 'reflecting' }
VkFormat class >> constantProtocol [
	^ #constants
]

{ #category : 'constants' }
VkFormat class >> d16Unorm [
	^ 124
]

{ #category : 'constants' }
VkFormat class >> d32Sfloat [
	^ 126
]

{ #category : 'constants' }
VkFormat class >> r32g32Sfloat [
	^ 103
]

{ #category : 'constants' }
VkFormat class >> r32g32b32Sfloat [
	^ 106
]
