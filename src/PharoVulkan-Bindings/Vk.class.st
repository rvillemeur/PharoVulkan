"
Entry point for all Vulkan function calls: every method is class-side, and nobody instantiates me.

The commands in the generated protocol are written by VkBindingGenerator from vk.xml, one ffiCall each; VkBindingGenerator class >> commandNames says which are bound. A command is named after its arguments: vkCreateBuffer is createBuffer:createInfo:allocator:buffer:. An argument that would hide a variable of my class is given an a in front: aLayout, aName. A handle that may be null is typed void*, which takes a handle and a null address alike. The rest is written by hand over those commands: createInstance:, enumeratePhysicalDevices:, getPhysicalDeviceProperties: and getQueueFamilyProperties: allocate what the driver writes into and free it, and checkResult: raises a VkError unless a result is a success.

What a caller has to know of a command:

A structure with a pNext chain the driver walks, as in getPhysicalDeviceFeatures2:features: and getPhysicalDeviceProperties2:properties:, must be memory outside the image: a ByteArray may move while the driver holds a pointer into it.
cmdPushConstants:layout:stageFlags:offset:size:values: reads its bytes while the command is recorded, so the caller may free them once it answers.
cmdFillBuffer:dstBuffer:dstOffset:size:data: sets every 32-bit word of the span to data; the offset and the size are device sizes, 64 bits wide.
cmdPipelineBarrier2:dependencyInfo: is the core 1.3 entry point and not the KHR alias, since the instance is created for Vulkan 1.3.
getPhysicalDeviceFormatProperties:format:formatProperties: answers what a device can do with one format, as a linearly tiled image, as an optimally tiled image and as a buffer. A scene asks it before it picks a depth format, since the specification guarantees only VK_FORMAT_D16_UNORM.
The instance argument of createInstance:allocator:instance: is an address of eight bytes of storage, as is that of every command that creates one handle.
"
Class {
	#name : 'Vk',
	#superclass : 'Object',
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'generated' }
Vk class >> acquireNextImageKHR: device swapchain: swapchain timeout: timeout semaphore: semaphore fence: fence imageIndex: imageIndex [

	^ self ffiCall: #( int32 vkAcquireNextImageKHR (
		VkDevice_H device,
		VkSwapchainKHR_H swapchain,
		uint64 timeout,
		void* semaphore,
		void* fence,
		void* imageIndex ) )
]

{ #category : 'utilities' }
Vk class >> allocateCString: aString [
	"Vulkan takes names as NUL-terminated C strings; the caller owns the memory and frees
	 it. VkContext has its own instance-side copy of this, which is older and used while
	 building create-infos; this one is here so a class with no context can ask too."

	| bytes buf |
	bytes := aString asByteArray copyWith: 0.
	buf := ExternalAddress allocate: bytes size.
	bytes doWithIndex: [ :byte :i | buf byteAt: i put: byte ].
	^ buf
]

{ #category : 'generated' }
Vk class >> allocateCommandBuffers: device allocateInfo: allocateInfo commandBuffers: commandBuffers [

	^ self ffiCall: #( int32 vkAllocateCommandBuffers (
		VkDevice_H device,
		void* allocateInfo,
		void* commandBuffers ) )
]

{ #category : 'generated' }
Vk class >> allocateDescriptorSets: device allocateInfo: allocateInfo descriptorSets: descriptorSets [

	^ self ffiCall: #( int32 vkAllocateDescriptorSets (
		VkDevice_H device,
		void* allocateInfo,
		void* descriptorSets ) )
]

{ #category : 'generated' }
Vk class >> allocateMemory: device allocateInfo: allocateInfo allocator: allocator memory: memory [

	^ self ffiCall: #( int32 vkAllocateMemory (
		VkDevice_H device,
		void* allocateInfo,
		void* allocator,
		void* memory ) )
]

{ #category : 'generated' }
Vk class >> beginCommandBuffer: commandBuffer beginInfo: beginInfo [

	^ self ffiCall: #( int32 vkBeginCommandBuffer (
		VkCommandBuffer_H commandBuffer,
		void* beginInfo ) )
]

{ #category : 'generated' }
Vk class >> bindBufferMemory: device buffer: buffer memory: memory memoryOffset: memoryOffset [

	^ self ffiCall: #( int32 vkBindBufferMemory (
		VkDevice_H device,
		VkBuffer_H buffer,
		VkDeviceMemory_H memory,
		uint64 memoryOffset ) )
]

{ #category : 'generated' }
Vk class >> bindImageMemory: device image: image memory: memory memoryOffset: memoryOffset [

	^ self ffiCall: #( int32 vkBindImageMemory (
		VkDevice_H device,
		VkImage_H image,
		VkDeviceMemory_H memory,
		uint64 memoryOffset ) )
]

{ #category : 'error handling' }
Vk class >> checkResult: anInteger [
    "Wrap the raw Vulkan result code. Raise VkError if it is not VK_SUCCESS."
    | result |
    result := VkResult withCode: anInteger.
    result isSuccess ifFalse: [ result signal ]
]

{ #category : 'error handling' }
Vk class >> checkResult: anInteger acceptable: aCollection [
	"Raise VkError unless the code is VK_SUCCESS or one the caller names as a result it can
	 carry on from. The swapchain needs this: VK_SUBOPTIMAL_KHR is a success code the
	 specification allows acquire and present to answer, and this project has no resize path to
	 react to it with, so the frame continues."

	(aCollection includes: anInteger) ifTrue: [ ^ self ].
	self checkResult: anInteger
]

{ #category : 'generated' }
Vk class >> cmdBeginRenderPass: commandBuffer renderPassBegin: renderPassBegin contents: contents [

	^ self ffiCall: #( void vkCmdBeginRenderPass (
		VkCommandBuffer_H commandBuffer,
		void* renderPassBegin,
		int32 contents ) )
]

{ #category : 'generated' }
Vk class >> cmdBindDescriptorSets: commandBuffer pipelineBindPoint: pipelineBindPoint layout: aLayout firstSet: firstSet descriptorSetCount: descriptorSetCount descriptorSets: descriptorSets dynamicOffsetCount: dynamicOffsetCount dynamicOffsets: dynamicOffsets [

	^ self ffiCall: #( void vkCmdBindDescriptorSets (
		VkCommandBuffer_H commandBuffer,
		int32 pipelineBindPoint,
		VkPipelineLayout_H aLayout,
		uint32 firstSet,
		uint32 descriptorSetCount,
		void* descriptorSets,
		uint32 dynamicOffsetCount,
		void* dynamicOffsets ) )
]

{ #category : 'generated' }
Vk class >> cmdBindPipeline: commandBuffer pipelineBindPoint: pipelineBindPoint pipeline: pipeline [

	^ self ffiCall: #( void vkCmdBindPipeline (
		VkCommandBuffer_H commandBuffer,
		int32 pipelineBindPoint,
		VkPipeline_H pipeline ) )
]

{ #category : 'generated' }
Vk class >> cmdBindVertexBuffers: commandBuffer firstBinding: firstBinding bindingCount: bindingCount buffers: buffers offsets: offsets [

	^ self ffiCall: #( void vkCmdBindVertexBuffers (
		VkCommandBuffer_H commandBuffer,
		uint32 firstBinding,
		uint32 bindingCount,
		void* buffers,
		void* offsets ) )
]

{ #category : 'generated' }
Vk class >> cmdBlitImage: commandBuffer srcImage: srcImage srcImageLayout: srcImageLayout dstImage: dstImage dstImageLayout: dstImageLayout regionCount: regionCount regions: regions filter: filter [

	^ self ffiCall: #( void vkCmdBlitImage (
		VkCommandBuffer_H commandBuffer,
		VkImage_H srcImage,
		int32 srcImageLayout,
		VkImage_H dstImage,
		int32 dstImageLayout,
		uint32 regionCount,
		void* regions,
		int32 filter ) )
]

{ #category : 'generated' }
Vk class >> cmdCopyBufferToImage: commandBuffer srcBuffer: srcBuffer dstImage: dstImage dstImageLayout: dstImageLayout regionCount: regionCount regions: regions [

	^ self ffiCall: #( void vkCmdCopyBufferToImage (
		VkCommandBuffer_H commandBuffer,
		VkBuffer_H srcBuffer,
		VkImage_H dstImage,
		int32 dstImageLayout,
		uint32 regionCount,
		void* regions ) )
]

{ #category : 'generated' }
Vk class >> cmdCopyImageToBuffer: commandBuffer srcImage: srcImage srcImageLayout: srcImageLayout dstBuffer: dstBuffer regionCount: regionCount regions: regions [

	^ self ffiCall: #( void vkCmdCopyImageToBuffer (
		VkCommandBuffer_H commandBuffer,
		VkImage_H srcImage,
		int32 srcImageLayout,
		VkBuffer_H dstBuffer,
		uint32 regionCount,
		void* regions ) )
]

{ #category : 'generated' }
Vk class >> cmdDispatch: commandBuffer groupCountX: groupCountX groupCountY: groupCountY groupCountZ: groupCountZ [

	^ self ffiCall: #( void vkCmdDispatch (
		VkCommandBuffer_H commandBuffer,
		uint32 groupCountX,
		uint32 groupCountY,
		uint32 groupCountZ ) )
]

{ #category : 'generated' }
Vk class >> cmdDraw: commandBuffer vertexCount: vertexCount instanceCount: instanceCount firstVertex: firstVertex firstInstance: firstInstance [

	^ self ffiCall: #( void vkCmdDraw (
		VkCommandBuffer_H commandBuffer,
		uint32 vertexCount,
		uint32 instanceCount,
		uint32 firstVertex,
		uint32 firstInstance ) )
]

{ #category : 'generated' }
Vk class >> cmdEndRenderPass: commandBuffer [

	^ self ffiCall: #( void vkCmdEndRenderPass (
		VkCommandBuffer_H commandBuffer ) )
]

{ #category : 'generated' }
Vk class >> cmdFillBuffer: commandBuffer dstBuffer: dstBuffer dstOffset: dstOffset size: size data: data [

	^ self ffiCall: #( void vkCmdFillBuffer (
		VkCommandBuffer_H commandBuffer,
		VkBuffer_H dstBuffer,
		uint64 dstOffset,
		uint64 size,
		uint32 data ) )
]

{ #category : 'generated' }
Vk class >> cmdPipelineBarrier2: commandBuffer dependencyInfo: dependencyInfo [

	^ self ffiCall: #( void vkCmdPipelineBarrier2 (
		VkCommandBuffer_H commandBuffer,
		void* dependencyInfo ) )
]

{ #category : 'generated' }
Vk class >> cmdPushConstants: commandBuffer layout: aLayout stageFlags: stageFlags offset: offset size: size values: values [

	^ self ffiCall: #( void vkCmdPushConstants (
		VkCommandBuffer_H commandBuffer,
		VkPipelineLayout_H aLayout,
		uint32 stageFlags,
		uint32 offset,
		uint32 size,
		void* values ) )
]

{ #category : 'generated' }
Vk class >> cmdSetScissor: commandBuffer firstScissor: firstScissor scissorCount: scissorCount scissors: scissors [

	^ self ffiCall: #( void vkCmdSetScissor (
		VkCommandBuffer_H commandBuffer,
		uint32 firstScissor,
		uint32 scissorCount,
		void* scissors ) )
]

{ #category : 'generated' }
Vk class >> cmdSetViewport: commandBuffer firstViewport: firstViewport viewportCount: viewportCount viewports: viewports [

	^ self ffiCall: #( void vkCmdSetViewport (
		VkCommandBuffer_H commandBuffer,
		uint32 firstViewport,
		uint32 viewportCount,
		void* viewports ) )
]

{ #category : 'constants' }
Vk class >> countByteCount [
	"A Vulkan count is a uint32, which is the width the driver writes through any of the
	 pFooCount out parameters of the enumeration calls. A count is not a structure field, so
	 there is no field specification to read the width from, and it is named here rather than
	 in each class that enumerates: every one of them would be naming the same fact."

	^ 4
]

{ #category : 'generated' }
Vk class >> createBuffer: device createInfo: createInfo allocator: allocator buffer: buffer [

	^ self ffiCall: #( int32 vkCreateBuffer (
		VkDevice_H device,
		void* createInfo,
		void* allocator,
		void* buffer ) )
]

{ #category : 'generated' }
Vk class >> createCommandPool: device createInfo: createInfo allocator: allocator commandPool: commandPool [

	^ self ffiCall: #( int32 vkCreateCommandPool (
		VkDevice_H device,
		void* createInfo,
		void* allocator,
		void* commandPool ) )
]

{ #category : 'generated' }
Vk class >> createComputePipelines: device pipelineCache: pipelineCache createInfoCount: createInfoCount createInfos: createInfos allocator: allocator pipelines: pipelines [

	^ self ffiCall: #( int32 vkCreateComputePipelines (
		VkDevice_H device,
		void* pipelineCache,
		uint32 createInfoCount,
		void* createInfos,
		void* allocator,
		void* pipelines ) )
]

{ #category : 'generated' }
Vk class >> createDescriptorPool: device createInfo: createInfo allocator: allocator descriptorPool: descriptorPool [

	^ self ffiCall: #( int32 vkCreateDescriptorPool (
		VkDevice_H device,
		void* createInfo,
		void* allocator,
		void* descriptorPool ) )
]

{ #category : 'generated' }
Vk class >> createDescriptorSetLayout: device createInfo: createInfo allocator: allocator setLayout: setLayout [

	^ self ffiCall: #( int32 vkCreateDescriptorSetLayout (
		VkDevice_H device,
		void* createInfo,
		void* allocator,
		void* setLayout ) )
]

{ #category : 'generated' }
Vk class >> createDevice: physicalDevice createInfo: createInfo allocator: allocator device: device [

	^ self ffiCall: #( int32 vkCreateDevice (
		VkPhysicalDevice_H physicalDevice,
		void* createInfo,
		void* allocator,
		void* device ) )
]

{ #category : 'generated' }
Vk class >> createFence: device createInfo: createInfo allocator: allocator fence: fence [

	^ self ffiCall: #( int32 vkCreateFence (
		VkDevice_H device,
		void* createInfo,
		void* allocator,
		void* fence ) )
]

{ #category : 'generated' }
Vk class >> createFramebuffer: device createInfo: createInfo allocator: allocator framebuffer: framebuffer [

	^ self ffiCall: #( int32 vkCreateFramebuffer (
		VkDevice_H device,
		void* createInfo,
		void* allocator,
		void* framebuffer ) )
]

{ #category : 'generated' }
Vk class >> createGraphicsPipelines: device pipelineCache: pipelineCache createInfoCount: createInfoCount createInfos: createInfos allocator: allocator pipelines: pipelines [

	^ self ffiCall: #( int32 vkCreateGraphicsPipelines (
		VkDevice_H device,
		void* pipelineCache,
		uint32 createInfoCount,
		void* createInfos,
		void* allocator,
		void* pipelines ) )
]

{ #category : 'generated' }
Vk class >> createImage: device createInfo: createInfo allocator: allocator image: image [

	^ self ffiCall: #( int32 vkCreateImage (
		VkDevice_H device,
		void* createInfo,
		void* allocator,
		void* image ) )
]

{ #category : 'generated' }
Vk class >> createImageView: device createInfo: createInfo allocator: allocator view: view [

	^ self ffiCall: #( int32 vkCreateImageView (
		VkDevice_H device,
		void* createInfo,
		void* allocator,
		void* view ) )
]

{ #category : 'instance-management' }
Vk class >> createInstance: aVkInstanceCreateInfo [

	| buf result instance |
	buf := ExternalAddress allocate: 8.
	instance := [
		            result := self
			                      createInstance: aVkInstanceCreateInfo
			                      allocator: ExternalAddress null
			                      instance: buf.
		            self checkResult: result.
		            VkInstance_H fromHandle: (buf pointerAt: 1) ] ensure: [
		            buf free ].
	^ instance
]

{ #category : 'generated' }
Vk class >> createInstance: createInfo allocator: allocator instance: instance [

	^ self ffiCall: #( int32 vkCreateInstance (
		void* createInfo,
		void* allocator,
		void* instance ) )
]

{ #category : 'generated' }
Vk class >> createPipelineLayout: device createInfo: createInfo allocator: allocator pipelineLayout: pipelineLayout [

	^ self ffiCall: #( int32 vkCreatePipelineLayout (
		VkDevice_H device,
		void* createInfo,
		void* allocator,
		void* pipelineLayout ) )
]

{ #category : 'generated' }
Vk class >> createRenderPass: device createInfo: createInfo allocator: allocator renderPass: renderPass [

	^ self ffiCall: #( int32 vkCreateRenderPass (
		VkDevice_H device,
		void* createInfo,
		void* allocator,
		void* renderPass ) )
]

{ #category : 'generated' }
Vk class >> createSampler: device createInfo: createInfo allocator: allocator sampler: sampler [

	^ self ffiCall: #( int32 vkCreateSampler (
		VkDevice_H device,
		void* createInfo,
		void* allocator,
		void* sampler ) )
]

{ #category : 'generated' }
Vk class >> createSemaphore: device createInfo: createInfo allocator: allocator semaphore: semaphore [

	^ self ffiCall: #( int32 vkCreateSemaphore (
		VkDevice_H device,
		void* createInfo,
		void* allocator,
		void* semaphore ) )
]

{ #category : 'generated' }
Vk class >> createShaderModule: device createInfo: createInfo allocator: allocator shaderModule: shaderModule [

	^ self ffiCall: #( int32 vkCreateShaderModule (
		VkDevice_H device,
		void* createInfo,
		void* allocator,
		void* shaderModule ) )
]

{ #category : 'generated' }
Vk class >> createSwapchainKHR: device createInfo: createInfo allocator: allocator swapchain: swapchain [

	^ self ffiCall: #( int32 vkCreateSwapchainKHR (
		VkDevice_H device,
		void* createInfo,
		void* allocator,
		void* swapchain ) )
]

{ #category : 'generated' }
Vk class >> destroyBuffer: device buffer: buffer allocator: allocator [

	^ self ffiCall: #( void vkDestroyBuffer (
		VkDevice_H device,
		void* buffer,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroyCommandPool: device commandPool: commandPool allocator: allocator [

	^ self ffiCall: #( void vkDestroyCommandPool (
		VkDevice_H device,
		void* commandPool,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroyDescriptorPool: device descriptorPool: descriptorPool allocator: allocator [

	^ self ffiCall: #( void vkDestroyDescriptorPool (
		VkDevice_H device,
		void* descriptorPool,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroyDescriptorSetLayout: device descriptorSetLayout: descriptorSetLayout allocator: allocator [

	^ self ffiCall: #( void vkDestroyDescriptorSetLayout (
		VkDevice_H device,
		void* descriptorSetLayout,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroyDevice: device allocator: allocator [

	^ self ffiCall: #( void vkDestroyDevice (
		void* device,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroyFence: device fence: fence allocator: allocator [

	^ self ffiCall: #( void vkDestroyFence (
		VkDevice_H device,
		void* fence,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroyFramebuffer: device framebuffer: framebuffer allocator: allocator [

	^ self ffiCall: #( void vkDestroyFramebuffer (
		VkDevice_H device,
		void* framebuffer,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroyImage: device image: image allocator: allocator [

	^ self ffiCall: #( void vkDestroyImage (
		VkDevice_H device,
		void* image,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroyImageView: device imageView: imageView allocator: allocator [

	^ self ffiCall: #( void vkDestroyImageView (
		VkDevice_H device,
		void* imageView,
		void* allocator ) )
]

{ #category : 'ffi-primitives' }
Vk class >> destroyInstance: aVkInstance_H [
    ^ self ffiCall: #( void vkDestroyInstance (
        VkInstance_H aVkInstance_H,
        void* null ) )
]

{ #category : 'generated' }
Vk class >> destroyInstance: instance allocator: allocator [

	^ self ffiCall: #( void vkDestroyInstance (
		void* instance,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroyPipeline: device pipeline: pipeline allocator: allocator [

	^ self ffiCall: #( void vkDestroyPipeline (
		VkDevice_H device,
		void* pipeline,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroyPipelineLayout: device pipelineLayout: pipelineLayout allocator: allocator [

	^ self ffiCall: #( void vkDestroyPipelineLayout (
		VkDevice_H device,
		void* pipelineLayout,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroyRenderPass: device renderPass: renderPass allocator: allocator [

	^ self ffiCall: #( void vkDestroyRenderPass (
		VkDevice_H device,
		void* renderPass,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroySampler: device sampler: sampler allocator: allocator [

	^ self ffiCall: #( void vkDestroySampler (
		VkDevice_H device,
		void* sampler,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroySemaphore: device semaphore: semaphore allocator: allocator [

	^ self ffiCall: #( void vkDestroySemaphore (
		VkDevice_H device,
		void* semaphore,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroyShaderModule: device shaderModule: shaderModule allocator: allocator [

	^ self ffiCall: #( void vkDestroyShaderModule (
		VkDevice_H device,
		void* shaderModule,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroySurfaceKHR: instance surface: surface allocator: allocator [

	^ self ffiCall: #( void vkDestroySurfaceKHR (
		VkInstance_H instance,
		void* surface,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> destroySwapchainKHR: device swapchain: swapchain allocator: allocator [

	^ self ffiCall: #( void vkDestroySwapchainKHR (
		VkDevice_H device,
		void* swapchain,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> deviceWaitIdle: device [

	^ self ffiCall: #( int32 vkDeviceWaitIdle (
		VkDevice_H device ) )
]

{ #category : 'generated' }
Vk class >> endCommandBuffer: commandBuffer [

	^ self ffiCall: #( int32 vkEndCommandBuffer (
		VkCommandBuffer_H commandBuffer ) )
]

{ #category : 'generated' }
Vk class >> enumerateDeviceExtensionProperties: physicalDevice layerName: layerName propertyCount: propertyCount properties: properties [

	^ self ffiCall: #( int32 vkEnumerateDeviceExtensionProperties (
		VkPhysicalDevice_H physicalDevice,
		void* layerName,
		void* propertyCount,
		void* properties ) )
]

{ #category : 'instance-management' }
Vk class >> enumeratePhysicalDevices: aVkInstance_H [
    | countBuf result count devicesBuf handles |
    countBuf := ExternalAddress allocate: 4.
    [ result := self enumeratePhysicalDevices: aVkInstance_H
        physicalDeviceCount: countBuf physicalDevices: ExternalAddress null.
      self checkResult: result.
      count := countBuf unsignedLongAt: 1.
      count = 0 ifTrue: [ ^ #() ].
      devicesBuf := ExternalAddress allocate: count * 8.
      [ result := self enumeratePhysicalDevices: aVkInstance_H
          physicalDeviceCount: countBuf physicalDevices: devicesBuf.
        self checkResult: result.
        handles := Array new: count.
        1 to: count do: [ :i |
            handles at: i put: (VkPhysicalDevice_H fromHandle:
                (devicesBuf pointerAt: (i - 1) * 8 + 1)) ]
      ] ensure: [ devicesBuf free ]
    ] ensure: [ countBuf free ].
    ^ handles
]

{ #category : 'generated' }
Vk class >> enumeratePhysicalDevices: instance physicalDeviceCount: physicalDeviceCount physicalDevices: physicalDevices [

	^ self ffiCall: #( int32 vkEnumeratePhysicalDevices (
		VkInstance_H instance,
		void* physicalDeviceCount,
		void* physicalDevices ) )
]

{ #category : 'ffi' }
Vk class >> ffiLibrary [
    ^ VkLibrary
]

{ #category : 'generated' }
Vk class >> freeMemory: device memory: memory allocator: allocator [

	^ self ffiCall: #( void vkFreeMemory (
		VkDevice_H device,
		void* memory,
		void* allocator ) )
]

{ #category : 'generated' }
Vk class >> getBufferMemoryRequirements: device buffer: buffer memoryRequirements: memoryRequirements [

	^ self ffiCall: #( void vkGetBufferMemoryRequirements (
		VkDevice_H device,
		VkBuffer_H buffer,
		void* memoryRequirements ) )
]

{ #category : 'generated' }
Vk class >> getDeviceQueue: device queueFamilyIndex: queueFamilyIndex queueIndex: queueIndex queue: queue [

	^ self ffiCall: #( void vkGetDeviceQueue (
		VkDevice_H device,
		uint32 queueFamilyIndex,
		uint32 queueIndex,
		void* queue ) )
]

{ #category : 'generated' }
Vk class >> getImageMemoryRequirements: device image: image memoryRequirements: memoryRequirements [

	^ self ffiCall: #( void vkGetImageMemoryRequirements (
		VkDevice_H device,
		VkImage_H image,
		void* memoryRequirements ) )
]

{ #category : 'generated' }
Vk class >> getInstanceProcAddr: instance name: aName [

	^ self ffiCall: #( void* vkGetInstanceProcAddr (
		void* instance,
		void* aName ) )
]

{ #category : 'generated' }
Vk class >> getPhysicalDeviceFeatures2: physicalDevice features: features [

	^ self ffiCall: #( void vkGetPhysicalDeviceFeatures2 (
		VkPhysicalDevice_H physicalDevice,
		void* features ) )
]

{ #category : 'generated' }
Vk class >> getPhysicalDeviceFormatProperties: physicalDevice format: aFormat formatProperties: formatProperties [

	^ self ffiCall: #( void vkGetPhysicalDeviceFormatProperties (
		VkPhysicalDevice_H physicalDevice,
		int32 aFormat,
		void* formatProperties ) )
]

{ #category : 'generated' }
Vk class >> getPhysicalDeviceMemoryProperties: physicalDevice memoryProperties: memoryProperties [

	^ self ffiCall: #( void vkGetPhysicalDeviceMemoryProperties (
		VkPhysicalDevice_H physicalDevice,
		void* memoryProperties ) )
]

{ #category : 'generated' }
Vk class >> getPhysicalDeviceProperties2: physicalDevice properties: properties [

	^ self ffiCall: #( void vkGetPhysicalDeviceProperties2 (
		VkPhysicalDevice_H physicalDevice,
		void* properties ) )
]

{ #category : 'physical-device' }
Vk class >> getPhysicalDeviceProperties: aVkPhysicalDevice_H [
    "Return a populated VkPhysicalDeviceProperties for the given physical device."
    | props |
    props := VkPhysicalDeviceProperties new.
    self getPhysicalDeviceProperties: aVkPhysicalDevice_H properties: props.
    ^ props
]

{ #category : 'generated' }
Vk class >> getPhysicalDeviceProperties: physicalDevice properties: properties [

	^ self ffiCall: #( void vkGetPhysicalDeviceProperties (
		VkPhysicalDevice_H physicalDevice,
		void* properties ) )
]

{ #category : 'generated' }
Vk class >> getPhysicalDeviceQueueFamilyProperties: physicalDevice queueFamilyPropertyCount: queueFamilyPropertyCount queueFamilyProperties: queueFamilyProperties [

	^ self ffiCall: #( void vkGetPhysicalDeviceQueueFamilyProperties (
		VkPhysicalDevice_H physicalDevice,
		void* queueFamilyPropertyCount,
		void* queueFamilyProperties ) )
]

{ #category : 'generated' }
Vk class >> getPhysicalDeviceSurfaceCapabilitiesKHR: physicalDevice surface: surface surfaceCapabilities: surfaceCapabilities [

	^ self ffiCall: #( int32 vkGetPhysicalDeviceSurfaceCapabilitiesKHR (
		VkPhysicalDevice_H physicalDevice,
		VkSurfaceKHR_H surface,
		void* surfaceCapabilities ) )
]

{ #category : 'generated' }
Vk class >> getPhysicalDeviceSurfaceFormatsKHR: physicalDevice surface: surface surfaceFormatCount: surfaceFormatCount surfaceFormats: surfaceFormats [

	^ self ffiCall: #( int32 vkGetPhysicalDeviceSurfaceFormatsKHR (
		VkPhysicalDevice_H physicalDevice,
		void* surface,
		void* surfaceFormatCount,
		void* surfaceFormats ) )
]

{ #category : 'generated' }
Vk class >> getPhysicalDeviceSurfacePresentModesKHR: physicalDevice surface: surface presentModeCount: presentModeCount presentModes: presentModes [

	^ self ffiCall: #( int32 vkGetPhysicalDeviceSurfacePresentModesKHR (
		VkPhysicalDevice_H physicalDevice,
		void* surface,
		void* presentModeCount,
		void* presentModes ) )
]

{ #category : 'generated' }
Vk class >> getPhysicalDeviceSurfaceSupportKHR: physicalDevice queueFamilyIndex: queueFamilyIndex surface: surface supported: supported [

	^ self ffiCall: #( int32 vkGetPhysicalDeviceSurfaceSupportKHR (
		VkPhysicalDevice_H physicalDevice,
		uint32 queueFamilyIndex,
		VkSurfaceKHR_H surface,
		void* supported ) )
]

{ #category : 'physical-device' }
Vk class >> getQueueFamilyProperties: aVkPhysicalDevice_H [
    "Return an Array of VkQueueFamilyProperties for the given physical device."
    | countBuf count propsBuf stride result |
    countBuf := ExternalAddress allocate: 4.
    self getPhysicalDeviceQueueFamilyProperties: aVkPhysicalDevice_H
        queueFamilyPropertyCount: countBuf queueFamilyProperties: ExternalAddress null.
    count := countBuf unsignedLongAt: 1.
    count = 0 ifTrue: [ ^ #() ].
    stride := VkQueueFamilyProperties externalTypeSize.
    propsBuf := ExternalAddress allocate: count * stride.
    self getPhysicalDeviceQueueFamilyProperties: aVkPhysicalDevice_H
        queueFamilyPropertyCount: countBuf queueFamilyProperties: propsBuf.
    result := Array new: count.
    1 to: count do: [:i |
        result at: i put: (VkQueueFamilyProperties fromHandle:
            (propsBuf + ((i - 1) * stride)) autoRelease)].
    ^ result
]

{ #category : 'generated' }
Vk class >> getSwapchainImagesKHR: device swapchain: swapchain swapchainImageCount: swapchainImageCount swapchainImages: swapchainImages [

	^ self ffiCall: #( int32 vkGetSwapchainImagesKHR (
		VkDevice_H device,
		VkSwapchainKHR_H swapchain,
		void* swapchainImageCount,
		void* swapchainImages ) )
]

{ #category : 'generated' }
Vk class >> mapMemory: device memory: memory offset: offset size: size flags: flags data: data [

	^ self ffiCall: #( int32 vkMapMemory (
		VkDevice_H device,
		VkDeviceMemory_H memory,
		uint64 offset,
		uint64 size,
		uint32 flags,
		void* data ) )
]

{ #category : 'constants' }
Vk class >> noTimeout [
	"Every bit of a uint64 set, which is what a Vulkan timeout takes to mean wait until the
	 call can answer rather than give up after a while. An acquire here blocks: the frame has
	 nothing to do until the presentation engine lets go of an image."

	^ 16rFFFFFFFFFFFFFFFF
]

{ #category : 'generated' }
Vk class >> queuePresentKHR: queue presentInfo: presentInfo [

	^ self ffiCall: #( int32 vkQueuePresentKHR (
		VkQueue_H queue,
		void* presentInfo ) )
]

{ #category : 'generated' }
Vk class >> queueSubmit2: queue submitCount: submitCount submits: submits fence: fence [

	^ self ffiCall: #( int32 vkQueueSubmit2 (
		VkQueue_H queue,
		uint32 submitCount,
		void* submits,
		void* fence ) )
]

{ #category : 'generated' }
Vk class >> queueWaitIdle: queue [

	^ self ffiCall: #( int32 vkQueueWaitIdle (
		VkQueue_H queue ) )
]

{ #category : 'generated' }
Vk class >> resetCommandPool: device commandPool: commandPool flags: flags [

	^ self ffiCall: #( int32 vkResetCommandPool (
		VkDevice_H device,
		VkCommandPool_H commandPool,
		uint32 flags ) )
]

{ #category : 'generated' }
Vk class >> resetFences: device fenceCount: fenceCount fences: fences [

	^ self ffiCall: #( int32 vkResetFences (
		VkDevice_H device,
		uint32 fenceCount,
		void* fences ) )
]

{ #category : 'generated' }
Vk class >> unmapMemory: device memory: memory [

	^ self ffiCall: #( void vkUnmapMemory (
		VkDevice_H device,
		VkDeviceMemory_H memory ) )
]

{ #category : 'generated' }
Vk class >> updateDescriptorSets: device descriptorWriteCount: descriptorWriteCount descriptorWrites: descriptorWrites descriptorCopyCount: descriptorCopyCount descriptorCopies: descriptorCopies [

	^ self ffiCall: #( void vkUpdateDescriptorSets (
		VkDevice_H device,
		uint32 descriptorWriteCount,
		void* descriptorWrites,
		uint32 descriptorCopyCount,
		void* descriptorCopies ) )
]

{ #category : 'generated' }
Vk class >> waitForFences: device fenceCount: fenceCount fences: fences waitAll: waitAll timeout: timeout [

	^ self ffiCall: #( int32 vkWaitForFences (
		VkDevice_H device,
		uint32 fenceCount,
		void* fences,
		uint32 waitAll,
		uint64 timeout ) )
]
