"
What happens to an attachment when a render pass ends. store keeps it, which a colour attachment read back or presented needs; dontCare discards it, which is enough for a depth image nothing reads after the pass.

VkAttachmentLoadOp is numbered independently of this enum, so each has a class of its own and a reverse lookup of its own.
"
Class {
	#name : 'VkAttachmentStoreOp',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkAttachmentStoreOp class >> dontCare [
	"VK_ATTACHMENT_STORE_OP_DONT_CARE"

	^ 1
]

{ #category : 'generated' }
VkAttachmentStoreOp class >> none [
	"VK_ATTACHMENT_STORE_OP_NONE"

	^ 1000301000
]

{ #category : 'generated' }
VkAttachmentStoreOp class >> store [
	"VK_ATTACHMENT_STORE_OP_STORE"

	^ 0
]
