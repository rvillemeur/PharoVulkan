"
The shader pair of the circle of lit letters. The fragment half is the lit F's, and so are the attributes of a vertex; what differs is the vertex half, the PVKernelExamples method placedLitFVertex:normal:colour:place:heading:viewProjection:, which reads two more attributes that move on once a letter, instanceComponents, and the camera's matrix from a uniform buffer. Nothing is pushed.
"
Class {
	#name : 'PVPlacedLitFShaders',
	#superclass : 'PVLitFShaders',
	#category : 'PharoVulkan-Examples-Shaders',
	#package : 'PharoVulkan-Examples',
	#tag : 'Shaders'
}

{ #category : 'vertex layout' }
PVPlacedLitFShaders class >> headingComponents [
	"Two floats: the cosine and the sine of the letter's turn about y."

	^ 2
]

{ #category : 'vertex layout' }
PVPlacedLitFShaders class >> instanceComponents [
	"Where the letter stands, then which way it is turned."

	^ {
		  self positionComponents.
		  self headingComponents }
]

{ #category : 'vertex layout' }
PVPlacedLitFShaders class >> pushConstantByteCount [
	"The camera's matrix comes from a uniform buffer and the letter's turn from its instance, so
	 nothing is left to push."

	^ 0
]

{ #category : 'reporting' }
PVPlacedLitFShaders class >> shaderRows [
	"The rows of the lit pair, then what this one reads besides: the floats of a letter and the
	 uniform blocks."

	^ super shaderRows , {
		  (PVFactRow name: 'Floats a letter' value: self instanceComponents sum printString).
		  (PVFactRow
			   name: 'Uniform blocks'
			   value: ((PVSpirvValidator on: self vertexShaderBytes)
					    variableCountInStorageClass: SpvStorageClass uniform) printString) }
]

{ #category : 'compiling' }
PVPlacedLitFShaders class >> vertexShaderBytes [
	^ PVKernelCompiler compileMethod: PVKernelExamples
		  >> #placedLitFVertex:normal:colour:place:heading:viewProjection:
]
