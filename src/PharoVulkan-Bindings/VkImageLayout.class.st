"
How the driver arranges an image for one use, named in render-pass attachment descriptions and in image memory barriers.

shaderReadOnlyOptimal: the layout a sampled image is read in.
depthStencilAttachmentOptimal: the layout a depth attachment is read and written in while a subpass runs. The depth attachment of a pass enters and leaves it in this layout, since nothing outside the pass reads the depth image.
transferSrcOptimal and transferDstOptimal: the layouts a copy out of an image reads from and a copy into one writes to.
presentSrcKHR: the layout a swapchain image is presented in.
undefined: the image holds nothing worth keeping.
"
Class {
	#name : 'VkImageLayout',
	#superclass : 'VkValueConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkImageLayout class >> attachmentFeedbackLoopOptimalEXT [
	"VK_IMAGE_LAYOUT_ATTACHMENT_FEEDBACK_LOOP_OPTIMAL_EXT"

	^ 1000339000
]

{ #category : 'generated' }
VkImageLayout class >> attachmentOptimal [
	"VK_IMAGE_LAYOUT_ATTACHMENT_OPTIMAL"

	^ 1000314001
]

{ #category : 'generated' }
VkImageLayout class >> colorAttachmentOptimal [
	"VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL"

	^ 2
]

{ #category : 'generated' }
VkImageLayout class >> depthAttachmentOptimal [
	"VK_IMAGE_LAYOUT_DEPTH_ATTACHMENT_OPTIMAL"

	^ 1000241000
]

{ #category : 'generated' }
VkImageLayout class >> depthAttachmentStencilReadOnlyOptimal [
	"VK_IMAGE_LAYOUT_DEPTH_ATTACHMENT_STENCIL_READ_ONLY_OPTIMAL"

	^ 1000117001
]

{ #category : 'generated' }
VkImageLayout class >> depthReadOnlyOptimal [
	"VK_IMAGE_LAYOUT_DEPTH_READ_ONLY_OPTIMAL"

	^ 1000241001
]

{ #category : 'generated' }
VkImageLayout class >> depthReadOnlyStencilAttachmentOptimal [
	"VK_IMAGE_LAYOUT_DEPTH_READ_ONLY_STENCIL_ATTACHMENT_OPTIMAL"

	^ 1000117000
]

{ #category : 'generated' }
VkImageLayout class >> depthStencilAttachmentOptimal [
	"VK_IMAGE_LAYOUT_DEPTH_STENCIL_ATTACHMENT_OPTIMAL"

	^ 3
]

{ #category : 'generated' }
VkImageLayout class >> depthStencilReadOnlyOptimal [
	"VK_IMAGE_LAYOUT_DEPTH_STENCIL_READ_ONLY_OPTIMAL"

	^ 4
]

{ #category : 'generated' }
VkImageLayout class >> fragmentDensityMapOptimalEXT [
	"VK_IMAGE_LAYOUT_FRAGMENT_DENSITY_MAP_OPTIMAL_EXT"

	^ 1000218000
]

{ #category : 'generated' }
VkImageLayout class >> fragmentShadingRateAttachmentOptimalKHR [
	"VK_IMAGE_LAYOUT_FRAGMENT_SHADING_RATE_ATTACHMENT_OPTIMAL_KHR"

	^ 1000164003
]

{ #category : 'generated' }
VkImageLayout class >> general [
	"VK_IMAGE_LAYOUT_GENERAL"

	^ 1
]

{ #category : 'generated' }
VkImageLayout class >> preinitialized [
	"VK_IMAGE_LAYOUT_PREINITIALIZED"

	^ 8
]

{ #category : 'generated' }
VkImageLayout class >> presentSrcKHR [
	"VK_IMAGE_LAYOUT_PRESENT_SRC_KHR"

	^ 1000001002
]

{ #category : 'generated' }
VkImageLayout class >> readOnlyOptimal [
	"VK_IMAGE_LAYOUT_READ_ONLY_OPTIMAL"

	^ 1000314000
]

{ #category : 'generated' }
VkImageLayout class >> renderingLocalRead [
	"VK_IMAGE_LAYOUT_RENDERING_LOCAL_READ"

	^ 1000232000
]

{ #category : 'generated' }
VkImageLayout class >> shaderReadOnlyOptimal [
	"VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL"

	^ 5
]

{ #category : 'generated' }
VkImageLayout class >> sharedPresentKHR [
	"VK_IMAGE_LAYOUT_SHARED_PRESENT_KHR"

	^ 1000111000
]

{ #category : 'generated' }
VkImageLayout class >> stencilAttachmentOptimal [
	"VK_IMAGE_LAYOUT_STENCIL_ATTACHMENT_OPTIMAL"

	^ 1000241002
]

{ #category : 'generated' }
VkImageLayout class >> stencilReadOnlyOptimal [
	"VK_IMAGE_LAYOUT_STENCIL_READ_ONLY_OPTIMAL"

	^ 1000241003
]

{ #category : 'generated' }
VkImageLayout class >> tensorAliasingARM [
	"VK_IMAGE_LAYOUT_TENSOR_ALIASING_ARM"

	^ 1000460000
]

{ #category : 'generated' }
VkImageLayout class >> transferDstOptimal [
	"VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL"

	^ 7
]

{ #category : 'generated' }
VkImageLayout class >> transferSrcOptimal [
	"VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL"

	^ 6
]

{ #category : 'generated' }
VkImageLayout class >> undefined [
	"VK_IMAGE_LAYOUT_UNDEFINED"

	^ 0
]

{ #category : 'generated' }
VkImageLayout class >> videoDecodeDpbKHR [
	"VK_IMAGE_LAYOUT_VIDEO_DECODE_DPB_KHR"

	^ 1000024002
]

{ #category : 'generated' }
VkImageLayout class >> videoDecodeDstKHR [
	"VK_IMAGE_LAYOUT_VIDEO_DECODE_DST_KHR"

	^ 1000024000
]

{ #category : 'generated' }
VkImageLayout class >> videoDecodeSrcKHR [
	"VK_IMAGE_LAYOUT_VIDEO_DECODE_SRC_KHR"

	^ 1000024001
]

{ #category : 'generated' }
VkImageLayout class >> videoEncodeDpbKHR [
	"VK_IMAGE_LAYOUT_VIDEO_ENCODE_DPB_KHR"

	^ 1000299002
]

{ #category : 'generated' }
VkImageLayout class >> videoEncodeDstKHR [
	"VK_IMAGE_LAYOUT_VIDEO_ENCODE_DST_KHR"

	^ 1000299000
]

{ #category : 'generated' }
VkImageLayout class >> videoEncodeQuantizationMapKHR [
	"VK_IMAGE_LAYOUT_VIDEO_ENCODE_QUANTIZATION_MAP_KHR"

	^ 1000553000
]

{ #category : 'generated' }
VkImageLayout class >> videoEncodeSrcKHR [
	"VK_IMAGE_LAYOUT_VIDEO_ENCODE_SRC_KHR"

	^ 1000299001
]

{ #category : 'generated' }
VkImageLayout class >> zeroInitializedEXT [
	"VK_IMAGE_LAYOUT_ZERO_INITIALIZED_EXT"

	^ 1000620000
]
