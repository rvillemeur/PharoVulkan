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
VkRegistryExamples class >> arrayMemberRegistry [
	"The registry structureWithArrayMembers reads."

	^ '<registry><types><type category="struct" name="VkSampleProperties"><member values="VK_STRUCTURE_TYPE_SAMPLE_PROPERTIES"><type>VkStructureType</type> <name>sType</name></member><member><type>void</type>* <name>pNext</name></member><member><type>char</type> <name>deviceName</name>[<enum>VK_MAX_PHYSICAL_DEVICE_NAME_SIZE</enum>]</member><member><type>float</type> <name>blendConstants</name>[4]</member></type></types><enums name="API Constants"><enum value="256" name="VK_MAX_PHYSICAL_DEVICE_NAME_SIZE"/></enums></registry>'
]

{ #category : 'generator' }
VkRegistryExamples class >> commandRegistry [
	"The registry generatorOfACommand reads: a command that takes a handle, one that may be null
	 and a pointer."

	^ '<registry><types><type name="VkResult" category="enum"/><type category="handle"><type>VK_DEFINE_HANDLE</type>(<name>VkQueue</name>)</type><type category="handle"><type>VK_DEFINE_HANDLE</type>(<name>VkFence</name>)</type></types><commands><command><proto><type>VkResult</type> <name>vkQueueSubmit2</name></proto><param><type>VkQueue</type> <name>queue</name></param><param optional="true"><type>uint32_t</type> <name>submitCount</name></param><param>const <type>VkSubmitInfo2</type>* <name>pSubmits</name></param><param optional="true"><type>VkFence</type> <name>fence</name></param></command></commands><enums name="VkResult" type="enum"><enum value="0" name="VK_SUCCESS"/></enums></registry>'
]

{ #category : 'generator' }
VkRegistryExamples class >> constantNamer [
	"One click: what names the constants of a registry whose one enum has an entry for each rule.
	 The Names tab shows the vendor tag of the enum taken off and another vendor's kept, a name
	 that would begin with a digit, and one that would hide the message class."

	<sampleInstance>
	^ VkConstantNamer on: (self parserOf:
			   '<registry><tags><tag name="KHR"/><tag name="EXT"/></tags><enums name="VkSampleTypeKHR" type="enum"><enum value="0" name="VK_SAMPLE_TYPE_OPAQUE_KHR"/><enum value="1" name="VK_SAMPLE_TYPE_2D_KHR"/><enum value="2" name="VK_SAMPLE_TYPE_INHERIT_EXT"/><enum value="3" name="VK_SAMPLE_TYPE_CLASS_KHR"/></enums></registry>')
]

{ #category : 'generator' }
VkRegistryExamples class >> generatorOfACommand [
	"One click: the generator over a registry of one command, declared as vk.xml declares it. The
	 Commands tab says the method of Vk is current."

	<sampleInstance>
	^ VkBindingGenerator on: (self parserOf: self commandRegistry)
]

{ #category : 'generator' }
VkRegistryExamples class >> generatorOfARectangle [
	"One click: the generator over a small registry, before it writes anything. The Structures tab
	 holds the three bound structures of that registry against the image."

	<sampleInstance>
	^ VkBindingGenerator on: (self parserOf: self rectangleRegistry)
]

{ #category : 'generator' }
VkRegistryExamples class >> generatorOfAnEnum [
	"One click: the generator over a registry whose VkImageLayout has three values. The Enums tab
	 counts how far the constants of the image are from it, since the image holds the whole enum."

	<sampleInstance>
	^ VkBindingGenerator on: (self parserOf: self threeBlockRegistry)
]

{ #category : 'generator' }
VkRegistryExamples class >> imageLayoutFromThreeBlocks [
	"One click: VkImageLayout as the parser reads it from a small registry — UNDEFINED from its
	 own block, DEPTH_ATTACHMENT_OPTIMAL from Vulkan 1.2 in the range of the extension it was
	 promoted from, PRESENT_SRC_KHR from the swapchain extension, and the KHR alias of the
	 promoted value."

	<sampleInstance>
	^ (self parserOf: self threeBlockRegistry) enums at: 'VkImageLayout'
]

{ #category : 'generator' }
VkRegistryExamples class >> layoutOfARectangle [
	"One click: the layout calculator over a small registry. The Sizes tab gives sixteen bytes to
	 the rectangle, eight for each structure it holds, and says why the bitfield is refused."

	<sampleInstance>
	^ VkRegistryLayout on: (self parserOf: self rectangleRegistry)
]

{ #category : 'generator' }
VkRegistryExamples class >> parserOf: aRegistryString [
	| file |
	file := FileSystem memory root / 'vk.xml'.
	file writeStreamDo: [ :stream | stream nextPutAll: aRegistryString ].
	^ VkXmlParser new
		  parseFile: file;
		  yourself
]

{ #category : 'generator' }
VkRegistryExamples class >> rectangleRegistry [
	"The registry layoutOfARectangle and generatorOfARectangle read: two structures held by value
	 in a third, and a bitfield, which has no place of its own."

	^ '<registry><types><type category="struct" name="VkOffset2D"><member><type>int32_t</type> <name>x</name></member><member><type>int32_t</type> <name>y</name></member></type><type category="struct" name="VkExtent2D"><member><type>uint32_t</type> <name>width</name></member><member><type>uint32_t</type> <name>height</name></member></type><type category="struct" name="VkRect2D"><member><type>VkOffset2D</type> <name>offset</name></member><member><type>VkExtent2D</type> <name>extent</name></member></type><type category="struct" name="VkSampleMask"><member><type>uint32_t</type> <name>mask</name>:8</member></type></types></registry>'
]

{ #category : 'generator' }
VkRegistryExamples class >> structureWithArrayMembers [
	"One click: a structure as the parser reads it, with the value its sType must hold, a fixed
	 array sized by a number and another sized by a constant of the registry."

	<sampleInstance>
	^ (self parserOf: self arrayMemberRegistry) types at: 'VkSampleProperties'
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
