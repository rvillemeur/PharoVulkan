"
The one place the hello triangle's DSL-written shaders are named. `vertexShaderBytes` and `fragmentShaderBytes` compile the `PVKernelExamples` methods that stand in for the GLSL vertex and fragment shaders of the usual hello-triangle tutorial.

Two scenes draw with them — `PVGlslTriangleScene` into a window and `PVGlslOffscreenTriangleScene` into a readable target — and both delegate here, so the picture the pixel tests check is compiled from the same source as the picture the window shows.
"
Class {
	#name : 'PVGlslTriangleShaders',
	#superclass : 'Object',
	#category : 'PharoVulkan-Graphics-Shaders',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Shaders'
}

{ #category : 'vertex layout' }
PVGlslTriangleShaders class >> attributeComponents [
	"How many floats each attribute of a vertex holds, in the order the vertex half reads them:
	 the position, then the vertex colour. The pipeline lays a vertex out from this alone."

	^ {
		  self positionComponents.
		  self colourComponents }
]

{ #category : 'vertex layout' }
PVGlslTriangleShaders class >> colourComponents [
	"Three floats: a vertex colour arrives as red, green and blue, and the fragment half makes
	 it opaque itself rather than reading an alpha no vertex carries."

	^ 3
]

{ #category : 'compiling' }
PVGlslTriangleShaders class >> fragmentShaderBytes [
	^ PVKernelCompiler compileMethod: (PVKernelExamples >> #glslTriFragment:)
]

{ #category : 'vertex layout' }
PVGlslTriangleShaders class >> instanceComponents [
	"No attribute belongs to an instance: one triangle is drawn."

	^ #(  )
]

{ #category : 'vertex layout' }
PVGlslTriangleShaders class >> positionComponents [
	"Two floats: the triangle is flat, so its vertices carry a place on the screen and no
	 depth."

	^ 2
]

{ #category : 'vertex layout' }
PVGlslTriangleShaders class >> pushConstantByteCount [
	"Nothing is pushed: the triangle's vertices arrive already in clip space, so neither half
	 reads a matrix and the pipeline layout declares no range."

	^ 0
]

{ #category : 'compiling' }
PVGlslTriangleShaders class >> vertexShaderBytes [
	^ PVKernelCompiler compileMethod: (PVKernelExamples >> #glslTriVertex:color:)
]

{ #category : 'constants' }
PVGlslTriangleShaders class >> whiteMixFactor [
	"How much white the fragment shader mixes into the interpolated vertex colour. It is the
	 factor PVKernelExamples >> glslTriFragment: passes to mix:factor:, and
	 PVGraphicsTest >> testGlslWhiteMixFactorIsTheOneItsShaderSourceUses ties this constant to
	 that literal, so the pixel comparison cannot keep claiming a mix the shader stopped doing."

	^ 0.5
]
