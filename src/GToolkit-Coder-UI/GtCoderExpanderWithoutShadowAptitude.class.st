Class {
	#name : #GtCoderExpanderWithoutShadowAptitude,
	#superclass : #BrExpanderAptitude,
	#instVars : [
		'sidebar',
		'toggle',
		'container',
		'borderWidth',
		'expandedBorderWidth',
		'borderPaint',
		'borderFocusedPaint',
		'cornerRadius',
		'styleLook',
		'padding'
	],
	#category : #'GToolkit-Coder-UI-Looks'
}

{ #category : #accessing }
GtCoderExpanderWithoutShadowAptitude >> borderFocusedPaint [
	^ borderFocusedPaint ifNil: [ self defaultFocusedBorderPaint ]
]

{ #category : #accessing }
GtCoderExpanderWithoutShadowAptitude >> borderFocusedPaint: aPaintOrColor [
	borderFocusedPaint := aPaintOrColor
]

{ #category : #accessing }
GtCoderExpanderWithoutShadowAptitude >> borderPaint [
	^ borderPaint ifNil: [ self defaultBorderPaint ]
]

{ #category : #accessing }
GtCoderExpanderWithoutShadowAptitude >> borderPaint: aPaintOrColor [
	borderPaint := aPaintOrColor
]

{ #category : #accessing }
GtCoderExpanderWithoutShadowAptitude >> borderWidth [
	^ borderWidth
]

{ #category : #accessing }
GtCoderExpanderWithoutShadowAptitude >> borderWidth: anInteger [
	borderWidth := anInteger
]

{ #category : #accessing }
GtCoderExpanderWithoutShadowAptitude >> cornerRadius [
	^ cornerRadius
]

{ #category : #accessing }
GtCoderExpanderWithoutShadowAptitude >> cornerRadius: aNumber [
	cornerRadius := aNumber
]

{ #category : #initialization }
GtCoderExpanderWithoutShadowAptitude >> defaultBorderPaint [
	^ self theme button fadedBackgroundColor
]

{ #category : #initialization }
GtCoderExpanderWithoutShadowAptitude >> defaultFocusedBorderPaint [
	^ self theme default primaryBorderColor
]

{ #category : #accessing }
GtCoderExpanderWithoutShadowAptitude >> expandedBorderWidth [
	<return: #Number>

	^ expandedBorderWidth
]

{ #category : #accessing }
GtCoderExpanderWithoutShadowAptitude >> expandedBorderWidth: aNumber [
	expandedBorderWidth := aNumber
]

{ #category : #initialization }
GtCoderExpanderWithoutShadowAptitude >> initialize [
	super initialize.

	borderWidth := 0.
	expandedBorderWidth := 0.
	cornerRadius := 3.
	padding := BlInsets all: 4.


	self initializeSidebar.

	container := BlElement new
			padding: self padding;
			layout: BlLinearLayout vertical.

	self
		add: (BrLazyStyleCommonAptitude new
				default: [ :aStyle :aTheme | aStyle background: aTheme default contentBackground ];
				collapsed: [ :aStyle | aStyle border: (BlBorder paint: self borderPaint width: self borderWidth) ];
				expanded: [ :aStyle | 
					aStyle
						border: (BlBorder paint: self borderPaint width: self expandedBorderWidth) ];
				focused: [ :aStyle | 
					aStyle
						border: (BlBorder paint: self borderFocusedPaint width: self expandedBorderWidth) ]).

	self addChangeAddChildAs: #(sidebar) with: [ sidebar ].
	self addChangeAddChildAs: #(content) with: [ container ].
	self addChangeProperty: #(widget layout) with: [ BlLinearLayout horizontal ].
	self
		addChangeProperty: #(widget geometry)
		with: [ BlRoundedRectangleGeometry cornerRadius: self cornerRadius ]
]

{ #category : #initialization }
GtCoderExpanderWithoutShadowAptitude >> initializeSidebar [
	| aMainBar aSecondBar |
	toggle := self newToggle.
	aMainBar := BlElement new
			constraintsDo: [ :c | 
				c horizontal matchParent.
				c vertical matchParent.
				c linear weight: 1 ];
			preventMeAndChildrenMouseEvents;
			yourself.
	aSecondBar := BlElement new
			constraintsDo: [ :c | 
				c horizontal matchParent.
				c vertical exact: 2.
				c margin: (BlInsets top: 1 bottom: 0) ];
			preventMeAndChildrenMouseEvents;
			visibility: BlVisibility gone;
			yourself.
	toggle addChild: aMainBar as: #mainBar.
	toggle addChild: aSecondBar.

	sidebar := self newSidebar.
	sidebar addChild: toggle.
	self
		add: (BrLazyStyleCommonAptitude new
				@ sidebar;
				default: [ :aStyle :aTheme | aStyle hExact: (aTheme button expanderWidth blocResolveNumberForTheme: aTheme) ]);
		add: (BrLazyStyleCommonAptitude new
				@ [ {aMainBar.
						aSecondBar} ];
				default: [ :aStyle | aStyle background: self borderPaint ];
				focused: [ :aStyle :aTheme | 
					aStyle
						background: (borderFocusedPaint ifNil: [ aTheme button focusedFadedBackgroundColor ]) ]);
		add: (BrLazyStyleCommonAptitude new
				@ aSecondBar;
				default: [ :aStyle | aStyle gone ];
				collapsed: [ :aStyle | aStyle visible ])
]

{ #category : #'private - instance creation' }
GtCoderExpanderWithoutShadowAptitude >> newCollapsedTriangleGeometry [
	^ BlPolygonGeometry vertices: {
		(0 @ 0).
		(8 @ 4).
		(0 @ 8)
	}
]

{ #category : #'private - instance creation' }
GtCoderExpanderWithoutShadowAptitude >> newExpandedTriangleGeometry [
	^ BlPolygonGeometry vertices: {
		(0 @ 0).
		(8 @ 0).
		(4 @ 8)
	}
]

{ #category : #'private - instance creation' }
GtCoderExpanderWithoutShadowAptitude >> newSidebar [
	^ BlElement new
		layout: BlLinearLayout vertical;
		constraintsDo: [ :c | 
			c horizontal fitContent.
			c vertical matchParent ]
]

{ #category : #'private - instance creation' }
GtCoderExpanderWithoutShadowAptitude >> newToggle [
	^ BlElement new
		id: GtSourceCoderExpanderToggleId;
		layout: BlLinearLayout vertical;
		clipChildren: true;
		constraintsDo: [ :c | 
			c horizontal matchParent.
			c vertical matchParent ];
		background: Color transparent;
		when: BlClickEvent
			do: [ :anEvent | 
				anEvent consumed: true.
				self dispatchEvent: BrExpansionToggleWish new ]
]

{ #category : #'private - instance creation' }
GtCoderExpanderWithoutShadowAptitude >> newTriangle [
	^ BlElement new
		size: 8 @ 8;
		background: (Color white alpha: 0.9);
		constraintsDo: [ :c | c linear vertical alignTop ]
]

{ #category : #accessing }
GtCoderExpanderWithoutShadowAptitude >> padding [
	^ padding
]

{ #category : #accessing }
GtCoderExpanderWithoutShadowAptitude >> padding: aBlInsets [
	padding := aBlInsets.
	container padding: aBlInsets
]

{ #category : #accessing }
GtCoderExpanderWithoutShadowAptitude >> resizableElementsDo: aBlock [
	super resizableElementsDo: aBlock.
	aBlock value: container
]
