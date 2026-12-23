"
What happens to an attachment when a render pass begins. clear writes the clear value, load keeps what is there, and dontCare lets the driver throw it away, which is what an unused stencil half asks for.

VkAttachmentStoreOp is numbered independently of this enum, so each has a class of its own and a reverse lookup of its own.
"
Class {
	#name : 'VkAttachmentLoadOp',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkAttachmentLoadOp class >> clear [
	"VK_ATTACHMENT_LOAD_OP_CLEAR"

	^ 1
]

{ #category : 'generated' }
VkAttachmentLoadOp class >> dontCare [
	"VK_ATTACHMENT_LOAD_OP_DONT_CARE"

	^ 2
]

{ #category : 'generated' }
VkAttachmentLoadOp class >> load [
	"VK_ATTACHMENT_LOAD_OP_LOAD"

	^ 0
]

{ #category : 'generated' }
VkAttachmentLoadOp class >> none [
	"VK_ATTACHMENT_LOAD_OP_NONE"

	^ 1000400000
]
