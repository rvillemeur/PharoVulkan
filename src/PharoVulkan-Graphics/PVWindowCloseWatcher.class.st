"
I am the event handler a Vulkan window runs with. OSWindow answers the OS close button with an OSWindowCloseEvent whose default action destroys the window at once; under a live surface and swapchain that pulls the SDL window out from under the driver. I record the request instead, in visitWindowCloseEvent:, and suppress that default, so the frame loop can ask isCloseRequested between frames and release scene, context and window in order. Every other event keeps the default OSWindowEventVisitor gives it.
"
Class {
	#name : 'PVWindowCloseWatcher',
	#superclass : 'OSWindowEventVisitor',
	#instVars : [
		'closeRequested'
	],
	#category : 'PharoVulkan-Graphics-SDL2',
	#package : 'PharoVulkan-Graphics',
	#tag : 'SDL2'
}

{ #category : 'inspector' }
PVWindowCloseWatcher >> closeRows [
	| overridden |
	overridden := self class selectors select: [ :selector |
		              OSWindowEventVisitor includesSelector: selector ].
	^ {
		  (PVFactRow name: 'Close requested' value: self isCloseRequested).
		  (PVFactRow
			   name: 'Events taken from their default'
			   value: (', ' join: overridden asSortedCollection)) }
]

{ #category : 'initialization' }
PVWindowCloseWatcher >> initialize [
	super initialize.
	closeRequested := false
]

{ #category : 'inspector' }
PVWindowCloseWatcher >> inspectorClose: aBuilder [
	"Whether the OS asked to close the window, and which events the watcher takes over from
	 OSWindow's defaults, read from the visit methods this class overrides so the list cannot
	 drift from the code."

	<inspectorPresentationOrder: 10 title: 'Close'>
	^ PVFactRow
		  tableOf: self closeRows
		  nameColumn: 'Fact'
		  valueColumn: 'Value'
		  in: aBuilder
]

{ #category : 'testing' }
PVWindowCloseWatcher >> isCloseRequested [
	^ closeRequested
]

{ #category : 'visiting' }
PVWindowCloseWatcher >> visitWindowCloseEvent: anEvent [
	"The default action destroys the window, which would pull the SDL window out from under a
	 live Vulkan surface. The frame loop reads the request between frames and tears down in
	 order instead."

	closeRequested := true.
	anEvent suppressDefaultAction
]
