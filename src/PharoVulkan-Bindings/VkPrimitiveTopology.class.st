"
How the driver assembles primitives from the vertex run. Every draw in this project uses triangleList: three vertices make one triangle and the next three make the next one. The strip and fan topologies share vertices between triangles, which the vertex run here is not laid out for.

VkRenderConfig class >> primitiveTopologyTriangleList delegates here, so the value has one home.
"
Class {
	#name : 'VkPrimitiveTopology',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkPrimitiveTopology class >> lineList [
	"VK_PRIMITIVE_TOPOLOGY_LINE_LIST"

	^ 1
]

{ #category : 'generated' }
VkPrimitiveTopology class >> lineListWithAdjacency [
	"VK_PRIMITIVE_TOPOLOGY_LINE_LIST_WITH_ADJACENCY"

	^ 6
]

{ #category : 'generated' }
VkPrimitiveTopology class >> lineStrip [
	"VK_PRIMITIVE_TOPOLOGY_LINE_STRIP"

	^ 2
]

{ #category : 'generated' }
VkPrimitiveTopology class >> lineStripWithAdjacency [
	"VK_PRIMITIVE_TOPOLOGY_LINE_STRIP_WITH_ADJACENCY"

	^ 7
]

{ #category : 'generated' }
VkPrimitiveTopology class >> patchList [
	"VK_PRIMITIVE_TOPOLOGY_PATCH_LIST"

	^ 10
]

{ #category : 'generated' }
VkPrimitiveTopology class >> pointList [
	"VK_PRIMITIVE_TOPOLOGY_POINT_LIST"

	^ 0
]

{ #category : 'generated' }
VkPrimitiveTopology class >> triangleFan [
	"VK_PRIMITIVE_TOPOLOGY_TRIANGLE_FAN"

	^ 5
]

{ #category : 'generated' }
VkPrimitiveTopology class >> triangleList [
	"VK_PRIMITIVE_TOPOLOGY_TRIANGLE_LIST"

	^ 3
]

{ #category : 'generated' }
VkPrimitiveTopology class >> triangleListWithAdjacency [
	"VK_PRIMITIVE_TOPOLOGY_TRIANGLE_LIST_WITH_ADJACENCY"

	^ 8
]

{ #category : 'generated' }
VkPrimitiveTopology class >> triangleStrip [
	"VK_PRIMITIVE_TOPOLOGY_TRIANGLE_STRIP"

	^ 4
]

{ #category : 'generated' }
VkPrimitiveTopology class >> triangleStripWithAdjacency [
	"VK_PRIMITIVE_TOPOLOGY_TRIANGLE_STRIP_WITH_ADJACENCY"

	^ 9
]
