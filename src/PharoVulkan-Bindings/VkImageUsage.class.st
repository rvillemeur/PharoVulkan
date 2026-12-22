"
Named constants for VkImageUsageFlagBits, the ways an image may be used, declared for the uses this project actually asks for: transferSrcBit (VK_IMAGE_USAGE_TRANSFER_SRC_BIT = 1), transferDstBit (VK_IMAGE_USAGE_TRANSFER_DST_BIT = 2), sampledBit (VK_IMAGE_USAGE_SAMPLED_BIT = 4), colorAttachmentBit (VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT = 16) and depthStencilAttachmentBit (VK_IMAGE_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT = 32).

A VkFlagConstants subclass, so nameForFlags: decodes a usage word by reading namedBits; a bit no constant here names is surfaced as raw hex rather than dropped.
"
Class {
	#name : 'VkImageUsage',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'constants' }
VkImageUsage class >> colorAttachmentBit [
	^ 16
]

{ #category : 'constants' }
VkImageUsage class >> depthStencilAttachmentBit [
	"VK_IMAGE_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT — the image may be a depth-stencil attachment."

	^ 16r00000020
]

{ #category : 'decoding' }
VkImageUsage class >> namedBits [
	"Value -> name for every bit this class names, lowest bit first. The decoder reads
	 this list, so naming one more bit never touches the decoding itself."

	^ {
		  (self transferSrcBit -> 'TransferSrc').
		  (self transferDstBit -> 'TransferDst').
		  (self sampledBit -> 'Sampled').
		  (self colorAttachmentBit -> 'ColorAttachment').
		  (self depthStencilAttachmentBit -> 'DepthStencilAttachment') }
]

{ #category : 'constants' }
VkImageUsage class >> sampledBit [
	"VK_IMAGE_USAGE_SAMPLED_BIT — the image may be read through a sampler."

	^ 16r00000004
]

{ #category : 'constants' }
VkImageUsage class >> transferDstBit [
	"VK_IMAGE_USAGE_TRANSFER_DST_BIT — the image may be the destination of a copy or a blit."

	^ 16r00000002
]

{ #category : 'constants' }
VkImageUsage class >> transferSrcBit [
	"VK_IMAGE_USAGE_TRANSFER_SRC_BIT"

	^ 1
]
