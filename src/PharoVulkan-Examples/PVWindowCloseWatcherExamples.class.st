"
One-click examples of PVWindowCloseWatcher, the handler that turns the OS close button of a Vulkan window into a request the frame loop reads. They need no window and no driver: the close event is built in memory, and the watcher suppresses the default action that would have touched the window. Key methods: watching, closeRequested.
"
Class {
	#name : 'PVWindowCloseWatcherExamples',
	#superclass : 'Object',
	#category : 'PharoVulkan-Examples-Graphics',
	#package : 'PharoVulkan-Examples',
	#tag : 'Graphics'
}

{ #category : 'examples' }
PVWindowCloseWatcherExamples class >> closeRequested [
	"One click: a watcher after the OS close button. The event names no window, which is safe
	 only because the watcher suppresses the default action that would have destroyed it."

	<sampleInstance>
	^ PVWindowCloseWatcher new
		  handleEvent: OSWindowCloseEvent new;
		  yourself
]

{ #category : 'examples' }
PVWindowCloseWatcherExamples class >> steeringTheCamera [
	"One click: the watcher of a window the mouse steers, after a drag of a hundred pixels and
	 one step of the wheel. The events are built in memory. The Orbit tab says where they put the
	 camera."

	<sampleInstance>
	^ PVCameraMouseWatcher new
		  handleEvent: (OSMouseButtonPressEvent new
				   button: PVCameraMouseWatcher leftButton;
				   position: 0 @ 0;
				   yourself);
		  handleEvent: (OSMouseMoveEvent new position: 100 @ 20);
		  handleEvent: (OSMouseWheelEvent new scrollVertical: 1);
		  yourself
]

{ #category : 'examples' }
PVWindowCloseWatcherExamples class >> watching [
	"One click: a watcher no close has reached yet, the state a window run starts in."

	<sampleInstance>
	^ PVWindowCloseWatcher new
]
