"
The ways an image may be used, VkImageUsageFlagBits.

transferSrcBit and transferDstBit: the image may be the source or the destination of a copy or a blit.
sampledBit: the image may be read through a sampler.
colorAttachmentBit and depthStencilAttachmentBit: the image may be an attachment of a render pass.
"
Class {
	#name : 'VkImageUsage',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkImageUsage class >> attachmentFeedbackLoopBitEXT [
	"VK_IMAGE_USAGE_ATTACHMENT_FEEDBACK_LOOP_BIT_EXT"

	^ 524288
]

{ #category : 'generated' }
VkImageUsage class >> colorAttachmentBit [
	"VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT"

	^ 16
]

{ #category : 'generated' }
VkImageUsage class >> depthStencilAttachmentBit [
	"VK_IMAGE_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT"

	^ 32
]

{ #category : 'generated' }
VkImageUsage class >> fragmentDensityMapBitEXT [
	"VK_IMAGE_USAGE_FRAGMENT_DENSITY_MAP_BIT_EXT"

	^ 512
]

{ #category : 'generated' }
VkImageUsage class >> fragmentShadingRateAttachmentBitKHR [
	"VK_IMAGE_USAGE_FRAGMENT_SHADING_RATE_ATTACHMENT_BIT_KHR"

	^ 256
]

{ #category : 'generated' }
VkImageUsage class >> hostTransferBit [
	"VK_IMAGE_USAGE_HOST_TRANSFER_BIT"

	^ 4194304
]

{ #category : 'generated' }
VkImageUsage class >> inputAttachmentBit [
	"VK_IMAGE_USAGE_INPUT_ATTACHMENT_BIT"

	^ 128
]

{ #category : 'generated' }
VkImageUsage class >> invocationMaskBitHUAWEI [
	"VK_IMAGE_USAGE_INVOCATION_MASK_BIT_HUAWEI"

	^ 262144
]

{ #category : 'generated' }
VkImageUsage class >> sampleBlockMatchBitQCOM [
	"VK_IMAGE_USAGE_SAMPLE_BLOCK_MATCH_BIT_QCOM"

	^ 2097152
]

{ #category : 'generated' }
VkImageUsage class >> sampleWeightBitQCOM [
	"VK_IMAGE_USAGE_SAMPLE_WEIGHT_BIT_QCOM"

	^ 1048576
]

{ #category : 'generated' }
VkImageUsage class >> sampledBit [
	"VK_IMAGE_USAGE_SAMPLED_BIT"

	^ 4
]

{ #category : 'generated' }
VkImageUsage class >> storageBit [
	"VK_IMAGE_USAGE_STORAGE_BIT"

	^ 8
]

{ #category : 'generated' }
VkImageUsage class >> tensorAliasingBitARM [
	"VK_IMAGE_USAGE_TENSOR_ALIASING_BIT_ARM"

	^ 8388608
]

{ #category : 'generated' }
VkImageUsage class >> tileMemoryBitQCOM [
	"VK_IMAGE_USAGE_TILE_MEMORY_BIT_QCOM"

	^ 134217728
]

{ #category : 'generated' }
VkImageUsage class >> transferDstBit [
	"VK_IMAGE_USAGE_TRANSFER_DST_BIT"

	^ 2
]

{ #category : 'generated' }
VkImageUsage class >> transferSrcBit [
	"VK_IMAGE_USAGE_TRANSFER_SRC_BIT"

	^ 1
]

{ #category : 'generated' }
VkImageUsage class >> transientAttachmentBit [
	"VK_IMAGE_USAGE_TRANSIENT_ATTACHMENT_BIT"

	^ 64
]

{ #category : 'generated' }
VkImageUsage class >> videoDecodeDpbBitKHR [
	"VK_IMAGE_USAGE_VIDEO_DECODE_DPB_BIT_KHR"

	^ 4096
]

{ #category : 'generated' }
VkImageUsage class >> videoDecodeDstBitKHR [
	"VK_IMAGE_USAGE_VIDEO_DECODE_DST_BIT_KHR"

	^ 1024
]

{ #category : 'generated' }
VkImageUsage class >> videoDecodeSrcBitKHR [
	"VK_IMAGE_USAGE_VIDEO_DECODE_SRC_BIT_KHR"

	^ 2048
]

{ #category : 'generated' }
VkImageUsage class >> videoEncodeDpbBitKHR [
	"VK_IMAGE_USAGE_VIDEO_ENCODE_DPB_BIT_KHR"

	^ 32768
]

{ #category : 'generated' }
VkImageUsage class >> videoEncodeDstBitKHR [
	"VK_IMAGE_USAGE_VIDEO_ENCODE_DST_BIT_KHR"

	^ 8192
]

{ #category : 'generated' }
VkImageUsage class >> videoEncodeEmphasisMapBitKHR [
	"VK_IMAGE_USAGE_VIDEO_ENCODE_EMPHASIS_MAP_BIT_KHR"

	^ 67108864
]

{ #category : 'generated' }
VkImageUsage class >> videoEncodeQuantizationDeltaMapBitKHR [
	"VK_IMAGE_USAGE_VIDEO_ENCODE_QUANTIZATION_DELTA_MAP_BIT_KHR"

	^ 33554432
]

{ #category : 'generated' }
VkImageUsage class >> videoEncodeSrcBitKHR [
	"VK_IMAGE_USAGE_VIDEO_ENCODE_SRC_BIT_KHR"

	^ 16384
]
