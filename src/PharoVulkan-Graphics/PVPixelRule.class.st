"
One rule an offscreen render must satisfy at one sampled point: where to look, the sentence a reader is shown, and the predicate that answers whether the pixel found there is right. A scene answers a list of these from pixelRules; the pixel tests assert each one and the comparison view shows each one with its verdict, so the view cannot claim a verdict the suite would not reach.

The pixel is passed to holdsFor: rather than read by the rule itself. That is what lets the same rule serve a render that must pass and a control render that must fail, which is how the depth test of PVOffscreenColouredFScene is proved.

Build one with PVPixelRule at: aPoint saying: aString satisfiedBy: aBlock, and ask it position, description and holdsFor:.
"
Class {
	#name : 'PVPixelRule',
	#superclass : 'Object',
	#instVars : [
		'position',
		'description',
		'predicate'
	],
	#category : 'PharoVulkan-Graphics-Targets',
	#package : 'PharoVulkan-Graphics',
	#tag : 'Targets'
}

{ #category : 'instance creation' }
PVPixelRule class >> at: aPoint saying: aString satisfiedBy: aBlock [
	"Answer the rule that looks at aPoint, reads aString to whoever is shown it, and holds for
	 a pixel the block answers true of."

	^ self new
		  setPosition: aPoint
		  description: aString
		  predicate: aBlock;
		  yourself
]

{ #category : 'accessing' }
PVPixelRule >> description [
	^ description
]

{ #category : 'testing' }
PVPixelRule >> holdsFor: aPixel [
	"Whether the pixel given satisfies this rule. The pixel is passed in rather than read here:
	 the same rule is asked of a render that must pass and of a control that must fail."

	^ predicate value: aPixel
]

{ #category : 'inspector' }
PVPixelRule >> inspectorRule: aBuilder [
	"What this rule is, read through report. It evaluates no predicate and reads no pixel, so
	 opening it needs neither a render nor a device."

	<inspectorPresentationOrder: 10 title: 'Rule'>
	^ PVFactRow
		  tableOf: (self report collect: [ :each |
				   PVFactRow name: each key value: each value ])
		  nameColumn: 'Property'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'accessing' }
PVPixelRule >> position [
	^ position
]

{ #category : 'reporting' }
PVPixelRule >> report [
	"Name and value pairs for what this rule is: where it looks, what it reads to a reader, and
	 the selector of the method its predicate was written in, which is the list it came from.
	 Read from the block itself, so a rule moved to another method says so."

	^ {
		  ('point' -> position printString).
		  ('rule' -> description).
		  ('written in' -> predicate method selector printString) }
]

{ #category : 'initialization' }
PVPixelRule >> setPosition: aPoint description: aString predicate: aBlock [
	position := aPoint.
	description := aString.
	predicate := aBlock
]
