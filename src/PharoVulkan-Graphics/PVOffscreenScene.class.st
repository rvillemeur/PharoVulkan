"
The plumbing every scene rendering into an image of its own shares, so a test can assert the picture pixel by pixel without a window. on:extent: builds the scene, depth tested when its drawing needs depth, and on:extent:testingDepth: lets a test build the control that tests none. The PVOffscreenTarget owns the image, the depth image if any, the render pass and the framebuffer, so destroyPresentation releases the target and leaves the inherited render pass slot alone; the pixels read back survive the release.
renderOnce records the commands PVWindowScene >> renderFrame records, and pixelAt: reads a pixel back. A subclass answers its drawingClass and its pixelRules, the PVPixelRule list both the tests and the Expected versus measured inspector tab read.
"
Class {
	#name : 'PVOffscreenScene',
	#superclass : 'PVVertexScene',
	#instVars : [
		'target',
		'testsDepth'
	],
	#category : 'PharoVulkan-Graphics-Scenes',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Scenes'
}

{ #category : 'instance creation' }
PVOffscreenScene class >> on: aVkContext extent: aPoint [
	"A scene rendering into its own image, depth tested exactly when what it draws is a solid."

	^ self
		  on: aVkContext
		  extent: aPoint
		  testingDepth: self drawingClass new usesDepth
]

{ #category : 'instance creation' }
PVOffscreenScene class >> on: aVkContext extent: aPoint testingDepth: aBoolean [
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

{ #category : 'constants' }
PVOffscreenScene class >> unownedSlotNames [
	"Slots this scene reads but does not clear when it is destroyed. The target's Vulkan
	 objects are released, but the target itself is kept because the pixels it read back
	 outlive them, which is what a reader opens. The letter is geometry and the flag a
	 setting; neither holds anything the device gave out."

	^ super unownedSlotNames , #( #target #testsDepth )
]

{ #category : 'private' }
PVOffscreenScene >> clearedRuleAt: aPixel [
	"The rule of a pixel nothing is drawn on: it shows the clear colour."

	^ PVPixelRule
		  at: aPixel
		  saying: 'cleared'
		  satisfiedBy: [ :pixel | self class isCleared: pixel ]
]

{ #category : 'initialization' }
PVOffscreenScene >> depthFormatOn: aVkContext [
	"The format of the depth attachment, asked of the device so an unsupported one is never
	 requested, or nil when this scene is the control that tests no depth at all."

	^ testsDepth
		  ifTrue: [ aVkContext physicalDevice depthAttachmentFormat ]
		  ifFalse: [ nil ]
]

{ #category : 'releasing' }
PVOffscreenScene >> destroyPresentation [
	"The target created the render pass the pipeline was built against, so it releases it, and
	 the inherited slot is cleared first or destroy would reach a pass already destroyed. The
	 target itself is kept: its Vulkan objects are gone but the pixels it read back survive, so
	 the comparison view still works on a destroyed scene, which is what the example answers."

	renderPass := nil.
	target ifNotNil: [ target destroy ]
]

{ #category : 'initialization' }
PVOffscreenScene >> initializeCtx: aVkContext extent: aPoint testingDepth: aBoolean [
	"The target builds the render pass, because the pass has to end in the layout the copy out
	 of the image reads from, and it is the target that knows whether there is a depth
	 attachment to clear. Everything else is the shared construction."

	testsDepth := aBoolean.
	target := PVOffscreenTarget
		          on: aVkContext device
		          extent: aPoint
		          depthFormat: (self depthFormatOn: aVkContext).
	self
		initializeCtx: aVkContext
		renderPass: target renderPass
]

{ #category : 'inspector' }
PVOffscreenScene >> inspectorExpectedVersusMeasured: aBuilder [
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

{ #category : 'measuring' }
PVOffscreenScene >> pixelAt: aPoint [
	^ target pixelAtX: aPoint x y: aPoint y
]

{ #category : 'testing' }
PVOffscreenScene >> pixelRules [
	"The rules this render is held to, each a PVPixelRule naming a probe and what it must show."

	^ self subclassResponsibility
]

{ #category : 'rendering' }
PVOffscreenScene >> renderOnce [
	"Draw once and read the pixels back. The block records the commands, in the order, that
	 PVWindowScene >> renderFrame records into a swapchain framebuffer, the drawing's own push
	 included; if the two drift apart the pixel tests stop saying anything about the window
	 path, which is the only reason they are worth asserting."

	self writeFrameData.
	target
		renderWith: [ :c |
			c bindGraphicsPipeline: pipeline.
			c setViewport: target extent.
			c setScissor: target extent.
			c bindVertexBuffer: vertexBuffer.
			descriptors recordBindInto: c layout: pipeline layout.
			self drawing recordDrawInto: c layout: pipeline layout turn: self turn ]
		on: ctx computeQueue
		pool: commandPool
]

{ #category : 'accessing' }
PVOffscreenScene >> target [
	^ target
]

{ #category : 'accessing' }
PVOffscreenScene >> testsDepth [
	"Whether this render tests depth. A scene answering false is the control the depth tests
	 compare against, not a scene anybody would look at."

	^ testsDepth
]

{ #category : 'accessing' }
PVOffscreenScene >> turn [
	"The angle, in radians, the drawing is turned by in this render. A flat drawing ignores it."

	^ 0
]
