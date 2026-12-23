"
I describe one Vulkan type as vk.xml declares it.

category is a Symbol: #struct, #union, #handle, #enum, #bitmask, #basetype or #funcpointer. members is an OrderedCollection of VkMemberDescriptor. baseType is the name of the type a typedef stands for, VkFlags64 for VkAccessFlags2, or nil.
"
Class {
	#name : 'VkTypeDescriptor',
	#superclass : 'Object',
	#instVars : [
		'name',
		'category',
		'members',
		'requires',
		'alias',
		'baseType'
	],
	#category : 'PharoVulkan-Generator-Vulkan',
	#package : 'PharoVulkan-Generator',
	#tag : 'Vulkan'
}

{ #category : 'accessing' }
VkTypeDescriptor >> alias [
    ^ alias
]

{ #category : 'accessing' }
VkTypeDescriptor >> alias: aValue [
    alias := aValue
]

{ #category : 'accessing' }
VkTypeDescriptor >> baseType [
	^ baseType
]

{ #category : 'accessing' }
VkTypeDescriptor >> baseType: aValue [
	baseType := aValue
]

{ #category : 'accessing' }
VkTypeDescriptor >> category [
    ^ category
]

{ #category : 'accessing' }
VkTypeDescriptor >> category: aValue [
    category := aValue
]

{ #category : 'inspecting' }
VkTypeDescriptor >> inspectorMembers: aBuilder [
	"The members of the structure, in the order C lays them out, each with its declaration."

	<inspectorPresentationOrder: 30 title: 'Members'>
	^ PVFactRow
		  tableOf: self memberRows
		  nameColumn: 'Member'
		  valueColumn: 'Declaration'
		  in: aBuilder
]

{ #category : 'inspecting' }
VkTypeDescriptor >> memberRows [
	^ members asArray collect: [ :each | PVFactRow name: each name value: each declaration ]
]

{ #category : 'accessing' }
VkTypeDescriptor >> members [
    ^ members
]

{ #category : 'accessing' }
VkTypeDescriptor >> members: aValue [
    members := aValue
]

{ #category : 'accessing' }
VkTypeDescriptor >> name [
    ^ name
]

{ #category : 'accessing' }
VkTypeDescriptor >> name: aValue [
    name := aValue
]

{ #category : 'accessing' }
VkTypeDescriptor >> requires [
    ^ requires
]

{ #category : 'accessing' }
VkTypeDescriptor >> requires: aValue [
    requires := aValue
]
