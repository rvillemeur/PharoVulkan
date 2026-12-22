"
The texture the textured letter F is drawn with: a checkerboard of 8 by 8 squares of 32 texels, 256 texels a side, built in Pharo rather than read from a file. The light colour is in the corner square and the colour alternates along both axes; the dark colour is the lesson's. Its format is linear, so the mean of two texels is their arithmetic mean, and meanColour and firstUniformLevel say what the levels a box-filtered chain makes tend to. Key methods: bytes, the full-size level as the upload writes it; texelAt:, a texel of that level; colourAtUV: and squareAtUV:, what a probe at a texture coordinate predicts.
"
Class {
	#name : 'PVCheckerTexture',
	#superclass : 'Object',
	#instVars : [
		'bytes'
	],
	#category : 'PharoVulkan-Graphics-Drawings',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Drawings'
}

{ #category : 'constants' }
PVCheckerTexture class >> bytesPerTexel [
	"Red, green, blue and alpha, one byte each, which is what the format stores."

	^ 4
]

{ #category : 'constants' }
PVCheckerTexture class >> darkColour [
	"Red, green and blue in 0 to 255 of the other squares: the colour of the lesson this
	 texture follows."

	^ #( 200 70 120 )
]

{ #category : 'geometry' }
PVCheckerTexture class >> extent [
	^ (self squaresPerSide * self squareSide) asPoint
]

{ #category : 'geometry' }
PVCheckerTexture class >> firstUniformLevel [
	"The first level whose every texel averages two squares a side, so holds as many light
	 squares as dark ones. A square is halved to one texel at the level numbered by the bit
	 length of its side less one, and the next level averages squares in pairs."

	^ self squareSide highBit
]

{ #category : 'accessing' }
PVCheckerTexture class >> format [
	"A linear format, not sRGB, so the mean of two texels is their arithmetic mean and Pharo can
	 predict the colour of a level the blits made."

	^ VkFormat r8g8b8a8Unorm
]

{ #category : 'geometry' }
PVCheckerTexture class >> levelCount [
	"The length of the full chain, which a device that can filter the format linearly builds."

	^ VkImage mipLevelsForExtent: self extent
]

{ #category : 'constants' }
PVCheckerTexture class >> lightColour [
	"Red, green and blue in 0 to 255 of the squares the corner square at (0, 0) belongs to."

	^ #( 230 230 230 )
]

{ #category : 'geometry' }
PVCheckerTexture class >> meanColour [
	"What every texel of the first uniform level and every level below it holds: the arithmetic
	 mean of the two colours, which a linear format lets a blit compute exactly. The two colours
	 differ by an even amount in every channel, so the mean is whole."

	^ self lightColour with: self darkColour collect: [ :light :dark |
		  light + dark // 2 ]
]

{ #category : 'constants' }
PVCheckerTexture class >> opaque [
	"The alpha every texel carries: nothing here is blended, so every texel is opaque."

	^ 255
]

{ #category : 'constants' }
PVCheckerTexture class >> squareSide [
	"Texels a side of one square. A power of two, so the chain halves a square to exactly one
	 texel and the next level averages squares whole."

	^ 32
]

{ #category : 'constants' }
PVCheckerTexture class >> squaresPerSide [
	^ 8
]

{ #category : 'private' }
PVCheckerTexture >> buildBytes [
	| out extent |
	extent := self class extent.
	out := ByteArray new: extent x * extent y * self class bytesPerTexel.
	0 to: extent y - 1 do: [ :row |
		0 to: extent x - 1 do: [ :column |
			out
				replaceFrom: row * extent x + column * self class bytesPerTexel + 1
				to: row * extent x + column + 1 * self class bytesPerTexel
				with: (self texelAt: column @ row) ] ].
	^ out
]

{ #category : 'accessing' }
PVCheckerTexture >> bytes [
	"The full-size level as the upload writes it: rows from the top, texels left to right, red
	 first. Built once, on first asking."

	^ bytes ifNil: [ bytes := self buildBytes ]
]

{ #category : 'sampling' }
PVCheckerTexture >> colourAtUV: aPoint [
	"Red, green and blue of the full-size level at a texture coordinate, which is what a probe
	 seen straight on is held to."

	^ self colourOfSquare: (self squareAtUV: aPoint)
]

{ #category : 'sampling' }
PVCheckerTexture >> colourOfSquare: aPoint [
	"A square is light when its column and row add up to an even number, so the corner square
	 is light and the colour alternates along both axes."

	^ (aPoint x + aPoint y) even
		  ifTrue: [ self class lightColour ]
		  ifFalse: [ self class darkColour ]
]

{ #category : 'inspector' }
PVCheckerTexture >> inspectorPicture: aBuilder [
	<inspectorPresentationOrder: 20 title: 'Picture'>
	^ aBuilder newImage image: self picture
]

{ #category : 'inspector' }
PVCheckerTexture >> inspectorTexture: aBuilder [
	"What the checker is and what its chain tends to, read from the class side the texels are
	 built from."

	<inspectorPresentationOrder: 10 title: 'Texture'>
	^ PVFactRow
		  tableOf: (self textureRows collect: [ :each |
				   PVFactRow name: each key value: each value printString ])
		  nameColumn: 'Property'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'inspector' }
PVCheckerTexture >> picture [
	"The full-size level as a Form, each pixel read from the texel it stands for, so the picture
	 cannot show a pattern the bytes do not hold."

	| form |
	form := Form extent: self class extent depth: 32.
	0 to: self class extent y - 1 do: [ :row |
		0 to: self class extent x - 1 do: [ :column |
			| texel |
			texel := self texelAt: column @ row.
			form
				colorAt: column @ row
				put: (Color r: texel first g: texel second b: texel third range: 255) ] ].
	^ form
]

{ #category : 'sampling' }
PVCheckerTexture >> sampleAt: aPoint [
	"What the fragment shader's sample of the checkerboard answers at a texture coordinate, at
	 the full-size level: red, green, blue and alpha between 0 and 1. The shader is written in
	 Pharo and sends this selector to its texture; this is the Pharo side of that send, nearest
	 rather than filtered, which is what a probe in the middle of a square sees either way."

	^ ((self colourAtUV: aPoint) , { self class opaque }) collect: [ :each |
		  each / self class opaque ]
]

{ #category : 'sampling' }
PVCheckerTexture >> squareAtUV: aPoint [
	"Column @ row of the square a texture coordinate falls in. A coordinate of 1 is the far edge
	 of the last square, not the start of one past it."

	| last |
	last := self class squaresPerSide - 1.
	^ ((aPoint x * self class squaresPerSide) floor min: last)
	  @ ((aPoint y * self class squaresPerSide) floor min: last)
]

{ #category : 'sampling' }
PVCheckerTexture >> texelAt: aPoint [
	"Red, green, blue and alpha of one texel of the full-size level, column @ row from the
	 corner at (0, 0)."

	^ (self colourOfSquare: aPoint // self class squareSide) , { self class opaque }
]

{ #category : 'inspector' }
PVCheckerTexture >> textureRows [
	^ {
		  ('Extent' -> self class extent).
		  ('Squares a side' -> self class squaresPerSide).
		  ('Texels a square side' -> self class squareSide).
		  ('Mip levels of a full chain' -> self class levelCount).
		  ('Light colour' -> self class lightColour).
		  ('Dark colour' -> self class darkColour).
		  ('Mean colour' -> self class meanColour).
		  ('First level holding only the mean' -> self class firstUniformLevel) }
]
