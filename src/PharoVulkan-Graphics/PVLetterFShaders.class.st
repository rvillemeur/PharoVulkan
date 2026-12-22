"
The one place the coloured letter F's DSL-written shaders are named. `vertexShaderBytes` and `fragmentShaderBytes` compile the `PVKernelExamples` methods that stand in for the GLSL pair of the WebGL fundamentals lesson on orthographic projection.

The vertex half takes a three-dimensional position and the colour of the face the vertex belongs to, places the position with the matrix the frame pushes, and hands the colour on unchanged; the fragment half writes that colour opaque. Nothing is lit and nothing is mixed in, which is what lets a probe in the offscreen gate read back which face a pixel came from.

Two scenes draw with them — one into a window, one into a readable target — and both ask here, so the picture the pixel tests check is compiled from the same source as the picture the window shows.
"
Class {
	#name : 'PVLetterFShaders',
	#superclass : 'Object',
	#category : 'PharoVulkan-Graphics-Shaders',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Shaders'
}

{ #category : 'compiling' }
PVLetterFShaders class >> fragmentShaderBytes [
	^ PVKernelCompiler compileMethod: PVKernelExamples >> #letterFFragment:
]

{ #category : 'inspector' }
PVLetterFShaders class >> inspectorShaders: aBuilder [
	"What each half of the pair declares, compiled on the spot and read from the modules. The
	 rows come from shaderRows, which asks the real modules and mutates nothing."

	<inspectorPresentationOrder: 10 title: 'Shaders'>
	^ PVFactRow
		  tableOf: self shaderRows
		  nameColumn: 'Fact'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'reporting' }
PVLetterFShaders class >> shaderRows [
	"What the pair really declares, read from the modules themselves rather than from the
	 pragmas: how many variables each half holds in each storage class, and how large each
	 module is. A reader comparing the two sees which half the matrix is pushed into."

	| vertex fragment |
	vertex := PVSpirvValidator on: self vertexShaderBytes.
	fragment := PVSpirvValidator on: self fragmentShaderBytes.
	^ {
		  (PVFactRow
			   name: 'Vertex inputs'
			   value:
				   (vertex variableCountInStorageClass: SpvStorageClass input)
					   printString).
		  (PVFactRow
			   name: 'Vertex outputs'
			   value:
				   (vertex variableCountInStorageClass: SpvStorageClass output)
					   printString).
		  (PVFactRow
			   name: 'Pushed blocks'
			   value: (vertex variableCountInStorageClass:
					    SpvStorageClass pushConstant) printString).
		  (PVFactRow
			   name: 'Vertex bytes'
			   value: self vertexShaderBytes size printString).
		  (PVFactRow
			   name: 'Fragment inputs'
			   value:
				   (fragment variableCountInStorageClass: SpvStorageClass input)
					   printString).
		  (PVFactRow
			   name: 'Fragment outputs'
			   value:
				   (fragment variableCountInStorageClass: SpvStorageClass output)
					   printString).
		  (PVFactRow
			   name: 'Fragment bytes'
			   value: self fragmentShaderBytes size printString) }
]

{ #category : 'compiling' }
PVLetterFShaders class >> vertexShaderBytes [
	^ PVKernelCompiler compileMethod:
		  PVKernelExamples >> #letterFVertex:colour:mvp:
]
