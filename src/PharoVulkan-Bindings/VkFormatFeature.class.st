"
Named constants for VkFormatFeatureFlagBits, what a device may do with a format, declared for the use this project asks about: depthStencilAttachmentBit (VK_FORMAT_FEATURE_DEPTH_STENCIL_ATTACHMENT_BIT = 16r200), read from the optimal tiling features of a VkFormatProperties.

A VkFlagConstants subclass, so nameForFlags: decodes a feature word by reading namedBits; a bit no constant here names is surfaced as raw hex rather than dropped.
"
Class {
	#name : 'VkFormatFeature',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'constants' }
VkFormatFeature class >> blitDstBit [
	"VK_FORMAT_FEATURE_BLIT_DST_BIT — an image of this format may be the destination of a blit."

	^ 16r00000800
]

{ #category : 'constants' }
VkFormatFeature class >> blitSrcBit [
	"VK_FORMAT_FEATURE_BLIT_SRC_BIT — an image of this format may be the source of a blit."

	^ 16r00000400
]

{ #category : 'constants' }
VkFormatFeature class >> depthStencilAttachmentBit [
	"VK_FORMAT_FEATURE_DEPTH_STENCIL_ATTACHMENT_BIT — a format carrying this bit in the
	 optimal tiling features of a device may be that device's depth attachment."

	^ 16r00000200
]

{ #category : 'decoding' }
VkFormatFeature class >> namedBits [
	"Value -> name for every bit this class names, lowest bit first. The decoder reads this
	 list, so naming one more bit never touches the decoding itself."

	^ {
		  (self depthStencilAttachmentBit -> 'DepthStencilAttachment').
		  (self blitSrcBit -> 'BlitSrc').
		  (self blitDstBit -> 'BlitDst').
		  (self sampledImageFilterLinearBit -> 'SampledImageFilterLinear') }
]

{ #category : 'constants' }
VkFormatFeature class >> sampledImageFilterLinearBit [
	"VK_FORMAT_FEATURE_SAMPLED_IMAGE_FILTER_LINEAR_BIT — a sampler may blend texels of this
	 format linearly, and a blit of it may use a linear filter. Without it a mip chain cannot be
	 built by linear blits, and the texture falls back to one level."

	^ 16r00001000
]
