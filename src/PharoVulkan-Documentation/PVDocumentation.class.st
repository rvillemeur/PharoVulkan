"
I am this project's declaration that it is documented by ArchDoc.

I hold no state and I am never instantiated. I subclass ArchDocProject and answer, on my class side, the package prefix every package of this project shares; ArchDoc finds me through allSubclasses, so nothing registers me and nothing references me.

With me in the image, every package of this project offers the four project-wide tabs ArchDoc installs on Pharo's `Package`: *Neighbours*, the project drawn whole with one package filled apart from the rest; *Components*, the parts the map claiming the package declares; *Architecture*, the declarations of the package class by class; and *Where to start*, those classes in reading order with the entry points the package's manifest declares at the head.

The declarations themselves live on the compiler classes as pragmas of symbols, and the entry points on each package's manifest as a class-side `archDocEntryPoints`, so the compiler packages depend on nothing new: a pragma is a literal. Reading them is ArchDoc's work and drawing them is Roassal's, and both are reachable from PharoVulkan-Documentation alone.

Key method: `PVDocumentation class >> packagePrefix`, which the gate of the project-wide tabs asks, so that a reader of Pharo's own packages is offered nothing.
"
Class {
	#name : 'PVDocumentation',
	#superclass : 'ArchDocProject',
	#category : 'PharoVulkan-Documentation-Documentation',
	#package : 'PharoVulkan-Documentation',
	#tag : 'Documentation'
}

{ #category : 'inspecting' }
PVDocumentation class >> inspectorClaimedPackages: aBuilder [
	"What this declaration buys, package by package: the packages the prefix claims, how many
	 classes each holds, and whether a component map claims it. A package with no map still
	 answers the Architecture and Where to start tabs, and shows here as one nobody has divided
	 into components yet.

	 The rows are asked of ArchDoc rather than listed, so a package added to this project appears
	 without this method changing, and a package the prefix stops claiming disappears."

	<inspectorPresentationOrder: 1 title: 'Claimed packages'>
	| packages |
	packages := (ArchDocProject claimedPackageNames at: self) collect: [ :each |
		            Smalltalk packageOrganizer packageNamed: each ].
	^ aBuilder newTable
		  items: packages;
		  addColumn: (SpStringTableColumn title: 'Package' evaluated: [ :each |
					   each name ]);
		  addColumn: ((SpStringTableColumn title: 'Classes' evaluated: [ :each |
							each definedClasses size printString ])
				   width: 90);
		  addColumn: (SpStringTableColumn title: 'Component map'
				   evaluated: [ :each |
					   each archDocComponentMap
						   ifNil: [ '—' ]
						   ifNotNil: [ :map | map class name ] ]);
		  yourself
]

{ #category : 'declaring' }
PVDocumentation class >> packagePrefix [
	"The name every package of this project begins with. ArchDoc reads it through
	 ArchDocProject class >> projects, and the tabs it installs on Pharo's own Package class are
	 offered for these packages alone."

	^ 'PharoVulkan'
]
