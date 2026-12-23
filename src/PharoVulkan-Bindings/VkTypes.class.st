"
The fixed arrays the structures hold, one variable each, named after its element and its length: Float_4 is four floats and VkOffset3D_2 two VkOffset3D. VkStructure subclasses name them in their fieldsDesc.

VkBindingGenerator adds a variable where a structure needs one and writes the initialize method that fills them all.
"
Class {
	#name : 'VkTypes',
	#superclass : 'SharedPool',
	#classVars : [
		'Float_2',
		'Float_4',
		'Uint32_2',
		'Uint32_3',
		'Uint8_16',
		'Uint8_256',
		'VkOffset3D_2'
	],
	#category : 'PharoVulkan-Bindings-Bindings',
	#package : 'PharoVulkan-Bindings',
	#tag : 'Bindings'
}

{ #category : 'generated' }
VkTypes class >> initialize [
	"The fixed arrays the structures hold, each named after its element and its length."

	Float_2 := FFIArray ofType: #float size: 2.
	Float_4 := FFIArray ofType: #float size: 4.
	Uint32_2 := FFIArray ofType: #uint32 size: 2.
	Uint32_3 := FFIArray ofType: #uint32 size: 3.
	Uint8_16 := FFIArray ofType: #uint8 size: 16.
	Uint8_256 := FFIArray ofType: #uint8 size: 256.
	VkOffset3D_2 := FFIArray ofType: VkOffset3D size: 2
]
