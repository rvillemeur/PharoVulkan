"
The flags word of a submit batch, VkSubmitFlagBits. protectedBit makes the batch a protected submission, which needs a protected-capable queue this project does not ask for: every batch here submits with no flags.
"
Class {
	#name : 'VkSubmitFlag',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkSubmitFlag class >> protectedBit [
	"VK_SUBMIT_PROTECTED_BIT"

	^ 1
]
