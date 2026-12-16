Class {
	#name : #GtLocalVersionElement,
	#superclass : #BrVerticalFlow,
	#instVars : [
		'localVersion',
		'expander',
		'header',
		'content'
	],
	#category : #'GToolkit-Coder-Extensions'
}

{ #category : #accessing }
GtLocalVersionElement >> content [

	^ content
]

{ #category : #accessing }
GtLocalVersionElement >> content: anObject [

	content := anObject
]

{ #category : #accessing }
GtLocalVersionElement >> expander [

	^ expander
]

{ #category : #accessing }
GtLocalVersionElement >> expander: anObject [

	expander := anObject
]

{ #category : #accessing }
GtLocalVersionElement >> header [

	^ header
]

{ #category : #accessing }
GtLocalVersionElement >> header: anObject [

	header := anObject
]

{ #category : #accessing }
GtLocalVersionElement >> initialize [
	super initialize.

	self hMatchParent vFitContent padding: (BlInsets all: 2).

	self initializeHeader.
	self initializeContent.
	self initializeExpander.

	self addChild: self expander
]

{ #category : #accessing }
GtLocalVersionElement >> initializeContent [
	content := BrVerticalFlow new
			hMatchParent;
			vFitContent
]

{ #category : #accessing }
GtLocalVersionElement >> initializeExpander [
	expander := BrExpander new hMatchParent vFitContent
			aptitude: GtCoderExpanderAptitude new;
			header: [ self header ];
			content: [ self content ]
]

{ #category : #accessing }
GtLocalVersionElement >> initializeHeader [
	header := BrHorizontalFlow new matchParent
]

{ #category : #accessing }
GtLocalVersionElement >> localVersion: aLocalVersion [
	localVersion := aLocalVersion.
	self updateView
]

{ #category : #initialization }
GtLocalVersionElement >> newVersionButtonColumnFor: anEditor [
	| column |
	column := BrFrame new
			hMatchParent;
			vFitContent;
			constraintsDo: [ :c | c linear weight: 1 ];
			yourself.
	anEditor
		ifNotNil: [ column padding: (BlInsets left: anEditor padding left).
			anEditor
				when: BlElementExtentChangedEvent
				do: [ column padding: (BlInsets left: anEditor padding left) ] ].
	^ column
]

{ #category : #initialization }
GtLocalVersionElement >> newVersionButtonWithId: anId label: aLabel action: anAction [
	^ BrButton new
		icon: BrGlamorousVectorIcons accept;
		id: anId;
		label: aLabel;
		aptitude: BrGlamorousButtonWithIconAptitude;
		action: anAction;
		constraintsDo: [ :c | c frame horizontal alignLeft ];
		yourself
]

{ #category : #initialization }
GtLocalVersionElement >> newVersionButtonsFor: aDiffElement [
	| previousColumn changedColumn gap |
	previousColumn := self
			newVersionButtonColumnFor: (aDiffElement query // GtDiffOldTextId) anyOne.
	localVersion hasPreviousVersion
		ifTrue: [ previousColumn
				addChild: (self
						newVersionButtonWithId: #'local-version-element--accept-previous-change'
						label: 'Use previous version'
						action: [ :aButton | localVersion loadPreviousChange ]) ].
	changedColumn := self
			newVersionButtonColumnFor: (aDiffElement query // GtDiffNewTextId) anyOne.
	changedColumn
		addChild: (self
				newVersionButtonWithId: BlLocalVersionAcceptVersionButtonId
				label: 'Use this version'
				action: [ :aButton | localVersion loadChange ]).
	gap := BlElement new size: 0 @ 0.
	(aDiffElement query // GtDiffSeparatorId) anyOne
		ifNotNil: [ :separator | 
			gap size: separator width @ 0.
			separator
				when: BlElementExtentChangedEvent
				do: [ gap size: separator width @ 0 ] ].
	^ BrHorizontalPane new
		hMatchParent;
		vFitContent;
		addChildren: {previousColumn.
				gap.
				changedColumn};
		yourself
]

{ #category : #accessing }
GtLocalVersionElement >> updateContent [
	| diffElement |
	content removeChildren.
	diffElement := localVersion previousDiffElement.
	diffElement constraintsDo: [ :c | c vertical fitContentLimited ].
	content
		addChild: (BrLabel new
				aptitude: BrGlamorousLabelAptitude;
				text: 'Version at ' , localVersion timeStamp printToSeconds);
		addChild: diffElement;
		addChild: (self newVersionButtonsFor: diffElement)
]

{ #category : #accessing }
GtLocalVersionElement >> updateHeader [
	header removeChildren.
	header
		addChild: (BrLabel new
				aptitude: BrGlamorousLabelAptitude;
				text: 'Version at ' , localVersion timeStamp printToSeconds)
]

{ #category : #accessing }
GtLocalVersionElement >> updateView [
	self updateHeader.
	self updateContent.
]
