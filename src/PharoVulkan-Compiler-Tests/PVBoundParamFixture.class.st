"
A shader whose uniform matrix sits in a set and at a binding with different numbers. The kernels of PVKernelExamples bind theirs at the same number of both, so only this one shows whether the set was read for the binding. Nobody should run it.
"
Class {
	#name : 'PVBoundParamFixture',
	#superclass : 'Object',
	#category : 'PharoVulkan-Compiler-Tests-Fixtures',
	#package : 'PharoVulkan-Compiler-Tests',
	#tag : 'Fixtures'
}

{ #category : 'constants' }
PVBoundParamFixture class >> matrixBinding [
	^ 3
]

{ #category : 'constants' }
PVBoundParamFixture class >> matrixSet [
	^ 1
]

{ #category : 'shaders' }
PVBoundParamFixture >> position: aPosition matrix: aMatrix [
	<gpu>
	<param: #vec3 named: #aPosition>
	<uniform: #mat4 named: #aMatrix set: #matrixSet binding: #matrixBinding>
	^ aMatrix
]
