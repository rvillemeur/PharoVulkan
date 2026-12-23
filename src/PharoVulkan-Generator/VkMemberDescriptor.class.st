"
I describe one member of a Vulkan structure, or one parameter of a command, as vk.xml declares it.

isPointer is true when a star follows the type. arrayLength is the number of elements of a fixed array, all its dimensions multiplied, or nil. bitWidth is the width of a bitfield, or nil. requiredValue is the name of the only value the member may hold, which vk.xml gives for sType, or nil.
"
Class {
	#name : 'VkMemberDescriptor',
	#superclass : 'Object',
	#instVars : [
		'name',
		'type',
		'isPointer',
		'arrayLength',
		'bitWidth',
		'requiredValue'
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
	text := type , (isPointer ifTrue: [ '*' ] ifFalse: [ '' ]).
	arrayLength ifNotNil: [ text := text , '[' , arrayLength printString , ']' ].
	bitWidth ifNotNil: [ text := text , ':' , bitWidth printString ].
	^ text
]

{ #category : 'accessing' }
VkMemberDescriptor >> isPointer [
    ^ isPointer
]

{ #category : 'accessing' }
VkMemberDescriptor >> isPointer: aValue [
    isPointer := aValue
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
