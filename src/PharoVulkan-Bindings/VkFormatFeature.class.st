"
What a device may do with a format, VkFormatFeatureFlagBits, read from the optimal tiling features of a VkFormatProperties.

depthStencilAttachmentBit: the format may be the depth attachment of that device.
blitSrcBit and blitDstBit: an image of this format may be the source or the destination of a blit.
sampledImageFilterLinearBit: a sampler may blend texels of this format linearly, and a blit of it may use a linear filter. Without it a mip chain cannot be built by linear blits, and the texture falls back to one level.
"
Class {
	#name : 'VkFormatFeature',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkFormatFeature class >> accelerationStructureVertexBufferBitKHR [
	"VK_FORMAT_FEATURE_ACCELERATION_STRUCTURE_VERTEX_BUFFER_BIT_KHR"

	^ 536870912
]

{ #category : 'generated' }
VkFormatFeature class >> blitDstBit [
	"VK_FORMAT_FEATURE_BLIT_DST_BIT"

	^ 2048
]

{ #category : 'generated' }
VkFormatFeature class >> blitSrcBit [
	"VK_FORMAT_FEATURE_BLIT_SRC_BIT"

	^ 1024
]

{ #category : 'generated' }
VkFormatFeature class >> colorAttachmentBit [
	"VK_FORMAT_FEATURE_COLOR_ATTACHMENT_BIT"

	^ 128
]

{ #category : 'generated' }
VkFormatFeature class >> colorAttachmentBlendBit [
	"VK_FORMAT_FEATURE_COLOR_ATTACHMENT_BLEND_BIT"

	^ 256
]

{ #category : 'generated' }
VkFormatFeature class >> cositedChromaSamplesBit [
	"VK_FORMAT_FEATURE_COSITED_CHROMA_SAMPLES_BIT"

	^ 8388608
]

{ #category : 'generated' }
VkFormatFeature class >> depthStencilAttachmentBit [
	"VK_FORMAT_FEATURE_DEPTH_STENCIL_ATTACHMENT_BIT"

	^ 512
]

{ #category : 'generated' }
VkFormatFeature class >> disjointBit [
	"VK_FORMAT_FEATURE_DISJOINT_BIT"

	^ 4194304
]

{ #category : 'generated' }
VkFormatFeature class >> fragmentDensityMapBitEXT [
	"VK_FORMAT_FEATURE_FRAGMENT_DENSITY_MAP_BIT_EXT"

	^ 16777216
]

{ #category : 'generated' }
VkFormatFeature class >> fragmentShadingRateAttachmentBitKHR [
	"VK_FORMAT_FEATURE_FRAGMENT_SHADING_RATE_ATTACHMENT_BIT_KHR"

	^ 1073741824
]

{ #category : 'generated' }
VkFormatFeature class >> midpointChromaSamplesBit [
	"VK_FORMAT_FEATURE_MIDPOINT_CHROMA_SAMPLES_BIT"

	^ 131072
]

{ #category : 'generated' }
VkFormatFeature class >> sampledImageBit [
	"VK_FORMAT_FEATURE_SAMPLED_IMAGE_BIT"

	^ 1
]

{ #category : 'generated' }
VkFormatFeature class >> sampledImageFilterCubicBitEXT [
	"VK_FORMAT_FEATURE_SAMPLED_IMAGE_FILTER_CUBIC_BIT_EXT"

	^ 8192
]

{ #category : 'generated' }
VkFormatFeature class >> sampledImageFilterLinearBit [
	"VK_FORMAT_FEATURE_SAMPLED_IMAGE_FILTER_LINEAR_BIT"

	^ 4096
]

{ #category : 'generated' }
VkFormatFeature class >> sampledImageFilterMinmaxBit [
	"VK_FORMAT_FEATURE_SAMPLED_IMAGE_FILTER_MINMAX_BIT"

	^ 65536
]

{ #category : 'generated' }
VkFormatFeature class >> sampledImageYcbcrConversionChromaReconstructionExplicitBit [
	"VK_FORMAT_FEATURE_SAMPLED_IMAGE_YCBCR_CONVERSION_CHROMA_RECONSTRUCTION_EXPLICIT_BIT"

	^ 1048576
]

{ #category : 'generated' }
VkFormatFeature class >> sampledImageYcbcrConversionChromaReconstructionExplicitForceableBit [
	"VK_FORMAT_FEATURE_SAMPLED_IMAGE_YCBCR_CONVERSION_CHROMA_RECONSTRUCTION_EXPLICIT_FORCEABLE_BIT"

	^ 2097152
]

{ #category : 'generated' }
VkFormatFeature class >> sampledImageYcbcrConversionLinearFilterBit [
	"VK_FORMAT_FEATURE_SAMPLED_IMAGE_YCBCR_CONVERSION_LINEAR_FILTER_BIT"

	^ 262144
]

{ #category : 'generated' }
VkFormatFeature class >> sampledImageYcbcrConversionSeparateReconstructionFilterBit [
	"VK_FORMAT_FEATURE_SAMPLED_IMAGE_YCBCR_CONVERSION_SEPARATE_RECONSTRUCTION_FILTER_BIT"

	^ 524288
]

{ #category : 'generated' }
VkFormatFeature class >> storageImageAtomicBit [
	"VK_FORMAT_FEATURE_STORAGE_IMAGE_ATOMIC_BIT"

	^ 4
]

{ #category : 'generated' }
VkFormatFeature class >> storageImageBit [
	"VK_FORMAT_FEATURE_STORAGE_IMAGE_BIT"

	^ 2
]

{ #category : 'generated' }
VkFormatFeature class >> storageTexelBufferAtomicBit [
	"VK_FORMAT_FEATURE_STORAGE_TEXEL_BUFFER_ATOMIC_BIT"

	^ 32
]

{ #category : 'generated' }
VkFormatFeature class >> storageTexelBufferBit [
	"VK_FORMAT_FEATURE_STORAGE_TEXEL_BUFFER_BIT"

	^ 16
]

{ #category : 'generated' }
VkFormatFeature class >> transferDstBit [
	"VK_FORMAT_FEATURE_TRANSFER_DST_BIT"

	^ 32768
]

{ #category : 'generated' }
VkFormatFeature class >> transferSrcBit [
	"VK_FORMAT_FEATURE_TRANSFER_SRC_BIT"

	^ 16384
]

{ #category : 'generated' }
VkFormatFeature class >> uniformTexelBufferBit [
	"VK_FORMAT_FEATURE_UNIFORM_TEXEL_BUFFER_BIT"

	^ 8
]

{ #category : 'generated' }
VkFormatFeature class >> vertexBufferBit [
	"VK_FORMAT_FEATURE_VERTEX_BUFFER_BIT"

	^ 64
]

{ #category : 'generated' }
VkFormatFeature class >> videoDecodeDpbBitKHR [
	"VK_FORMAT_FEATURE_VIDEO_DECODE_DPB_BIT_KHR"

	^ 67108864
]

{ #category : 'generated' }
VkFormatFeature class >> videoDecodeOutputBitKHR [
	"VK_FORMAT_FEATURE_VIDEO_DECODE_OUTPUT_BIT_KHR"

	^ 33554432
]

{ #category : 'generated' }
VkFormatFeature class >> videoEncodeDpbBitKHR [
	"VK_FORMAT_FEATURE_VIDEO_ENCODE_DPB_BIT_KHR"

	^ 268435456
]

{ #category : 'generated' }
VkFormatFeature class >> videoEncodeInputBitKHR [
	"VK_FORMAT_FEATURE_VIDEO_ENCODE_INPUT_BIT_KHR"

	^ 134217728
]
