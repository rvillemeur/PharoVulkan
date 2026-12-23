"
How many samples a pixel is made of, VkSampleCountFlagBits, one constant per bit. count1Bit is one sample a pixel, no multisampling, and all this project asks for.

VkRenderConfig class >> sampleCount1Bit delegates here, so the value has one home.
"
Class {
	#name : 'VkSampleCount',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkSampleCount class >> count16Bit [
	"VK_SAMPLE_COUNT_16_BIT"

	^ 16
]

{ #category : 'generated' }
VkSampleCount class >> count1Bit [
	"VK_SAMPLE_COUNT_1_BIT"

	^ 1
]

{ #category : 'generated' }
VkSampleCount class >> count2Bit [
	"VK_SAMPLE_COUNT_2_BIT"

	^ 2
]

{ #category : 'generated' }
VkSampleCount class >> count32Bit [
	"VK_SAMPLE_COUNT_32_BIT"

	^ 32
]

{ #category : 'generated' }
VkSampleCount class >> count4Bit [
	"VK_SAMPLE_COUNT_4_BIT"

	^ 4
]

{ #category : 'generated' }
VkSampleCount class >> count64Bit [
	"VK_SAMPLE_COUNT_64_BIT"

	^ 64
]

{ #category : 'generated' }
VkSampleCount class >> count8Bit [
	"VK_SAMPLE_COUNT_8_BIT"

	^ 8
]
