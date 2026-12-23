"
How a recording will be used, VkCommandBufferUsageFlagBits.

oneTimeSubmitBit: the recording is submitted once and then thrown away, which lets the driver keep nothing for a resubmission. Every recording in this project is re-recorded before it is submitted again, so it is the one asked for here.
renderPassContinueBit: a secondary buffer recorded inside a render pass its primary buffer began.
simultaneousUseBit: the buffer may be resubmitted while an earlier submission of it is still pending.
"
Class {
	#name : 'VkCommandBufferUsageFlag',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkCommandBufferUsageFlag class >> oneTimeSubmitBit [
	"VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT"

	^ 1
]

{ #category : 'generated' }
VkCommandBufferUsageFlag class >> renderPassContinueBit [
	"VK_COMMAND_BUFFER_USAGE_RENDER_PASS_CONTINUE_BIT"

	^ 2
]

{ #category : 'generated' }
VkCommandBufferUsageFlag class >> simultaneousUseBit [
	"VK_COMMAND_BUFFER_USAGE_SIMULTANEOUS_USE_BIT"

	^ 4
]
