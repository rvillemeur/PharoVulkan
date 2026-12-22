"
The textured letter F turned so far that the front of its column is a strip two pixels wide, held to one rule: there, a pixel spans more texels than any level above PVCheckerTexture class >> firstUniformLevel holds, so the filter reads the levels the GPU blitted down to the mean and the strip shows PVCheckerTexture class >> meanColour. It is what proves the mip chain is there and is read. A device that could not build the chain holds one level, which hasMipChain reports and the test skips on. Key methods: meanProbePosition, pixelRules, and the class-side exampleTurn and channelTolerance.
"
Class {
	#name : 'PVOffscreenSteepTexturedFScene',
	#superclass : 'PVOffscreenTexturedFScene',
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Scenes'
}

{ #category : 'constants' }
PVOffscreenSteepTexturedFScene class >> channelTolerance [
	"The mean is a blit of blits: every level rounds each channel once, so the rounding of the
	 nine levels and of the filter between two of them adds up."

	^ 12
]

{ #category : 'constants' }
PVOffscreenSteepTexturedFScene class >> exampleTurn [
	"Ninety degrees less one and a half: the front of the column, thirty units wide, then
	 covers two pixels of the example extent, so a pixel spans over a hundred texels and the
	 filter reads the seventh level and below, every one of them uniform."

	^ 88.5 degreesToRadians
]

{ #category : 'probes' }
PVOffscreenSteepTexturedFScene >> meanProbePosition [
	"The middle of the column's front face."

	| column |
	column := PVLetterF columnRectangle.
	^ {
		  column center x asFloat.
		  column center y asFloat.
		  0.0 }
]

{ #category : 'testing' }
PVOffscreenSteepTexturedFScene >> pixelRules [
	^ { (PVPixelRule
		   at: (self pixelCoordinateOfWorldPosition: self meanProbePosition)
		   saying: 'the mean ' , PVCheckerTexture meanColour printString
		   satisfiedBy: [ :pixel |
			   self class isPixel: pixel theColour: PVCheckerTexture meanColour ]) }
]
