"
Examples of what the scenes draw, each a PVDrawing: the hello triangle and the letter F, coloured and lit. Every one is pure object memory — no device is created and no window opens — so a click costs nothing and frees nothing, and the Drawing tab shows the shader pair, the vertex and byte counts and whether depth is asked for.
"
Class {
	#name : 'PVDrawingExamples',
	#superclass : 'Object',
	#category : 'PharoVulkan-Examples-Graphics',
	#package : 'PharoVulkan-Examples',
	#tag : 'Graphics'
}

{ #category : 'examples' }
PVDrawingExamples class >> checkerTexture [
	"One click: the checkerboard the textured letter F is drawn with. The Texture tab states its
	 squares, its colours and the mean its mip chain tends to; the Picture tab shows it."

	<sampleInstance>
	^ PVCheckerTexture new
]

{ #category : 'examples' }
PVDrawingExamples class >> colouredF [
	"One click: the solid letter F, a colour per face, which asks for depth and pushes a matrix.
	 Pure object memory."

	<sampleInstance>
	^ PVColouredFDrawing new
]

{ #category : 'descriptors' }
PVDrawingExamples class >> descriptorsOfTheColouredF [
	"One click: what a drawing that samples nothing hands its scene: no set layout and nothing
	 to bind."

	<sampleInstance>
	^ PVColouredFDrawing new descriptorsOn: nil
]

{ #category : 'examples' }
PVDrawingExamples class >> letterCircle [
	"One click: five lit letters on a circle, drawn with one instanced draw. The Circle tab says
	 where each stands and how it is turned. Pure object memory."

	<sampleInstance>
	^ PVLetterCircleDrawing new
]

{ #category : 'examples' }
PVDrawingExamples class >> litF [
	"One click: the solid letter F under one directional light, which pushes two matrices and
	 reads nine floats a vertex. The Light tab shows how bright its front is at each turn. Pure
	 object memory."

	<sampleInstance>
	^ PVLitFDrawing new
]

{ #category : 'examples' }
PVDrawingExamples class >> texturedF [
	"One click: the solid letter F with a checkerboard on every face, which asks for depth,
	 pushes a matrix and reads five floats a vertex. Pure object memory; the Shaders tab of its
	 pair compiles both halves."

	<sampleInstance>
	^ PVTexturedFDrawing new
]

{ #category : 'examples' }
PVDrawingExamples class >> triangle [
	"One click: the hello triangle, three vertices of a position and a colour, flat. Pure object
	 memory."

	<sampleInstance>
	^ PVTriangleDrawing new
]

{ #category : 'examples' }
PVDrawingExamples class >> turningLetterCircle [
	"One click: the circle of lit letters with each letter turning at its own speed. The Circle
	 tab says where each starts. Pure object memory."

	<sampleInstance>
	^ PVTurningLetterCircleDrawing new
]
