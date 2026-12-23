"
I describe one member of a Vulkan structure, or one parameter of a command, as vk.xml declares it.

pointerDepth is the number of stars that follow the type. arrayLength is the number of elements of a fixed array, all its dimensions multiplied, or nil. bitWidth is the width of a bitfield, or nil. requiredValue is the name of the only value the member may hold, which vk.xml gives for sType, or nil. isOptional says whether it may be null or zero.
"
Class {
	#name : 'VkMemberDescriptor',
	#superclass : 'Object',
	#instVars : [
		'name',
		'type',
		'pointerDepth',
		'arrayLength',
		'bitWidth',
		'requiredValue',
		'isOptional'
	],
	#category : 'PharoVulkan-Generator-Vulkan',
	#package : 'PharoVulkan-Generator',
	#tag : 'Vulkan'
}

{ #category : 'accessing' }
VkMemberDescriptor >> arrayLength [
	^ arrayLength
]

{ #category : 'accessing' }
VkMemberDescriptor >> arrayLength: aValue [
	arrayLength := aValue
]

{ #category : 'accessing' }
VkMemberDescriptor >> bitWidth [
	^ bitWidth
]

{ #category : 'accessing' }
VkMemberDescriptor >> bitWidth: aValue [
	bitWidth := aValue
]

{ #category : 'inspecting' }
VkMemberDescriptor >> declaration [
	"The type as C writes it around the name: float[4], void*, uint32_t:8."

	| text |
	text := type , (String new: pointerDepth withAll: $*).
	arrayLength ifNotNil: [ text := text , '[' , arrayLength printString , ']' ].
	bitWidth ifNotNil: [ text := text , ':' , bitWidth printString ].
	^ text
]

{ #category : 'testing' }
VkMemberDescriptor >> isOptional [
	"True of an argument that may be null or zero, which is what vk.xml says of a handle nobody
	 has to give."

	^ isOptional
]

{ #category : 'accessing' }
VkMemberDescriptor >> isOptional: aBoolean [
	isOptional := aBoolean
]

{ #category : 'testing' }
VkMemberDescriptor >> isPointer [
	^ pointerDepth > 0
]

{ #category : 'testing' }
VkMemberDescriptor >> isStructureType [
	"True of the sType member a structure of a pNext chain begins with."

	^ name = 'sType'
]

{ #category : 'accessing' }
VkMemberDescriptor >> name [
    ^ name
]

{ #category : 'accessing' }
VkMemberDescriptor >> name: aValue [
    name := aValue
]

{ #category : 'accessing' }
VkMemberDescriptor >> pointerDepth [
	^ pointerDepth
]

{ #category : 'accessing' }
VkMemberDescriptor >> pointerDepth: aValue [
	pointerDepth := aValue
]

{ #category : 'accessing' }
VkMemberDescriptor >> requiredValue [
	^ requiredValue
]

{ #category : 'accessing' }
VkMemberDescriptor >> requiredValue: aValue [
	requiredValue := aValue
]

{ #category : 'accessing' }
VkMemberDescriptor >> type [
    ^ type
]

{ #category : 'accessing' }
VkMemberDescriptor >> type: aValue [
    type := aValue
]
