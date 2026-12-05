Class {
	#name : #GtExpandableSourceCoderElement,
	#superclass : #BrExpander,
	#traits : 'TGtWithTextualCoderViewModel',
	#classTraits : 'TGtWithTextualCoderViewModel classTrait',
	#instVars : [
		'collapsedElement',
		'expandedElement',
		'modificationIndicator',
		'collapsedElementStencil',
		'expandedElementStencil'
	],
	#classVars : [
		'DefaultExpandedElementStencilClass'
	],
	#category : #'GToolkit-Coder-UI-Coder - Source'
}

{ #category : #accessing }
GtExpandableSourceCoderElement class >> defaultExpandedElementStencilClass [
	^ DefaultExpandedElementStencilClass
]

{ #category : #accessing }
GtExpandableSourceCoderElement class >> defaultExpandedElementStencilClass: anObject [
	DefaultExpandedElementStencilClass := anObject
]

{ #category : #private }
GtExpandableSourceCoderElement >> addCodersCoderLook: aSourceCoder to: anElement [	
	aSourceCoder coderLook
		ifNotNil: [ :aCoderLook | anElement addAptitude: aCoderLook ]
]

{ #category : #converting }
GtExpandableSourceCoderElement >> asVerticallyResizableDo: aBlock [
	^ self
]

{ #category : #private }
GtExpandableSourceCoderElement >> assignCollapsedCoder: aTextualCoderViewModel to: aCollapsedElement [
	aCollapsedElement textualCoderViewModel: aTextualCoderViewModel.

	"Initialize look just once"
	aCollapsedElement aptitude
		ifNil: [
			self addCodersCoderLook: aTextualCoderViewModel to: aCollapsedElement.
			"aCollapsedElement addAptitude: GtSourceCoderCollapsedAddOnsAptitude" ]
]

{ #category : #private }
GtExpandableSourceCoderElement >> assignExpandedCoder: aTextualCoderViewModel to: anExpandedElement [
	anExpandedElement textualCoderViewModel: aTextualCoderViewModel.

	"Initialize look just once"
	anExpandedElement aptitude
		ifNil: [
			self addCodersCoderLook: aTextualCoderViewModel to: anExpandedElement ]
]

{ #category : #accessing }
GtExpandableSourceCoderElement >> coderViewModel [
	<return: #GtPharoMethodCoder>	
	^ self textualCoderViewModel
]

{ #category : #accessing }
GtExpandableSourceCoderElement >> coderViewModel: aCoderViewModel [
	self textualCoderViewModel: aCoderViewModel
]

{ #category : #accessing }
GtExpandableSourceCoderElement >> collapsedElementStencil: anObject [
	collapsedElementStencil := anObject
]

{ #category : #'private - instance creation' }
GtExpandableSourceCoderElement >> createBasicCollapsedElement [
	^ collapsedElementStencil asElement
]

{ #category : #'private - instance creation' }
GtExpandableSourceCoderElement >> createBasicExpandedElement [
	^ expandedElementStencil asElement
]

{ #category : #initialization }
GtExpandableSourceCoderElement >> defaultCollapsedElementStencil [
	^ GtCollapsedCoderElementStencil new
]

{ #category : #initialization }
GtExpandableSourceCoderElement >> defaultExpandedElementStencil [
	^ self class defaultExpandedElementStencilClass
		ifNil: [ GtExpandedCoderElementStencil new ]
		ifNotNil: [ :aClass | aClass new ]
]

{ #category : #accessing }
GtExpandableSourceCoderElement >> expandedElementStencil: anObject [
	expandedElementStencil := anObject
]

{ #category : #accessing }
GtExpandableSourceCoderElement >> gtAllShortcutsFor: aView [
	<gtView>
	self shortcuts ifEmpty: [ ^ aView empty ].

	^ aView columnedList
		title: 'All shortcuts' translated;
		priority: 10;
		items: [ self shortcuts , textualCoderViewModel addOns wait shortcuts ];
		column: 'Key' text: [ :each | each combination gtDisplayString ];
		column: 'Action' text: [ :each | each action asString ]
]

{ #category : #initialization }
GtExpandableSourceCoderElement >> initialize [
	super initialize.

	collapsedElementStencil := self defaultCollapsedElementStencil.
	expandedElementStencil := self defaultExpandedElementStencil.

	self
		vFitContent;
		hMatchParent;
		margin: (BlInsets all: 4);
		aptitude: (GtCoderExpanderAptitude new padding: BlInsets empty);
		beInSingleCompositionLayer.

	self states withExpansion.

	self when: BrExpandedEvent do: [ :anEvent | anEvent target onExpanded ].
	self when: BrCollapsedEvent do: [ :anEvent | anEvent target onCollapsed ].

	self
		header: [ collapsedElement := self newCollapsedElement ];
		content: [ expandedElement := self newExpandedElement ].

	self
		when: BlClickEvent
		do: [ :anEvent | 
			self isCollapsed
				ifTrue: [ anEvent consumed: true.
					self expand.
					self textualCoderViewModel focused: true ] ].

	modificationIndicator := self newModificationIndicator.
	modificationIndicator visibility: BlVisibility gone.
	self addChild: modificationIndicator
]

{ #category : #private }
GtExpandableSourceCoderElement >> isDirty: anElement [
	^ anElement userData
		at: #coderDirty
		ifAbsent: [ false ]
]

{ #category : #private }
GtExpandableSourceCoderElement >> markDirty: anElement as: aBoolean [
	anElement userData at: #coderDirty put: aBoolean
]

{ #category : #'private - instance creation' }
GtExpandableSourceCoderElement >> newCollapsedElement [
	| aCollapsedElement |
	aCollapsedElement := self createBasicCollapsedElement.

	textualCoderViewModel
		ifNotNil: [ :aCoder | self assignCollapsedCoder: aCoder to: aCollapsedElement ].

	^ aCollapsedElement
]

{ #category : #'private - instance creation' }
GtExpandableSourceCoderElement >> newExpandedElement [
	| anExpandedElement |
	anExpandedElement := self createBasicExpandedElement.

	textualCoderViewModel
		ifNotNil: [ :aCoder | self assignExpandedCoder: aCoder to: anExpandedElement ].

	^ anExpandedElement
]

{ #category : #'private - instance creation' }
GtExpandableSourceCoderElement >> newModificationIndicator [
	^ GtSourceCoderModificationIndicator new
		withVerticalLeftIgnoredLayout;
		addAptitude: GtSourceCoderModificationIndicator expanderMarginAptitude;
		yourself
]

{ #category : #private }
GtExpandableSourceCoderElement >> onCollapsed [
	self beInSingleCompositionLayer.
	
	textualCoderViewModel ifNotNil: [ :aCoderUIModel |
		aCoderUIModel expanded: false from: self.
		(collapsedElement notNil and: [ self isDirty: collapsedElement ])
			ifTrue: [ self assignCollapsedCoder: aCoderUIModel to: collapsedElement ] ]
]

{ #category : #private }
GtExpandableSourceCoderElement >> onExpanded [
	self beInSeparateCompositionLayer.

	textualCoderViewModel ifNotNil: [ :aCoderUIModel |			
		aCoderUIModel expanded: true from: self.
		(expandedElement notNil and: [ self isDirty: expandedElement ])
			ifTrue: [ self assignExpandedCoder: aCoderUIModel to: expandedElement ] ]
]

{ #category : #'api - textual coder view model' }
GtExpandableSourceCoderElement >> onTextualCoderViewModelChanged [
	"Is sent when a new textualCoder view model is assigned to the element.
	Note: #onTextualCoderViewModelChanged is sent before #subscribeToTextualCoderViewModel
	which means that if you perform any operation that triggers an announcement it will be ignored because the receiver
	didn't get a chance to subscribe to any announcement. Override #onPostTextualCoderViewModelChanged if you
	wish to perform an operation that requires an announcement, but keep in mind that this is not the most efficient way"
	
	modificationIndicator textualCoderViewModel: self textualCoderViewModel.
	
	self updateElement
]

{ #category : #'private - event handling' }
GtExpandableSourceCoderElement >> onViewModelExpansionChanged: anAnnouncement [
	anAnnouncement source == self
		ifTrue: [ ^ self ].
	self hasTextualCoderViewModel
		ifFalse: [ ^ self ].
	anAnnouncement textualCoderViewModel = self textualCoderViewModel
		ifFalse: [ ^ self ].
		
	BlTaskAction
		enqueueElement: self
		action: [ self expanded: anAnnouncement expanded ]
]

{ #category : #'private - event handling' }
GtExpandableSourceCoderElement >> onViewModelTextChanged: anAnnouncement [
	"Can be removed"
	self updateModificationIndicator
]

{ #category : #'focus requesting' }
GtExpandableSourceCoderElement >> requestFocus [
	self
		childNamed: #editor
		ifFound: [ :anEditorElement | anEditorElement requestFocus ]
		ifNone: [ super requestFocus ]
]

{ #category : #'api - textual coder view model' }
GtExpandableSourceCoderElement >> subscribeToTextualCoderViewModel [
	"Is sent after a new textualCoder view model is assigned to the element.
	It is required to unsubscribe from the view model or domain model by implementing
	#unsubscribeFromTextualCoderViewModel if elements subscribe to them"

	textualCoderViewModel weak
		when: GtExpandableCoderViewModelExpansionChanged
			send: #onViewModelExpansionChanged:
			to: self
]

{ #category : #'api - textual coder view model' }
GtExpandableSourceCoderElement >> unsubscribeFromTextualCoderViewModel [
	"Is sent before a new textualCoder view model is assigned to the element.
	Elements that subscribe to textualCoder view model in domain model are required to implement this methods."
	
	"textualCoderViewModel coder unsubscribeFromSystem."
	textualCoderViewModel unsubscribe: self
]

{ #category : #'private - update' }
GtExpandableSourceCoderElement >> updateElement [
	textualCoderViewModel expanded
		ifTrue: [ expandedElement
				ifNotNil: [ :anElement | self assignExpandedCoder: textualCoderViewModel to: anElement ].
			collapsedElement
				ifNotNil: [ :anElement | self markDirty: anElement as: true ] ]
		ifFalse: [ collapsedElement
				ifNotNil:
					[ :anElement | self assignCollapsedCoder: textualCoderViewModel to: anElement ].
			expandedElement
				ifNotNil: [ :anElement | self markDirty: anElement as: true ] ].

	textualCoderViewModel focused
		ifFalse: [ self loseFocus ].

	self expanded: textualCoderViewModel expanded.
	self updateModificationIndicator
]

{ #category : #'private - update' }
GtExpandableSourceCoderElement >> updateModificationIndicator [
	"can be removed"
]
