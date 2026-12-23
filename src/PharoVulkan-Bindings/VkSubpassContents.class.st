"
Whether a subpass is recorded in the command buffer that begins the pass, inline, or in secondary buffers the pass executes, secondaryCommandBuffers. This project records inline, since it allocates primary buffers only.
"
Class {
	#name : 'VkSubpassContents',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkSubpassContents class >> inline [
	"VK_SUBPASS_CONTENTS_INLINE"

	^ 0
]

{ #category : 'generated' }
VkSubpassContents class >> inlineAndSecondaryCommandBuffersKHR [
	"VK_SUBPASS_CONTENTS_INLINE_AND_SECONDARY_COMMAND_BUFFERS_KHR"

	^ 1000451000
]

{ #category : 'generated' }
VkSubpassContents class >> secondaryCommandBuffers [
	"VK_SUBPASS_CONTENTS_SECONDARY_COMMAND_BUFFERS"

	^ 1
]
