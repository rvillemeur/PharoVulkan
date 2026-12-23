"
Wraps a raw Vulkan result code (int32). Knows whether it represents success or an error, and can signal a VkError.

The class side holds every code of the VkResult enum, written by VkBindingGenerator from vk.xml, and nameForCode: gives a code its Vulkan spelling. vkErrorOutOfPoolMemory is answered when a descriptor set does not fit the pool it is allocated from.

Key methods: code, isSuccess, isError, name, signal, withCode: (class-side).
"
Class {
	#name : 'VkResult',
	#superclass : 'Object',
	#instVars : [
		'code'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'ffi' }
VkResult class >> asExternalTypeOn: aFFICallout [
	^ FFIInt32 asExternalTypeOn: aFFICallout
]

{ #category : 'reflecting' }
VkResult class >> nameForCode: anInteger [
	"The Vulkan spelling of a result code, derived from the declaring selectors rather than
	 from a second hand-written table: the table had drifted and answered VK_UNKNOWN for
	 VK_SUBOPTIMAL_KHR, a code this project's swapchain really does receive."

	^ self resultCodeSelectors
		  detect: [ :each | (self perform: each) = anInteger ]
		  ifFound: [ :each | self nameForSelector: each ]
		  ifNone: [ 'VK_UNKNOWN(' , anInteger printString , ')' ]
]

{ #category : 'reflecting' }
VkResult class >> nameForSelector: aSelector [
	"The Vulkan spelling of a declaring selector: vkErrorOutOfDateKHR answers
	 VK_ERROR_OUT_OF_DATE_KHR. A run of capitals is one word, so the KHR suffix does not come
	 back as K_H_R."

	| words current |
	words := OrderedCollection new.
	current := WriteStream on: String new.
	aSelector asString doWithIndex: [ :character :index |
		(character isUppercase and: [
			 index > 1 and: [ (aSelector at: index - 1) isUppercase not ] ]) ifTrue: [
			words add: current contents.
			current := WriteStream on: String new ].
		current nextPut: character asUppercase ].
	words add: current contents.
	^ '_' join: words
]

{ #category : 'reflecting' }
VkResult class >> resultCodeProtocol [
	"The protocol of the codes VkBindingGenerator writes."

	^ VkValueConstants constantProtocol
]

{ #category : 'reflecting' }
VkResult class >> resultCodeSelectors [
	"The declared codes, selected by protocol and by taking no argument, so nameForCode: and
	 withCode: are left out. Selecting by protocol rather than by performing every candidate
	 follows VkValueConstants, where performing them all would recurse."

	^ (self class selectors select: [ :each |
		   (self class >> each) protocolName = self resultCodeProtocol and: [
			   each numArgs = 0 ] ]) asSortedCollection asArray
]

{ #category : 'generated' }
VkResult class >> vkErrorCompressionExhaustedEXT [
	"VK_ERROR_COMPRESSION_EXHAUSTED_EXT"

	^ -1000338000
]

{ #category : 'generated' }
VkResult class >> vkErrorDeviceLost [
	"VK_ERROR_DEVICE_LOST"

	^ -4
]

{ #category : 'generated' }
VkResult class >> vkErrorExtensionNotPresent [
	"VK_ERROR_EXTENSION_NOT_PRESENT"

	^ -7
]

{ #category : 'generated' }
VkResult class >> vkErrorFeatureNotPresent [
	"VK_ERROR_FEATURE_NOT_PRESENT"

	^ -8
]

{ #category : 'generated' }
VkResult class >> vkErrorFormatNotSupported [
	"VK_ERROR_FORMAT_NOT_SUPPORTED"

	^ -11
]

{ #category : 'generated' }
VkResult class >> vkErrorFragmentation [
	"VK_ERROR_FRAGMENTATION"

	^ -1000161000
]

{ #category : 'generated' }
VkResult class >> vkErrorFragmentedPool [
	"VK_ERROR_FRAGMENTED_POOL"

	^ -12
]

{ #category : 'generated' }
VkResult class >> vkErrorFullScreenExclusiveModeLostEXT [
	"VK_ERROR_FULL_SCREEN_EXCLUSIVE_MODE_LOST_EXT"

	^ -1000255000
]

{ #category : 'generated' }
VkResult class >> vkErrorImageUsageNotSupportedKHR [
	"VK_ERROR_IMAGE_USAGE_NOT_SUPPORTED_KHR"

	^ -1000023000
]

{ #category : 'generated' }
VkResult class >> vkErrorIncompatibleDisplayKHR [
	"VK_ERROR_INCOMPATIBLE_DISPLAY_KHR"

	^ -1000003001
]

{ #category : 'generated' }
VkResult class >> vkErrorIncompatibleDriver [
	"VK_ERROR_INCOMPATIBLE_DRIVER"

	^ -9
]

{ #category : 'generated' }
VkResult class >> vkErrorInitializationFailed [
	"VK_ERROR_INITIALIZATION_FAILED"

	^ -3
]

{ #category : 'generated' }
VkResult class >> vkErrorInvalidDrmFormatModifierPlaneLayoutEXT [
	"VK_ERROR_INVALID_DRM_FORMAT_MODIFIER_PLANE_LAYOUT_EXT"

	^ -1000158000
]

{ #category : 'generated' }
VkResult class >> vkErrorInvalidExternalHandle [
	"VK_ERROR_INVALID_EXTERNAL_HANDLE"

	^ -1000072003
]

{ #category : 'generated' }
VkResult class >> vkErrorInvalidOpaqueCaptureAddress [
	"VK_ERROR_INVALID_OPAQUE_CAPTURE_ADDRESS"

	^ -1000257000
]

{ #category : 'generated' }
VkResult class >> vkErrorInvalidShaderNV [
	"VK_ERROR_INVALID_SHADER_NV"

	^ -1000012000
]

{ #category : 'generated' }
VkResult class >> vkErrorInvalidVideoStdParametersKHR [
	"VK_ERROR_INVALID_VIDEO_STD_PARAMETERS_KHR"

	^ -1000299000
]

{ #category : 'generated' }
VkResult class >> vkErrorLayerNotPresent [
	"VK_ERROR_LAYER_NOT_PRESENT"

	^ -6
]

{ #category : 'generated' }
VkResult class >> vkErrorMemoryMapFailed [
	"VK_ERROR_MEMORY_MAP_FAILED"

	^ -5
]

{ #category : 'generated' }
VkResult class >> vkErrorNativeWindowInUseKHR [
	"VK_ERROR_NATIVE_WINDOW_IN_USE_KHR"

	^ -1000000001
]

{ #category : 'generated' }
VkResult class >> vkErrorNotEnoughSpaceKHR [
	"VK_ERROR_NOT_ENOUGH_SPACE_KHR"

	^ -1000483000
]

{ #category : 'generated' }
VkResult class >> vkErrorNotPermitted [
	"VK_ERROR_NOT_PERMITTED"

	^ -1000174001
]

{ #category : 'generated' }
VkResult class >> vkErrorOutOfDateKHR [
	"VK_ERROR_OUT_OF_DATE_KHR"

	^ -1000001004
]

{ #category : 'generated' }
VkResult class >> vkErrorOutOfDeviceMemory [
	"VK_ERROR_OUT_OF_DEVICE_MEMORY"

	^ -2
]

{ #category : 'generated' }
VkResult class >> vkErrorOutOfHostMemory [
	"VK_ERROR_OUT_OF_HOST_MEMORY"

	^ -1
]

{ #category : 'generated' }
VkResult class >> vkErrorOutOfPoolMemory [
	"VK_ERROR_OUT_OF_POOL_MEMORY"

	^ -1000069000
]

{ #category : 'generated' }
VkResult class >> vkErrorPresentTimingQueueFullEXT [
	"VK_ERROR_PRESENT_TIMING_QUEUE_FULL_EXT"

	^ -1000208000
]

{ #category : 'generated' }
VkResult class >> vkErrorSurfaceLostKHR [
	"VK_ERROR_SURFACE_LOST_KHR"

	^ -1000000000
]

{ #category : 'generated' }
VkResult class >> vkErrorTooManyObjects [
	"VK_ERROR_TOO_MANY_OBJECTS"

	^ -10
]

{ #category : 'generated' }
VkResult class >> vkErrorUnknown [
	"VK_ERROR_UNKNOWN"

	^ -13
]

{ #category : 'generated' }
VkResult class >> vkErrorValidationFailed [
	"VK_ERROR_VALIDATION_FAILED"

	^ -1000011001
]

{ #category : 'generated' }
VkResult class >> vkErrorVideoPictureLayoutNotSupportedKHR [
	"VK_ERROR_VIDEO_PICTURE_LAYOUT_NOT_SUPPORTED_KHR"

	^ -1000023001
]

{ #category : 'generated' }
VkResult class >> vkErrorVideoProfileCodecNotSupportedKHR [
	"VK_ERROR_VIDEO_PROFILE_CODEC_NOT_SUPPORTED_KHR"

	^ -1000023004
]

{ #category : 'generated' }
VkResult class >> vkErrorVideoProfileFormatNotSupportedKHR [
	"VK_ERROR_VIDEO_PROFILE_FORMAT_NOT_SUPPORTED_KHR"

	^ -1000023003
]

{ #category : 'generated' }
VkResult class >> vkErrorVideoProfileOperationNotSupportedKHR [
	"VK_ERROR_VIDEO_PROFILE_OPERATION_NOT_SUPPORTED_KHR"

	^ -1000023002
]

{ #category : 'generated' }
VkResult class >> vkErrorVideoStdVersionNotSupportedKHR [
	"VK_ERROR_VIDEO_STD_VERSION_NOT_SUPPORTED_KHR"

	^ -1000023005
]

{ #category : 'generated' }
VkResult class >> vkEventReset [
	"VK_EVENT_RESET"

	^ 4
]

{ #category : 'generated' }
VkResult class >> vkEventSet [
	"VK_EVENT_SET"

	^ 3
]

{ #category : 'generated' }
VkResult class >> vkIncompatibleShaderBinaryEXT [
	"VK_INCOMPATIBLE_SHADER_BINARY_EXT"

	^ 1000482000
]

{ #category : 'generated' }
VkResult class >> vkIncomplete [
	"VK_INCOMPLETE"

	^ 5
]

{ #category : 'generated' }
VkResult class >> vkNotReady [
	"VK_NOT_READY"

	^ 1
]

{ #category : 'generated' }
VkResult class >> vkOperationDeferredKHR [
	"VK_OPERATION_DEFERRED_KHR"

	^ 1000268002
]

{ #category : 'generated' }
VkResult class >> vkOperationNotDeferredKHR [
	"VK_OPERATION_NOT_DEFERRED_KHR"

	^ 1000268003
]

{ #category : 'generated' }
VkResult class >> vkPipelineBinaryMissingKHR [
	"VK_PIPELINE_BINARY_MISSING_KHR"

	^ 1000483000
]

{ #category : 'generated' }
VkResult class >> vkPipelineCompileRequired [
	"VK_PIPELINE_COMPILE_REQUIRED"

	^ 1000297000
]

{ #category : 'generated' }
VkResult class >> vkSuboptimalKHR [
	"VK_SUBOPTIMAL_KHR"

	^ 1000001003
]

{ #category : 'generated' }
VkResult class >> vkSuccess [
	"VK_SUCCESS"

	^ 0
]

{ #category : 'generated' }
VkResult class >> vkThreadDoneKHR [
	"VK_THREAD_DONE_KHR"

	^ 1000268001
]

{ #category : 'generated' }
VkResult class >> vkThreadIdleKHR [
	"VK_THREAD_IDLE_KHR"

	^ 1000268000
]

{ #category : 'generated' }
VkResult class >> vkTimeout [
	"VK_TIMEOUT"

	^ 2
]

{ #category : 'instance creation' }
VkResult class >> withCode: anInteger [
    ^ self new code: anInteger
]

{ #category : 'accessing' }
VkResult >> code [ ^ code
]

{ #category : 'private' }
VkResult >> code: anInteger [
    code := anInteger
]

{ #category : 'inspecting' }
VkResult >> inspectorResultCodes: aBuilder [
	"Every code VkResult declares, with the name and the error verdict asked of the real rules
	 rather than restated, and the inspected code marked. Each row is a fresh VkResult, so
	 nothing here touches the code being inspected."

	<inspectorPresentationOrder: 10 title: 'Result codes'>
	^ aBuilder newTable
		  addColumn: (SpStringTableColumn
				   title: 'Name'
				   evaluated: [ :each | each name ]);
		  addColumn: (SpStringTableColumn
				   title: 'Code'
				   evaluated: [ :each | each code printString ]);
		  addColumn: (SpStringTableColumn
				   title: 'Error'
				   evaluated: [ :each | each isError ifTrue: [ 'yes' ] ifFalse: [ 'no' ] ]);
		  addColumn: (SpStringTableColumn
				   title: 'This one'
				   evaluated: [ :each |
					   each code = code
						   ifTrue: [ 'yes' ]
						   ifFalse: [ '' ] ]);
		  items: (self class resultCodeSelectors collect: [ :selector |
					   self class withCode: (self class perform: selector) ]);
		  yourself
]

{ #category : 'testing' }
VkResult >> isError [ ^ code < 0
]

{ #category : 'testing' }
VkResult >> isSuccess [ ^ code = VkResult vkSuccess
]

{ #category : 'accessing' }
VkResult >> name [
    ^ VkResult nameForCode: code
]

{ #category : 'printing' }
VkResult >> printOn: aStream [
    aStream nextPutAll: 'VkResult('; nextPutAll: self name; nextPut: $)
]

{ #category : 'error handling' }
VkResult >> signal [
    VkError new
        result: self;
        signal
]
