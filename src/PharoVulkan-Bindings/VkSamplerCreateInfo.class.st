"
The request vkCreateSampler reads: how a texture is filtered when it is magnified and minified, how the mip levels are blended, what happens to a coordinate outside 0..1 on each axis, and which levels of detail may be used. initializeConstantFields stamps the structure type, the one field fixed by the type. VkSampler class >> handleForCreateInfo: is its writer, and samplerRows is what the Sampler tab reads.
"
Class {
	#name : 'VkSamplerCreateInfo',
	#superclass : 'VkStructure',
	#classVars : [
		'OFFSET_ADDRESSMODEU',
		'OFFSET_ADDRESSMODEV',
		'OFFSET_ADDRESSMODEW',
		'OFFSET_ANISOTROPYENABLE',
		'OFFSET_BORDERCOLOR',
		'OFFSET_COMPAREENABLE',
		'OFFSET_COMPAREOP',
		'OFFSET_FLAGS',
		'OFFSET_MAGFILTER',
		'OFFSET_MAXANISOTROPY',
		'OFFSET_MAXLOD',
		'OFFSET_MINFILTER',
		'OFFSET_MINLOD',
		'OFFSET_MIPLODBIAS',
		'OFFSET_MIPMAPMODE',
		'OFFSET_PNEXT',
		'OFFSET_STYPE',
		'OFFSET_UNNORMALIZEDCOORDINATES'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'field definition' }
VkSamplerCreateInfo class >> fieldsDesc [
	"VkSamplerCreateInfo, read by vkCreateSampler. A chain header and then seventeen four-byte
	 fields, tightly packed from sixteen to eighty: the flags, the two filters and the mipmap
	 mode, the three address modes, the level-of-detail bias, the anisotropy pair, the compare
	 pair, the level-of-detail clamp and the border colour. The enumerations are declared signed,
	 as every other enumeration field here is; the VkBool32 fields are the uint32 they are, and
	 the bias, the anisotropy and the two clamps are floats."

	^ #(
		int32 sType;
		void* pNext;
		uint32 flags;
		int32 magFilter;
		int32 minFilter;
		int32 mipmapMode;
		int32 addressModeU;
		int32 addressModeV;
		int32 addressModeW;
		float mipLodBias;
		uint32 anisotropyEnable;
		float maxAnisotropy;
		uint32 compareEnable;
		int32 compareOp;
		float minLod;
		float maxLod;
		int32 borderColor;
		uint32 unnormalizedCoordinates
	)
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> addressModeU [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_ADDRESSMODEU
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> addressModeU: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_ADDRESSMODEU put: anObject
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> addressModeV [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_ADDRESSMODEV
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> addressModeV: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_ADDRESSMODEV put: anObject
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> addressModeW [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_ADDRESSMODEW
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> addressModeW: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_ADDRESSMODEW put: anObject
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> anisotropyEnable [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_ANISOTROPYENABLE
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> anisotropyEnable: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_ANISOTROPYENABLE put: anObject
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> borderColor [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_BORDERCOLOR
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> borderColor: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_BORDERCOLOR put: anObject
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> compareEnable [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_COMPAREENABLE
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> compareEnable: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_COMPAREENABLE put: anObject
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> compareOp [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_COMPAREOP
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> compareOp: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_COMPAREOP put: anObject
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> flags [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_FLAGS
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> flags: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_FLAGS put: anObject
]

{ #category : 'initialization' }
VkSamplerCreateInfo >> initializeConstantFields [
	"Only the structure type is fixed by the type. Every filter, mode and clamp is the caller's
	 choice, so a fresh block leaves them zero."

	self sType: VkStructureType samplerCreateInfo
]

{ #category : 'inspector' }
VkSamplerCreateInfo >> inspectorSampler: aBuilder [
	"How this block asks the sampler to filter, blend mip levels and treat a coordinate past an
	 edge, read back through its accessors so opening the tab cannot change it."

	<inspectorPresentationOrder: 30 title: 'Sampler'>
	^ PVFactRow
		  tableOf: (self samplerRows collect: [ :each |
				   PVFactRow name: each key value: each value asString ])
		  nameColumn: 'Property'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> magFilter [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_MAGFILTER
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> magFilter: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_MAGFILTER put: anObject
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> maxAnisotropy [
	"This method was automatically generated"
	^handle floatAt: OFFSET_MAXANISOTROPY
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> maxAnisotropy: anObject [
	"This method was automatically generated"
	handle floatAt: OFFSET_MAXANISOTROPY put: anObject
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> maxLod [
	"This method was automatically generated"
	^handle floatAt: OFFSET_MAXLOD
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> maxLod: anObject [
	"This method was automatically generated"
	handle floatAt: OFFSET_MAXLOD put: anObject
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> minFilter [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_MINFILTER
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> minFilter: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_MINFILTER put: anObject
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> minLod [
	"This method was automatically generated"
	^handle floatAt: OFFSET_MINLOD
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> minLod: anObject [
	"This method was automatically generated"
	handle floatAt: OFFSET_MINLOD put: anObject
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> mipLodBias [
	"This method was automatically generated"
	^handle floatAt: OFFSET_MIPLODBIAS
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> mipLodBias: anObject [
	"This method was automatically generated"
	handle floatAt: OFFSET_MIPLODBIAS put: anObject
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> mipmapMode [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_MIPMAPMODE
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> mipmapMode: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_MIPMAPMODE put: anObject
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> pNext [
	"This method was automatically generated"
	^ExternalData fromHandle: (handle pointerAt: OFFSET_PNEXT) type: ExternalType void asPointerType
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> pNext: anObject [
	"This method was automatically generated"
	handle pointerAt: OFFSET_PNEXT put: anObject getHandle.
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> sType [
	"This method was automatically generated"
	^handle signedLongAt: OFFSET_STYPE
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> sType: anObject [
	"This method was automatically generated"
	handle signedLongAt: OFFSET_STYPE put: anObject
]

{ #category : 'accessing' }
VkSamplerCreateInfo >> samplerRows [
	"What this block asks of a sampler, each enumeration named by the class that owns its
	 constants and the level-of-detail clamp written as a range. Built fresh over read values,
	 so reading the rows cannot change the block."

	^ {
		  ('Magnification' -> (VkFilter nameForValue: self magFilter)).
		  ('Minification' -> (VkFilter nameForValue: self minFilter)).
		  ('Mipmap mode' -> (VkSamplerMipmapMode nameForValue: self mipmapMode)).
		  ('Address U' -> (VkSamplerAddressMode nameForValue: self addressModeU)).
		  ('Address V' -> (VkSamplerAddressMode nameForValue: self addressModeV)).
		  ('Address W' -> (VkSamplerAddressMode nameForValue: self addressModeW)).
		  ('Level of detail' -> (self minLod printString , ' to ' , self maxLod printString)) }
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> unnormalizedCoordinates [
	"This method was automatically generated"
	^handle unsignedLongAt: OFFSET_UNNORMALIZEDCOORDINATES
]

{ #category : 'accessing - structure variables' }
VkSamplerCreateInfo >> unnormalizedCoordinates: anObject [
	"This method was automatically generated"
	handle unsignedLongAt: OFFSET_UNNORMALIZEDCOORDINATES put: anObject
]
