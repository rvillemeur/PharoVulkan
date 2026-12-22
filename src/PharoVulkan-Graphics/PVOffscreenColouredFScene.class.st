"
I draw the solid letter F, each face in its own colour, into an image of my own and read the pixels back, so a test can assert what a person would see without a window being opened.

I own my `PVOffscreenTarget`, which owns the image, the depth image when there is one, the render pass and the framebuffer; everything else — the command pool and buffer, the two shader modules, the pipeline and the vertex buffer — comes from `PVVertexScene`, my superclass. `renderOnce` records the commands the window scene records, the push of the matrix included, so the pixels I read back are the picture the window path paints.

`testsDepth` decides whether my target carries a depth attachment at all. With one, the pass tests depth and the nearest face wins a pixel. Without one, the faces land in the order they are recorded, which is the control the depth tests read: at `overlapFrontPosition`, the one point where the turn puts the column's front face straight in front of its back face, the two renders differ, and a depth attachment that was never read would paint the same picture twice.

`pixelRules` is the list both the tests and my inspector view read: a colour at the middle of each front face, the clear colour in each notch of the letter, and the near face's colour at the overlap. Every colour in it is read out of `PVLetterF`, never restated.
"
Class {
	#name : 'PVOffscreenColouredFScene',
	#superclass : 'PVVertexScene',
	#instVars : [
		'target',
		'letterF',
		'testsDepth'
	],
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Scenes'
}

{ #category : 'constants' }
PVOffscreenColouredFScene class >> channelTolerance [
	"How far a channel read back may stand from the channel the face carries. The fragment
	 half paints the face's colour with nothing mixed in and nothing lit, and the attachment is
	 unsigned normalised, so the only difference left is the rounding of one byte."

	^ 2
]

{ #category : 'constants' }
PVOffscreenColouredFScene class >> exampleExtent [
	"The extent the gate renders at. The letter is a hundred and fifty units tall and its
	 narrowest part thirty across, so a target this size still puts several pixels inside every
	 face the pixel rules name, and reads back in a few milliseconds."

	^ 64 @ 64
]

{ #category : 'constants' }
PVOffscreenColouredFScene class >> exampleTurn [
	"How far round the y axis the gate turns the F, in radians. A turn is wanted at all because
	 the F seen square on hides its depth: every side face is edge on and every back face sits
	 exactly behind its front one. A sixth of a turn shows the sides and still leaves the
	 notches of the F empty, which is what the pixel rules state."

	^ Float pi / 6.0
]

{ #category : 'testing' }
PVOffscreenColouredFScene class >> isPixel: aPixel theColour: anArray [
	"True when the pixel carries a face's own colour, opaque. The colour is given in the
	 channels of nought to two hundred and fifty-five the letter states its faces in."

	^ (self isOpaque: aPixel) and: [
		  (1 to: anArray size) allSatisfy: [ :channel |
			  ((aPixel at: channel) - (anArray at: channel)) abs
			  <= self channelTolerance ] ]
]

{ #category : 'instance creation' }
PVOffscreenColouredFScene class >> on: aVkContext extent: aPoint [
	"The scene the examples and most of the tests want: depth tested, which is what a solid
	 needs to look like a solid."

	^ self
		  on: aVkContext
		  extent: aPoint
		  testingDepth: true
]

{ #category : 'instance creation' }
PVOffscreenColouredFScene class >> on: aVkContext extent: aPoint testingDepth: aBoolean [
	"A scene rendering into its own image, guarded the way the triangle's constructor is: a
	 raise part-way through initialisation would strand the Vulkan objects already created on
	 an instance no caller ever receives. With depth tested the target carries a depth
	 attachment and the pass tests it; without one the faces land in the order they are
	 recorded, which is the control the depth tests read."

	| scene |
	scene := self new.
	[
	scene
		initializeCtx: aVkContext
		extent: aPoint
		testingDepth: aBoolean ] ifCurtailed: [ scene destroy ].
	^ scene
]

{ #category : 'hooks' }
PVOffscreenColouredFScene class >> shaders [
	"The shader pair every scene of the letter F is built from."

	^ PVLetterFShaders
]

{ #category : 'constants' }
PVOffscreenColouredFScene class >> unownedSlotNames [
	"Slots this scene reads but does not clear when it is destroyed. The target's Vulkan
	 objects are released, but the target itself is kept because the pixels it read back
	 outlive them, which is what a reader opens. The letter is geometry and the flag a
	 setting; neither holds anything the device gave out."

	^ super unownedSlotNames , #( #target #letterF #testsDepth )
]

{ #category : 'hooks' }
PVOffscreenColouredFScene class >> vertexDataSize [
	"The bytes the vertex buffer holds, read from the letter itself, so a change to the
	 outline resizes the buffer with it."

	^ PVLetterF vertexByteCount
]

{ #category : 'hooks' }
PVOffscreenColouredFScene >> buildVertexData [
	"The vertex buffer's contents: the solid's faces as four-byte floats."

	^ letterF vertexBytes
]

{ #category : 'initialization' }
PVOffscreenColouredFScene >> depthFormatOn: aVkContext [
	"The format of the depth attachment, asked of the device so an unsupported one is never
	 requested, or nil when this scene is the control that tests no depth at all."

	^ testsDepth
		  ifTrue: [ aVkContext physicalDevice depthAttachmentFormat ]
		  ifFalse: [ nil ]
]

{ #category : 'releasing' }
PVOffscreenColouredFScene >> destroyPresentation [
	"The target created the render pass the pipeline was built against, so it releases it, and
	 the inherited slot is cleared first or destroy would reach a pass already destroyed. The
	 target itself is kept: its Vulkan objects are gone but the pixels it read back survive, so
	 the comparison view still works on a destroyed scene, which is what the example answers."

	renderPass := nil.
	target ifNotNil: [ target destroy ]
]

{ #category : 'geometry' }
PVOffscreenColouredFScene >> frontFaceProbePositions [
	"One point at the middle of each front face, in the letter's own units: the centre of the
	 column, of the top rung and of the middle rung, all at the face's own depth of nought."

	^ PVLetterF rectangles collect: [ :each |
		  {
			  each center x asFloat.
			  each center y asFloat.
			  0.0 } ]
]

{ #category : 'initialization' }
PVOffscreenColouredFScene >> initializeCtx: aVkContext extent: aPoint testingDepth: aBoolean [
	"The target builds the render pass, because the pass has to end in the layout the copy out
	 of the image reads from, and it is the target that knows whether there is a depth
	 attachment to clear. Everything else is the shared construction."

	testsDepth := aBoolean.
	letterF := PVLetterF new.
	target := PVOffscreenTarget
		          on: aVkContext device
		          extent: aPoint
		          depthFormat: (self depthFormatOn: aVkContext).
	self
		initializeCtx: aVkContext
		renderPass: target renderPass
]

{ #category : 'inspector' }
PVOffscreenColouredFScene >> inspectorExpectedVersusMeasured: aBuilder [
	"Every row reads the kept readback bytes through pixelAt:, and asks the rule itself for the
	 verdict, so the verdict column cannot disagree with the suite, which asserts the same
	 rules. Nothing is submitted and no pixel is written, so opening the inspector cannot
	 change what is inspected."

	<inspectorPresentationOrder: 10 title: 'Expected versus measured'>
	^ aBuilder newTable
		  addColumn: (SpStringTableColumn
				   title: 'Point'
				   evaluated: [ :rule | rule position printString ]);
		  addColumn: (SpStringTableColumn title: 'R G B A' evaluated: [ :rule |
					   ((self pixelAt: rule position) collect: [ :channel |
						    channel printString ]) inject: '' into: [ :acc :channel |
							   acc isEmpty
								   ifTrue: [ channel ]
								   ifFalse: [ acc , ' ' , channel ] ] ]);
		  addColumn: (SpStringTableColumn
				   title: 'Rule'
				   evaluated: [ :rule | rule description ]);
		  addColumn: (SpStringTableColumn title: 'Verdict' evaluated: [ :rule |
					   (rule holdsFor: (self pixelAt: rule position))
						   ifTrue: [ 'pass' ]
						   ifFalse: [ 'fail' ] ]);
		  items: self pixelRules;
		  yourself
]

{ #category : 'accessing' }
PVOffscreenColouredFScene >> letterF [
	^ letterF
]

{ #category : 'geometry' }
PVOffscreenColouredFScene >> matrix [
	"The matrix this render pushes: the letter turned as far as the gate turns it."

	^ PVLetterF matrixForTurn: self class exampleTurn
]

{ #category : 'geometry' }
PVOffscreenColouredFScene >> notchProbePositions [
	"One point at the middle of each notch of the letter, at the depth of the front faces.
	 Nothing of the solid stands at that depth there, and the turn is small enough that nothing
	 behind it swings across either, so the clear colour shows through."

	^ PVLetterF notchRectangles collect: [ :each |
		  {
			  each center x asFloat.
			  each center y asFloat.
			  0.0 } ]
]

{ #category : 'geometry' }
PVOffscreenColouredFScene >> overlapBackPosition [
	"The point of the column's back face that lands on the same pixel as overlapFrontPosition.
	 It is the farther of the two, so a pass that tests depth never shows its colour, and a
	 pass that does not shows it instead: the back faces are recorded after the front ones."

	| column |
	column := PVLetterF columnRectangle.
	^ {
		  (column center x - self overlapSideways) asFloat.
		  column center y asFloat.
		  PVLetterF thickness asFloat }
]

{ #category : 'geometry' }
PVOffscreenColouredFScene >> overlapFrontPosition [
	"The point of the column's front face the turn puts straight in front of the column's back
	 face. Both lie on the middle row of the column, one step across either side of its middle,
	 so each stays well inside a column thirty units wide."

	| column |
	column := PVLetterF columnRectangle.
	^ {
		  (column center x + self overlapSideways) asFloat.
		  column center y asFloat.
		  0.0 }
]

{ #category : 'geometry' }
PVOffscreenColouredFScene >> overlapSideways [
	"How far the turn moves a point sideways when it moves back by half the solid's thickness.
	 Two points of the column that far either side of its middle, one on the front face and one
	 on the back, therefore land on the same pixel: the turn sends z towards x, so a step back
	 is a step across of the thickness times the tangent of the turn."

	^ PVLetterF thickness * self class exampleTurn tan / 2.0
]

{ #category : 'measuring' }
PVOffscreenColouredFScene >> pixelAt: aPoint [
	^ target pixelAtX: aPoint x y: aPoint y
]

{ #category : 'geometry' }
PVOffscreenColouredFScene >> pixelCoordinateOfWorldPosition: anArray [
	"The pixel a point of the letter, in the letter's own units, lands in. The point goes
	 through the same matrix the render pushes, so a probe cannot disagree with what was
	 drawn, and clip space then runs from -1 to 1 across the whole target in both axes with y
	 pointing down. A point on the far edge would index one past the last pixel, so the result
	 is clamped."

	| clip sizes coordinates |
	clip := self matrix
		        transformX: (anArray at: 1)
		        y: (anArray at: 2)
		        z: (anArray at: 3).
	sizes := {
		         target extent x.
		         target extent y }.
	coordinates := (1 to: 2) collect: [ :axis |
		               | size |
		               size := sizes at: axis.
		               ((((clip at: axis) + 1) / 2 * size) floor max: 0) min:
			               size - 1 ].
	^ coordinates first @ coordinates second
]

{ #category : 'testing' }
PVOffscreenColouredFScene >> pixelRules [
	"One PVPixelRule per sampled point: where it looks, the rule the render must satisfy there,
	 and the predicate that asks that rule of a pixel. The pixel tests assert the same rules
	 through the same class-side predicates, so a view built from this cannot claim a verdict
	 the suite would not reach. Every colour expected is read out of the letter, not restated
	 here."

	| rules |
	rules := OrderedCollection new.
	self frontFaceProbePositions
		with: PVLetterF frontColours
		do: [ :probe :colour |
			rules add: (PVPixelRule
					 at: (self pixelCoordinateOfWorldPosition: probe)
					 saying: 'the front colour ' , colour printString
					 satisfiedBy: [ :pixel |
					 self class isPixel: pixel theColour: colour ]) ].
	self notchProbePositions do: [ :probe |
		rules add: (PVPixelRule
				 at: (self pixelCoordinateOfWorldPosition: probe)
				 saying: 'cleared'
				 satisfiedBy: [ :pixel | self class isCleared: pixel ]) ].
	rules add: (PVPixelRule
			 at: (self pixelCoordinateOfWorldPosition: self overlapFrontPosition)
			 saying: 'the near face of the column, not the far one'
			 satisfiedBy: [ :pixel |
			 self class isPixel: pixel theColour: PVLetterF frontColumnColour ]).
	^ rules asArray
]

{ #category : 'rendering' }
PVOffscreenColouredFScene >> renderOnce [
	"Draw the turned solid once and read the pixels back. The block records the same commands,
	 in the same order, that the window scene records into a swapchain framebuffer, the push of
	 the matrix included; if the two drift apart the pixel tests stop saying anything about the
	 window path, which is the only reason they are worth asserting."

	target
		renderWith: [ :c |
			c bindGraphicsPipeline: pipeline.
			c setViewport: target extent.
			c setScissor: target extent.
			c
				pushConstants: self matrix pushConstantBytes
				layout: pipeline layout.
			c bindVertexBuffer: vertexBuffer.
			c draw: letterF vertexCount ]
		on: ctx computeQueue
		pool: commandPool
]

{ #category : 'accessing' }
PVOffscreenColouredFScene >> target [
	^ target
]

{ #category : 'accessing' }
PVOffscreenColouredFScene >> testsDepth [
	"Whether this render tests depth. A scene answering false is the control the depth tests
	 compare against, not a scene anybody would look at."

	^ testsDepth
]
