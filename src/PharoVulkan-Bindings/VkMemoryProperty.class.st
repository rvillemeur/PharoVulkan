"
What a memory type of a device offers, VkMemoryPropertyFlagBits. hostVisibleAndCoherent, which every mapped buffer in this project asks for, is a mask of two bits this project makes and is no enum entry.
"
Class {
	#name : 'VkMemoryProperty',
	#superclass : 'VkFlagConstants',
	#category : 'PharoVulkan-Bindings-Constants',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Constants'
}

{ #category : 'generated' }
VkMemoryProperty class >> deviceCoherentBitAMD [
	"VK_MEMORY_PROPERTY_DEVICE_COHERENT_BIT_AMD"

	^ 64
]

{ #category : 'generated' }
VkMemoryProperty class >> deviceLocalBit [
	"VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT"

	^ 1
]

{ #category : 'generated' }
VkMemoryProperty class >> deviceUncachedBitAMD [
	"VK_MEMORY_PROPERTY_DEVICE_UNCACHED_BIT_AMD"

	^ 128
]

{ #category : 'generated' }
VkMemoryProperty class >> hostCachedBit [
	"VK_MEMORY_PROPERTY_HOST_CACHED_BIT"

	^ 8
]

{ #category : 'generated' }
VkMemoryProperty class >> hostCoherentBit [
	"VK_MEMORY_PROPERTY_HOST_COHERENT_BIT"

	^ 4
]

{ #category : 'constants' }
VkMemoryProperty class >> hostVisibleAndCoherent [
	"Mapped memory must be readable without an explicit flush, which needs both bits:
	 host-visible alone (the previous value, 3 = DEVICE_LOCAL | HOST_VISIBLE) let a readback
	 see stale bytes on hardware where that memory type is not also coherent.
	 Device-local is deliberately not asked for: every buffer in this project is mapped from
	 the host, and demanding it as well would refuse a device that offers coherent host
	 memory outside its device-local heap."
	^ self hostVisibleBit bitOr: self hostCoherentBit
]

{ #category : 'generated' }
VkMemoryProperty class >> hostVisibleBit [
	"VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT"

	^ 2
]

{ #category : 'generated' }
VkMemoryProperty class >> lazilyAllocatedBit [
	"VK_MEMORY_PROPERTY_LAZILY_ALLOCATED_BIT"

	^ 16
]

{ #category : 'generated' }
VkMemoryProperty class >> protectedBit [
	"VK_MEMORY_PROPERTY_PROTECTED_BIT"

	^ 32
]

{ #category : 'generated' }
VkMemoryProperty class >> rdmaCapableBitNV [
	"VK_MEMORY_PROPERTY_RDMA_CAPABLE_BIT_NV"

	^ 256
]
