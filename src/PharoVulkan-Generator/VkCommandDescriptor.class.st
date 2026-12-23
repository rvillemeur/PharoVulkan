"
Describes one Vulkan command as parsed from vk.xml: its name, the type it returns and, in params, one VkMemberDescriptor an argument, in the order of the C declaration.
"
Class {
	#name : 'VkCommandDescriptor',
	#superclass : 'Object',
	#instVars : [
		'name',
		'returnType',
		'params'
	],
	#category : 'PharoVulkan-Generator-Vulkan',
	#package : 'PharoVulkan-Generator',
	#tag : 'Vulkan'
}

{ #category : 'accessing' }
VkCommandDescriptor >> name [
    ^ name
]

{ #category : 'accessing' }
VkCommandDescriptor >> name: aValue [
    name := aValue
]

{ #category : 'accessing' }
VkCommandDescriptor >> params [
    ^ params
]

{ #category : 'accessing' }
VkCommandDescriptor >> params: aValue [
    params := aValue
]

{ #category : 'accessing' }
VkCommandDescriptor >> returnType [
    ^ returnType
]

{ #category : 'accessing' }
VkCommandDescriptor >> returnType: aValue [
    returnType := aValue
]
