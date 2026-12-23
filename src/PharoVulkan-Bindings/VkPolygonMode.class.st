"
How a polygon is turned into fragments. This project draws with fill, every triangle filled. The line and point modes need the fillModeNonSolid feature, which nothing here enables.
"
Class {
	#name : 'VkPolygonMode',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkPolygonMode class >> fill [
	"VK_POLYGON_MODE_FILL"

	^ 0
]

{ #category : 'generated' }
VkPolygonMode class >> fillRectangleNV [
	"VK_POLYGON_MODE_FILL_RECTANGLE_NV"

	^ 1000153000
]

{ #category : 'generated' }
VkPolygonMode class >> line [
	"VK_POLYGON_MODE_LINE"

	^ 1
]

{ #category : 'generated' }
VkPolygonMode class >> point [
	"VK_POLYGON_MODE_POINT"

	^ 2
]
