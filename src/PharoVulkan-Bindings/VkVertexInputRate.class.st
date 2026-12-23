"
The rate at which a bound vertex buffer advances. vertex advances one stride for every vertex, which is how every buffer this project binds is read. instance advances one stride for every instance, so every vertex of one instance reads the same entry.
"
Class {
	#name : 'VkVertexInputRate',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkVertexInputRate class >> instance [
	"VK_VERTEX_INPUT_RATE_INSTANCE"

	^ 1
]

{ #category : 'generated' }
VkVertexInputRate class >> vertex [
	"VK_VERTEX_INPUT_RATE_VERTEX"

	^ 0
]
