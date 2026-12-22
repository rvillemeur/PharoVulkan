"
The one place the textured letter F's DSL-written shaders are named. vertexShaderBytes and fragmentShaderBytes compile the PVKernelExamples methods texturedFVertex:uv:mvp: and texturedFFragment:checker:, which stand in for the GLSL pair of the WebGL fundamentals lesson on textures.

It inherits from PVLetterFShaders what the two pairs share: a three-component position and one matrix pushed into the vertex stage. What differs is the attribute after the position, a texture coordinate of two components rather than a colour of three, and the checkerboard the fragment half samples through a combined image sampler, at the set and binding checkerSet and checkerBinding name. shaderRows adds the count of sampled textures the fragment module declares.
"
Class {
	#name : 'PVTexturedFShaders',
	#superclass : 'PVLetterFShaders',
	#category : 'PharoVulkan-Graphics-Shaders',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Shaders'
}

{ #category : 'descriptors' }
PVTexturedFShaders class >> checkerBinding [
	"The binding within that set, as the fragment half's pragma names it."

	^ PVKernelExamples checkerBinding
]

{ #category : 'descriptors' }
PVTexturedFShaders class >> checkerSet [
	"The descriptor set the fragment half reads the checkerboard from, as its pragma names it."

	^ PVKernelExamples checkerSet
]

{ #category : 'vertex layout' }
PVTexturedFShaders class >> colourComponents [
	"This pair carries no colour: the attribute after the position is the texture coordinate,
	 which secondAttributeComponents answers. Refused rather than inherited, because the
	 coloured pair's three floats would describe a vertex this pair never reads."

	^ self shouldNotImplement
]

{ #category : 'compiling' }
PVTexturedFShaders class >> fragmentShaderBytes [
	^ PVKernelCompiler compileMethod: PVKernelExamples >> #texturedFFragment:checker:
]

{ #category : 'vertex layout' }
PVTexturedFShaders class >> secondAttributeComponents [
	"The attribute after the position is the texture coordinate in this pair."

	^ self textureCoordinateComponents
]

{ #category : 'reporting' }
PVTexturedFShaders class >> shaderRows [
	"The rows the coloured pair reports, and how many sampled textures the fragment module
	 really declares, read from the module."

	^ super shaderRows , { (PVFactRow
		   name: 'Sampled textures'
		   value: ((PVSpirvValidator on: self fragmentShaderBytes)
				    variableCountInStorageClass: SpvStorageClass uniformConstant)
				   printString) }
]

{ #category : 'vertex layout' }
PVTexturedFShaders class >> textureCoordinateComponents [
	"Two floats: the point of the checkerboard a vertex falls on, u across and v down."

	^ 2
]

{ #category : 'compiling' }
PVTexturedFShaders class >> vertexShaderBytes [
	^ PVKernelCompiler compileMethod: PVKernelExamples >> #texturedFVertex:uv:mvp:
]
