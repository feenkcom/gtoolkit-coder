Class {
	#name : #GtSourceCoderCollapsedContentElement,
	#superclass : #GtSourceCoderContentElement,
	#instVars : [
		'label',
		'addOns',
		'content',
		'previews'
	],
	#category : #'GToolkit-Coder-UI-Coder - Source'
}

{ #category : #initialization }
GtSourceCoderCollapsedContentElement >> initialize [
	super initialize.

	content := BlElement new
			layout: BlLinearLayout horizontal;
			constraintsDo: [ :c | 
				c horizontal matchParent.
				c vertical fitContent ].

	label := self newLabel.
	addOns := self newAddOnsContainer.

	previews := Dictionary new.

	content
		addChildren: {label.
				addOns}.
	self addChild: content.
	self
		addAptitude: (BrGlamorousWithExplicitContextMenuAptitude
				menu: [ self createHeaderContextMenu ])
]

{ #category : #'instance creation' }
GtSourceCoderCollapsedContentElement >> newAddOnsContainer [
	^ BrHorizontalPane new
		matchParent;
		alignCenterLeft;
		withAsyncFutureDo: [ :anElementFuture |
			anElementFuture
				executionConfiguration: GtSingleCoderViewModel methodAddOnsExecutionConfiguration;
				whenSuccess: [ :aContainer :theAddOns |
					aContainer removeChildren.
					theAddOns previews do: [ :eachAddOn |
						| eachAddOnElement |

						eachAddOnElement := previews
							at: eachAddOn id
							ifAbsentPut: [ eachAddOn stencil asElement ].
						
						eachAddOn dataBinder
							element: eachAddOnElement;
							coderViewModel: textualCoderViewModel;
							build.

						aContainer addChild: eachAddOnElement ] ];
				whenError: [ :aContainer :anError |
					aContainer removeChildren.
					aContainer addChild: (BrLabel new aptitude: BrGlamorousLabelAptitude; text: anError printString) ];
				whenPending: [ :aContainer | ] ];
		withAsyncPromiseDo: [ :anElementPromise |
			anElementPromise
				whenSuccess: [ :aContainer :theAddOns |
					aContainer removeChildren.
					theAddOns previews do: [ :eachAddOn |
						| eachAddOnElement |

						eachAddOnElement := previews
							at: eachAddOn id
							ifAbsentPut: [ eachAddOn stencil asElement ].
						
						eachAddOn dataBinder
							element: eachAddOnElement;
							coderViewModel: textualCoderViewModel;
							build.

						aContainer addChild: eachAddOnElement ] ];
				whenError: [ :aContainer :anError |
					aContainer removeChildren.
					aContainer addChild: (BrLabel new aptitude: BrGlamorousLabelAptitude; text: anError printString) ];
				whenPending: [ :aContainer | ] ]
]

{ #category : #'instance creation' }
GtSourceCoderCollapsedContentElement >> newLabel [
	^ BlAttributedTextElement new
		id: GtSourceCoderCollapsedTextId;
		editorMeasurement;
		bold;
		defaultFont: self theme editor defaultCodeFont;
		foreground: self theme label defaultTextForeground;
		withAsyncPromiseDo: [ :anElementPromise | 
			anElementPromise
				whenSuccess: [ :aLabel :aText | aLabel text: aText asRopedText ];
				whenError: [ :aLabel :anError | aLabel text: anError printString asRopedText ];
				whenPending: [ :aLabel | aLabel text: '' asRopedText ] ]
]

{ #category : #'api - textual coder view model' }
GtSourceCoderCollapsedContentElement >> onTextualCoderViewModelChanged [
	super onTextualCoderViewModelChanged.
	
	self updateCollapsedTextLabel.
	addOns removeChildren.
	addOns asyncFuture future: textualCoderViewModel addOnsFuture
]

{ #category : #'private - event handling' }
GtSourceCoderCollapsedContentElement >> onViewModelTextChanged: anAnnouncement [
	self hasTextualCoderViewModel ifFalse: [ ^ self ].
	anAnnouncement textualCoderViewModel = self textualCoderViewModel
		ifFalse: [ ^ self ].

	BlTaskAction enqueueElement: self action: [ self updateCollapsedTextLabel ]
]

{ #category : #'api - textual coder view model' }
GtSourceCoderCollapsedContentElement >> subscribeToTextualCoderViewModel [
	super subscribeToTextualCoderViewModel.
	
	textualCoderViewModel weak
		when: GtTextualCoderViewModelTextChanged
		send: #onViewModelTextChanged:
		to: self
]

{ #category : #'api - textual coder view model' }
GtSourceCoderCollapsedContentElement >> unsubscribeFromTextualCoderViewModel [
	super unsubscribeFromTextualCoderViewModel.
	
	textualCoderViewModel unsubscribe: self
]

{ #category : #'private - update' }
GtSourceCoderCollapsedContentElement >> updateCollapsedTextLabel [
	label asyncPromise promise: textualCoderViewModel collapsedTextPromise
]
