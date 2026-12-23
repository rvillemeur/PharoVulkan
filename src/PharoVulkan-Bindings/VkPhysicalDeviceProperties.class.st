"
Core properties of a VkPhysicalDevice. Returned by vkGetPhysicalDeviceProperties.
deviceName is a 256-byte null-terminated UTF-8 string — use deviceNameString.
limits and sparseProperties are structures of their own, carried by value.
Key methods: deviceNameString, apiVersion, deviceType, vendorID.

Layout: limits is a VkPhysicalDeviceLimits by value, so its own members carry their alignment and every limit is reached through a generated accessor. It holds VkDeviceSize members, so uFFI aligns it to eight bytes and starts it four bytes after pipelineCacheUUID ends. The whole structure is eight byte aligned too and ends four bytes after sparseProperties, at 824 bytes. A store shorter than that would let the driver write past it into object memory.
"
Class {
	#name : 'VkPhysicalDeviceProperties',
	#superclass : 'VkStructure',
	#classVars : [
		'OFFSET_APIVERSION',
		'OFFSET_DEVICEID',
		'OFFSET_DEVICENAME',
		'OFFSET_DEVICETYPE',
		'OFFSET_DRIVERVERSION',
		'OFFSET_LIMITS',
		'OFFSET_PIPELINECACHEUUID',
		'OFFSET_SPARSEPROPERTIES',
		'OFFSET_VENDORID'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'generated' }
VkPhysicalDeviceProperties class >> fieldsDesc [
	^ #(
		uint32 apiVersion;
		uint32 driverVersion;
		uint32 vendorID;
		uint32 deviceID;
		int32 deviceType;
		Uint8_256 deviceName;
		Uint8_16 pipelineCacheUUID;
		VkPhysicalDeviceLimits limits;
		VkPhysicalDeviceSparseProperties sparseProperties )
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> apiVersion [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_APIVERSION
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> apiVersion: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_APIVERSION put: anObject
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> deviceID [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_DEVICEID
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> deviceID: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_DEVICEID put: anObject
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> deviceName [
	"This method was automatically generated"
	^(FFIArray ofType: #FFIUInt8 size: 256) fromHandle: (handle copyFrom: OFFSET_DEVICENAME to: OFFSET_DEVICENAME + 255)
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> deviceName: anObject [
	"This method was automatically generated"
	handle replaceFrom: OFFSET_DEVICENAME to: OFFSET_DEVICENAME + 255 with: anObject getHandle startingAt: 1
]

{ #category : 'accessing' }
VkPhysicalDeviceProperties >> deviceNameString [
	"Read through the generated accessor rather than through the store, because this structure
	 can be a member of another one: the handle is then a reference into the outer store, which
	 basicAt: does not reach. Vulkan ends the name with a zero byte, and a name filling the
	 whole field has none."

	| name byte |
	name := self deviceName.
	^ String streamContents: [ :out |
		  1 to: name size do: [ :i |
			  byte := name at: i.
			  byte = 0 ifTrue: [ ^ out contents ].
			  out nextPut: (Character value: byte) ] ]
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> deviceType [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_DEVICETYPE
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> deviceType: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_DEVICETYPE put: anObject
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> driverVersion [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_DRIVERVERSION
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> driverVersion: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_DRIVERVERSION put: anObject
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> limits [
	"This method was automatically generated"
	^ VkPhysicalDeviceLimits fromHandle: (handle referenceStructAt: OFFSET_LIMITS length: VkPhysicalDeviceLimits byteSize)
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> limits: anObject [
	"This method was automatically generated"
	handle structAt: OFFSET_LIMITS put: anObject getHandle length: VkPhysicalDeviceLimits byteSize
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> pipelineCacheUUID [
	"This method was automatically generated"
	^(FFIArray ofType: #FFIUInt8 size: 16) fromHandle: (handle copyFrom: OFFSET_PIPELINECACHEUUID to: OFFSET_PIPELINECACHEUUID + 15)
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> pipelineCacheUUID: anObject [
	"This method was automatically generated"
	handle replaceFrom: OFFSET_PIPELINECACHEUUID to: OFFSET_PIPELINECACHEUUID + 15 with: anObject getHandle startingAt: 1
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> sparseProperties [
	"This method was automatically generated"
	^ VkPhysicalDeviceSparseProperties fromHandle: (handle referenceStructAt: OFFSET_SPARSEPROPERTIES length: VkPhysicalDeviceSparseProperties byteSize)
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> sparseProperties: anObject [
	"This method was automatically generated"
	handle structAt: OFFSET_SPARSEPROPERTIES put: anObject getHandle length: VkPhysicalDeviceSparseProperties byteSize
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> vendorID [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_VENDORID
]

{ #category : 'accessing - structure variables' }
VkPhysicalDeviceProperties >> vendorID: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_VENDORID put: anObject
]
