"
The one place the lit letter F's DSL-written shaders are named. vertexShaderBytes and fragmentShaderBytes compile the PVKernelExamples methods litFVertex:normal:colour:mvp:world: and litFFragment:colour:.

It inherits from PVLetterFShaders the three-component position and the colour of a face. Between the two a vertex carries the normal of its face, and the frame pushes a second matrix, the turn alone, which turns the normals while the light stays where it is.

The light is one direction, lightDirection, and an unlit face keeps ambientBrightness of its colour. brightnessOfNormal: is the same sum the fragment half does, for the pixel rules that predict what it paints; a test holds these figures to the literals of the kernel.
"
Class {
	#name : 'PVLitFShaders',
	#superclass : 'PVLetterFShaders',
	#category : 'PharoVulkan-Graphics-Shaders',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Shaders'
}

{ #category : 'light' }
PVLitFShaders class >> ambientBrightness [
	"The part of its colour a face keeps where the light does not reach it."

	^ 0.2
]

{ #category : 'vertex layout' }
PVLitFShaders class >> attributeComponents [
	"The position, the normal of the face, then its colour."

	^ {
		  self positionComponents.
		  self normalComponents.
		  self colourComponents }
]

{ #category : 'light' }
PVLitFShaders class >> brightnessOfNormal: aVector [
	"How much of its colour a face shows when its turned, unit normal is aVector: the ambient
	 part, and the rest in proportion to the cosine of the angle to the light. A face turned
	 away has a negative cosine and gets the ambient part alone."

	| cosine |
	cosine := (aVector with: self lightDirection collect: [ :a :b | a * b ]) sum.
	^ self ambientBrightness + (1.0 - self ambientBrightness * (cosine max: 0.0))
]

{ #category : 'compiling' }
PVLitFShaders class >> fragmentShaderBytes [
	^ PVKernelCompiler compileMethod: PVKernelExamples >> #litFFragment:colour:
]

{ #category : 'light' }
PVLitFShaders class >> lightDirection [
	"The unit vector from the letter towards the light: beside the viewer, to the left, and
	 level, since the letter turns about y and never shows its top or its bottom. The fragment
	 half holds the same figures as literals."

	^ #( -0.6 0.0 -0.8 )
]

{ #category : 'vertex layout' }
PVLitFShaders class >> normalComponents [
	"Three floats: the unit vector that points out of the face, in the letter's own space."

	^ 3
]

{ #category : 'vertex layout' }
PVLitFShaders class >> pushConstantByteCount [
	"Two matrices, the one that places a vertex and the one that turns its normal. The 128 bytes
	 they take are the smallest limit Vulkan lets a device set, so nothing more can be pushed
	 on every device."

	^ 2 * PVMat4 byteCount
]

{ #category : 'reporting' }
PVLitFShaders class >> shaderRows [
	"The rows the coloured pair reports, then the light: where it stands, what an unlit face
	 keeps, and how much of its colour the front of the letter shows seen square on."

	^ super shaderRows , {
		  (PVFactRow name: 'Pushed bytes' value: self pushConstantByteCount printString).
		  (PVFactRow name: 'Towards the light' value: self lightDirection printString).
		  (PVFactRow name: 'Unlit brightness' value: self ambientBrightness printString).
		  (PVFactRow
			   name: 'Front brightness'
			   value: ((self brightnessOfNormal: PVLetterF new faces first normal) roundTo: 0.01)
					   printString) }
]

{ #category : 'compiling' }
PVLitFShaders class >> vertexShaderBytes [
	^ PVKernelCompiler compileMethod:
		  PVKernelExamples >> #litFVertex:normal:colour:mvp:world:
]
