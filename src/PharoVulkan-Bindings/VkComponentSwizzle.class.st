"
The source an image view reads each colour channel from. identity reads the channel of the same name; every view in this project asks for it on all four channels, and it is also what a zeroed request already says. zero is a channel that reads 0, which a view tells apart from the identity by its name. VkComponentMapping carries four of these by value.
"
Class {
	#name : 'VkComponentSwizzle',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkComponentSwizzle class >> a [
	"VK_COMPONENT_SWIZZLE_A"

	^ 6
]

{ #category : 'generated' }
VkComponentSwizzle class >> b [
	"VK_COMPONENT_SWIZZLE_B"

	^ 5
]

{ #category : 'generated' }
VkComponentSwizzle class >> g [
	"VK_COMPONENT_SWIZZLE_G"

	^ 4
]

{ #category : 'generated' }
VkComponentSwizzle class >> identity [
	"VK_COMPONENT_SWIZZLE_IDENTITY"

	^ 0
]

{ #category : 'generated' }
VkComponentSwizzle class >> one [
	"VK_COMPONENT_SWIZZLE_ONE"

	^ 2
]

{ #category : 'generated' }
VkComponentSwizzle class >> r [
	"VK_COMPONENT_SWIZZLE_R"

	^ 3
]

{ #category : 'generated' }
VkComponentSwizzle class >> zero [
	"VK_COMPONENT_SWIZZLE_ZERO"

	^ 1
]
