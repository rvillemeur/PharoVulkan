"
Examples of what VkXmlParser reads from vk.xml, the Khronos registry the generator and the registry gate share. imageLayoutFromThreeBlocks parses a registry built in memory in which one enum gets its values from the three places the registry declares them: its own <enums> block, a Vulkan feature, and an extension, with an alias of a promoted value. The Values tab of the descriptor it answers shows each value as the parser computed it.

The registry is a few lines of XML in a memory file system rather than the repository's vk.xml, because an example must run in an image that loaded the project from Metacello, where there is no checkout to read.
"
Class {
	#name : 'VkRegistryExamples',
	#superclass : 'Object',
	#category : 'PharoVulkan-Examples-Generator',
	#package : 'PharoVulkan-Examples',
	#tag : 'Generator'
}

{ #category : 'generator' }
VkRegistryExamples class >> imageLayoutFromThreeBlocks [
	"One click: VkImageLayout as the parser reads it from a small registry — UNDEFINED from its
	 own block, DEPTH_ATTACHMENT_OPTIMAL from Vulkan 1.2 in the range of the extension it was
	 promoted from, PRESENT_SRC_KHR from the swapchain extension, and the KHR alias of the
	 promoted value."

	<sampleInstance>
	| file parser |
	file := FileSystem memory root / 'vk.xml'.
	file writeStreamDo: [ :stream | stream nextPutAll: self threeBlockRegistry ].
	parser := VkXmlParser new.
	parser parseFile: file.
	^ parser enums at: 'VkImageLayout'
]

{ #category : 'generator' }
VkRegistryExamples class >> threeBlockRegistry [
	"The registry imageLayoutFromThreeBlocks reads, in the shape vk.xml writes each block."

	^ '<registry>
<enums name="VkImageLayout" type="enum"><enum value="0" name="VK_IMAGE_LAYOUT_UNDEFINED"/></enums>
<feature api="vulkan,vulkansc,vulkanbase" name="VK_VERSION_1_2" number="1.2"><require><enum offset="0" extends="VkImageLayout" extnumber="242" name="VK_IMAGE_LAYOUT_DEPTH_ATTACHMENT_OPTIMAL"/></require></feature>
<extensions>
<extension name="VK_KHR_swapchain" number="2" supported="vulkan,vulkansc"><require><enum offset="2" extends="VkImageLayout" name="VK_IMAGE_LAYOUT_PRESENT_SRC_KHR"/></require></extension>
<extension name="VK_KHR_separate_depth_stencil_layouts" number="242" supported="vulkan"><require><enum extends="VkImageLayout" name="VK_IMAGE_LAYOUT_DEPTH_ATTACHMENT_OPTIMAL_KHR" alias="VK_IMAGE_LAYOUT_DEPTH_ATTACHMENT_OPTIMAL"/></require></extension>
</extensions>
</registry>'
]
