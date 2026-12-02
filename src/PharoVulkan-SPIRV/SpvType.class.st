"
Abstract base for SPIR-V type declarations. Each concrete subclass knows its
deduplication key and how to encode itself as an OpType* instruction.
Key methods: id, key (abstract), instruction (abstract), encodeInto:.
"
Class {
	#name : 'SpvType',
	#superclass : 'Object',
	#instVars : [
		'id',
		'module'
	],
	#category : 'PharoVulkan-SPIRV-Types',
	#package : 'PharoVulkan-SPIRV',
	#tag : 'Types'
}

{ #category : 'accessing' }
SpvType >> id [     ^ id
]

{ #category : 'accessing' }
SpvType >> id: x [  id := x
]

{ #category : 'encoding' }
SpvType >> instruction [ ^ self subclassResponsibility
]

{ #category : 'accessing' }
SpvType >> key [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
SpvType >> module [
	"The module I was interned in. My id is only meaningful there, and the registry of that
	 module is what hands me back for a second request of my shape."

	<archRelation: #one to: #SpvModule>
	^ module
]

{ #category : 'accessing' }
SpvType >> module: m [  module := m
]
