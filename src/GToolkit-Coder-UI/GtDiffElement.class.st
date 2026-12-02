Class {
	#name : #GtDiffElement,
	#superclass : #BlElement,
	#traits : 'TBrLayoutResizable + TBrSizeAdjustable',
	#classTraits : 'TBrLayoutResizable classTrait + TBrSizeAdjustable classTrait',
	#instVars : [
		'leftElement',
		'rightElement',
		'syncScrollRanges',
		'ribbonPaths',
		'separatorElement',
		'styler',
		'buttonsElement',
		'progressLabel',
		'deletedLines',
		'insertedLines',
		'leftLabelElement',
		'rightLabelElement',
		'headerSeparatorElement'
	],
	#category : #'GToolkit-Coder-UI-Diff'
}

{ #category : #'instance creation' }
GtDiffElement class >> on: anObject [
	self
		deprecated: 'Please use onDiff: instead.'
		transformWith: '`@receiver on: `@arg' -> '`@receiver onDiff: `@arg'.
	^ self onDiff: anObject
]

{ #category : #'instance creation' }
GtDiffElement class >> onChange: aCompositeDiffChange [
	^ self new
		change: aCompositeDiffChange;
		scrollNext;
		yourself
]

{ #category : #'instance creation' }
GtDiffElement class >> onChangeWithoutScrolling: aCompositeDiffChange [
	^ self new
		change: aCompositeDiffChange;
		yourself
]

{ #category : #'instance creation' }
GtDiffElement class >> onDiff: aDiffBuilder [
	^ self new
		diff: aDiffBuilder;
		scrollNext;
		yourself
]

{ #category : #'instance creation' }
GtDiffElement class >> onDiffWithoutScrolling: aDiffBuilder [
	^ self new
		diff: aDiffBuilder;
		scrollNext;
		yourself
]

{ #category : #accessing }
GtDiffElement >> change: aCompositeDiffChange [
	| text fromLineEnds toLineEnds |
	deletedLines := Set new.
	insertedLines := Set new.
	fromLineEnds := self lineEndsOf: aCompositeDiffChange from.
	toLineEnds := self lineEndsOf: aCompositeDiffChange to.
	aCompositeDiffChange deletionChangesDo: 
			[:each |
			each isEmpty
				ifFalse: 
					[deletedLines
						addAll: ((self lineNumberAt: each startIndex in: fromLineEnds)
								to: (self lineNumberAt: each stopIndex in: fromLineEnds))]].
	aCompositeDiffChange insertionChangesDo: 
			[:each |
			each isEmpty
				ifFalse: 
					[insertedLines addAll: ((self lineNumberAt: each startIndex in: toLineEnds)
								to: (self lineNumberAt: each stopIndex in: toLineEnds))]].
	text := aCompositeDiffChange from asRopedText glamorousCodeFont.
	aCompositeDiffChange deletionChangesDo: 
			[:each |
			self
				highlightChange: each
				in: text
				color: (each highlightColorForTheme: self theme)].
	leftElement text: text.
	text := aCompositeDiffChange to asRopedText glamorousCodeFont.
	aCompositeDiffChange insertionChangesDo: 
			[:each |
			self
				highlightChange: each
				in: text
				color: (each highlightColorForTheme: self theme)].
	rightElement text: text.
	syncScrollRanges := GtSyncScrollRanges
				createFromChange: aCompositeDiffChange.
	self updateRibbonPaths.
	self updateProgressLabel
]

{ #category : #accessing }
GtDiffElement >> diff: aDiffBuilder [
	| leftLine rightLine |
	deletedLines := Set new.
	insertedLines := Set new.
	leftLine := 0.
	rightLine := 0.
	aDiffBuilder
		patchSequenceDoIfMatch: [ :line | 
			leftLine := leftLine + 1.
			rightLine := rightLine + 1 ]
		ifInsert: [ :line | 
			rightLine := rightLine + 1.
			insertedLines add: rightLine ]
		ifRemove: [ :line | 
			leftLine := leftLine + 1.
			deletedLines add: leftLine ].
	syncScrollRanges := GtSyncScrollRanges createFromDiff: aDiffBuilder.
	leftElement text: aDiffBuilder previousRopedText.
	rightElement text: aDiffBuilder newRopedText.
	aDiffBuilder newStyler ifNotNil: [ :aStyler | self styler: aStyler ].
	self updateRibbonPaths.
	self updateProgressLabel
]

{ #category : #'private - drawing' }
GtDiffElement >> drawMeAndChildrenOnSpartaCanvas: aCanvas [
	super drawMeAndChildrenOnSpartaCanvas: aCanvas.
	self paintRibbonBordersOnCanvas: aCanvas
]

{ #category : #drawing }
GtDiffElement >> drawOnSpartaCanvas: aCanvas [
	super drawOnSpartaCanvas: aCanvas.
	self paintRibbonBackgroundsOnCanvas: aCanvas
]

{ #category : #initialize }
GtDiffElement >> editorLook [
	^ BrGlamorousCodeEditorAptitude
]

{ #category : #accessing }
GtDiffElement >> fromLabel [
	^ leftLabelElement text asString
]

{ #category : #accessing }
GtDiffElement >> fromLabel: aText [
	leftLabelElement text: (aText ifNil: [ '' ]) asRopedText glamorousCodeSmallSize.
	self updateLabelsVisibility
]

{ #category : #accessing }
GtDiffElement >> hideButtons [
	buttonsElement visibility: BlVisibility visible
]

{ #category : #accessing }
GtDiffElement >> hideDiff [
	{leftElement.
		separatorElement.
		rightElement.
		buttonsElement} do: [ :element | element visibility: BlVisibility gone ].
	ribbonPaths := Dictionary new.
	self invalidate
]

{ #category : #private }
GtDiffElement >> highlightChange: aChange in: aText color: aColor [
	aChange isEmpty ifTrue: [ ^ self ].
	aText
		attribute: (GtDiffTextHighlightAttribute paint: aColor)
				beNotOverwritableByStyler
		from: aChange startIndex
		to: aChange stopIndex
]

{ #category : #initialization }
GtDiffElement >> initialize [
	| comparisonElement |
	super initialize.

	self layout: BlLinearLayout vertical.
	self matchParent.

	self beNormalSize.

	self
		addShortcut: (BlShortcutWithAction new
				combination: BlKeyCombination builder primary arrowDown build;
				action: [ self scrollNext ]).
	self
		addShortcut: (BlShortcutWithAction new
				combination: BlKeyCombination builder primary arrowUp build;
				action: [ self scrollPrevious ]).

	ribbonPaths := Dictionary new.
	syncScrollRanges := GtSyncScrollRanges new.
	deletedLines := Set new.
	insertedLines := Set new.

	buttonsElement := self newButtonsElement.
	buttonsElement id: GtDiffButtonsId.
	buttonsElement visibility: BlVisibility gone.
	buttonsElement
		addChildren: {self newPreviousChangeButton.
				self newProgressLabel.
				self newNextChangeButton}.

	leftElement := self newTextElement
			id: GtDiffOldTextId;
			when: BlElementScrolledEvent do: [ :e | self leftScrolled ].
	leftElement editor
		addEventHandler: (BlEventHandler
				on: BrTextEditorCursorMovedEvent
				do: [ :e | self leftCursorChanged ]);
		addEventHandler: (BlEventHandler
				on: BrTextEditorCursorAddedEvent
				do: [ :e | self leftCursorChanged ]).

	rightElement := self newTextElement
			id: GtDiffNewTextId;
			when: BlElementScrolledEvent do: [ :e | self rightScrolled ].
	rightElement editor
		addEventHandler: (BlEventHandler
				on: BrTextEditorCursorMovedEvent
				do: [ :e | self rightCursorChanged ]);
		addEventHandler: (BlEventHandler
				on: BrTextEditorCursorAddedEvent
				do: [ :e | self rightCursorChanged ]).

	leftLabelElement := self newLabelElement id: GtDiffOldLabelId.
	rightLabelElement := self newLabelElement id: GtDiffNewLabelId.
	headerSeparatorElement := BlElement new
			size: 0 @ 0;
			visibility: BlVisibility gone.
	separatorElement := self newSeparatorElement id: GtDiffSeparatorId.
	{leftLabelElement.
		rightLabelElement.
		leftElement.
		rightElement}
		do: [ :element | 
			element
				constraintsDo: [ :c | 
					c grid horizontal
						weight: 1;
						specAlignment: BlGridAlignment fill ] ].
	comparisonElement := BlElement new
			layout: (BlGridLayout horizontal columnCount: 3);
			constraintsDo: [ :c | 
				c horizontal matchParent.
				c vertical fitContentLimited ];
			addChildren: {leftLabelElement.
					headerSeparatorElement.
					rightLabelElement.
					leftElement.
					separatorElement.
					rightElement}.

	self
		addChildren: {buttonsElement.
				comparisonElement}.
	self updateProgressLabel
]

{ #category : #'event handling' }
GtDiffElement >> leftBottomFor: anInteger [
	| range element index parentBounds |
	range := self leftRange.
	parentBounds := leftElement bounds inParent inParent.
	range isEmpty ifTrue: [ ^ parentBounds top + leftElement padding top ].
	index := (anInteger max: range first) min: range last.
	element := leftElement children at: index - range first + 1.
	^ ((anInteger < range first
		ifTrue: [ element bounds top ]
		ifFalse: [ element bounds bottom ]) + leftElement bounds inParent inParent top
		max: parentBounds top) min: parentBounds bottom
]

{ #category : #private }
GtDiffElement >> leftChangeColorFor: aRange [
	^ (deletedLines anySatisfy: [ :line | aRange includesLeftLine: line ])
		ifTrue: [ self theme diffElement deletedLineBackgroundColor ]
		ifFalse: [ self theme diffElement unchangedSideBackgroundColor ]
]

{ #category : #'event handling' }
GtDiffElement >> leftCursorChanged [
	| newPosition leftLine range |
	leftLine := self leftLineForCursor ifNil: [ self leftRange first ].
	range := syncScrollRanges rangeForLeft: leftLine.
	syncScrollRanges selectRange: range.
	newPosition := syncScrollRanges rightLineFor: leftLine.
	(self rightRange includes: newPosition)
		ifFalse: [ rightElement scrollToPosition: newPosition ].
	self updateProgressLabel.
	self invalidate
]

{ #category : #accessing }
GtDiffElement >> leftEditorLook: aLook [
	leftElement aptitude: aLook
]

{ #category : #'event handling' }
GtDiffElement >> leftLineForCursor [
	leftElement editor cursors
		do: [ :each | ^ leftElement text asString lineNumberCorrespondingToIndex: each position + 1 ].
	^ nil
]

{ #category : #private }
GtDiffElement >> leftRange [
	| first |
	first := (leftElement findMinMaxChildLayoutPositions
			ifNil: [ 1 ]
			ifNotNil: [ :interval | interval first ]) max: 1.
	^ first to: first + leftElement children size - 1
]

{ #category : #'event handling' }
GtDiffElement >> leftScrolled [
	self updateRibbonPaths
]

{ #category : #accessing }
GtDiffElement >> leftStyler [
	^ leftElement editor styler
]

{ #category : #accessing }
GtDiffElement >> leftStyler: aStyler [
	leftElement editor styler: aStyler
]

{ #category : #'event handling' }
GtDiffElement >> leftTopFor: anInteger [
	| range element index |
	range := self leftRange.
	range isEmpty
		ifTrue: [ ^ leftElement bounds inParent inParent top + leftElement padding top ].
	index := (anInteger max: range first) min: range last.
	element := leftElement children at: index - range first + 1.
	^ (anInteger > range last
		ifTrue: [ element bounds bottom ]
		ifFalse: [ element bounds top ]) + leftElement bounds inParent inParent top
		max: leftElement bounds inParent inParent top
]

{ #category : #private }
GtDiffElement >> lineEndsOf: aString [
	| lineEnds |
	lineEnds := OrderedCollection new.
	aString
		lineIndicesDo: [:start :endWithoutDelimiters :end | lineEnds add: end].
	^lineEnds asArray
]

{ #category : #private }
GtDiffElement >> lineNumberAt: anIndex in: lineEnds [
	| low high |
	(lineEnds isEmpty or: [anIndex > lineEnds last]) ifTrue: [^lineEnds size].
	low := 1.
	high := lineEnds size.
	[low < high] whileTrue: 
			[| middle |
			middle := (low + high) // 2.
			anIndex <= (lineEnds at: middle)
				ifTrue: [high := middle]
				ifFalse: [low := middle + 1]].
	^low
]

{ #category : #accessing }
GtDiffElement >> moveButtonsToBottom [
	buttonsElement removeFromParent.
	buttonsElement margin: (BlInsets top: 5).
	self addChild: buttonsElement.
	self showButtons
]

{ #category : #'event handling' }
GtDiffElement >> moveCursorIn: textEditor toLine: anInteger [
	| string index |
	string := textEditor text asString.
	index := (string intervalOfLine: anInteger) first - 1.
	index < 0
		ifTrue: [ index := anInteger <= 0 ifTrue: [ 0 ] ifFalse: [ string size ] ].
	textEditor editor moveCursorTo: index
]

{ #category : #initialize }
GtDiffElement >> newButtonsElement [
	^ BrHorizontalPane new
		vFitContent;
		hMatchParent;
		margin: (BlInsets bottom: 5);
		alignCenter;
		constraintsDo: [ :c | c grid horizontal span: 3 ]
]

{ #category : #'instance creation' }
GtDiffElement >> newLabelElement [
	^ BrLabel new
		aptitude: (BrGlamorousLabelAptitude new
				foreground: self theme diffElement labelForegroundColor);
		text: '';
		hMatchParent;
		vFitContent;
		visibility: BlVisibility gone
]

{ #category : #initialize }
GtDiffElement >> newNextChangeButton [
	^ BrButton new
		aptitude: BrGlamorousButtonWithIconAptitude;
		fitContent;
		beTinySize;
		margin: (BlInsets left: 5);
		icon: BrGlamorousVectorIcons down;
		label: 'Next change';
		action: [ :aButton | self scrollNext ]
]

{ #category : #initialize }
GtDiffElement >> newPreviousChangeButton [
	^ BrButton new
		aptitude: BrGlamorousButtonWithIconAptitude;
		fitContent;
		beTinySize;
		icon: BrGlamorousVectorIcons up;
		label: 'Previous change';
		action: [ :aButton | self scrollPrevious ]
]

{ #category : #'instance creation' }
GtDiffElement >> newProgressLabel [
	^ progressLabel := BrLabel new
			fitContent;
			alignCenter;
			margin: (BlInsets left: 5);
			aptitude: (BrGlamorousLabelAptitude new
					foreground: self theme diffElement labelForegroundColor)
]

{ #category : #initialize }
GtDiffElement >> newSeparatorElement [
	^ BlElement new
		constraintsDo: [ :c |
			c vertical exact: 1.
			c horizontal exact: 0 ]
		yourself
]

{ #category : #'instance creation' }
GtDiffElement >> newTextElement [
	^ BrEditor new
		beReadOnlyWithSelection;
		hMatchParent;
		vFitContentLimited;
		aptitude: self editorLook	"border: (BlBorder paint: self theme diffElement editorBorderColor width: 1);
		"
]

{ #category : #'geometry hooks' }
GtDiffElement >> onExtentChanged [
	super onExtentChanged.

	ribbonPaths := Dictionary new.
	self updateRibbonPaths
]

{ #category : #'geometry hooks' }
GtDiffElement >> onLayout: aBounds context: aBlElementBoundsUpdateContext [
	super onLayout: aBounds context: aBlElementBoundsUpdateContext.

	ribbonPaths := Dictionary new.
	self updateRibbonPaths
]

{ #category : #hooks }
GtDiffElement >> onThemeChanged [
	super onThemeChanged.
	syncScrollRanges ifNotNil: [ self updateRibbonPaths ]
]

{ #category : #'private - drawing' }
GtDiffElement >> paintMeAndChildrenOn: aCompositorPainter offset: anOffset [
	| aCanvas |
	super paintMeAndChildrenOn: aCompositorPainter offset: anOffset.

	aCanvas := aCompositorPainter canvas.

	aCanvas transform
		by: [ :t | t translateBy: anOffset ]
		during: [ self paintRibbonBordersOnCanvas: aCanvas ]
]

{ #category : #'private - drawing' }
GtDiffElement >> paintRibbonBackgroundsOnCanvas: aCanvas [
	| leftBounds rightBounds gutterBounds |
	leftElement visibility = BlVisibility gone ifTrue: [ ^ self ].
	leftBounds := leftElement bounds inParent inParent asRectangle.
	rightBounds := rightElement bounds inParent inParent asRectangle.
	gutterBounds := leftBounds right @ 0 corner: rightBounds left @ self height.
	{leftBounds.
		rightBounds}
		do: [ :bounds | 
			aCanvas fill
				paint: (self theme diffElement editorBackgroundColor
						blocResolveColorForTheme: self theme);
				path: bounds;
				draw ].
	ribbonPaths
		keysAndValuesDo: [ :range :outline | 
			| path |
			path := outline pathOnSpartaCanvas: aCanvas of: self.
			aCanvas clip
				by: leftBounds
				during: [ aCanvas fill
						paint: (self leftChangeColorFor: range);
						path: path;
						draw ].
			aCanvas clip
				by: rightBounds
				during: [ aCanvas fill
						paint: (self rightChangeColorFor: range);
						path: path;
						draw ].
			aCanvas clip
				by: gutterBounds
				during: [ aCanvas fill
						paint: self theme diffElement connectorBackgroundColor;
						path: path;
						draw ] ]
]

{ #category : #'private - drawing' }
GtDiffElement >> paintRibbonBordersOnCanvas: aCanvas [
	| border selectedBorder |
	border := BlBorder
			paint: self theme diffElement borderColor
			width: self theme diffElement ribbonBorderWidth.
	selectedBorder := BlBorder
			paint: self theme diffElement selectedBorderColor
			width: self theme diffElement ribbonBorderWidth.
	ribbonPaths
		keysAndValuesDo: [ :range :outline | 
			BlOutskirts inside
				drawBorder: (range isSelected ifTrue: [ selectedBorder ] ifFalse: [ border ])
				path: (outline pathOnSpartaCanvas: aCanvas of: self)
				onSpartaCanvas: aCanvas ]
]

{ #category : #'private - drawing' }
GtDiffElement >> ribbonCornerRadius [
	^ self theme diffElement ribbonCornerRadius
]

{ #category : #'private - drawing' }
GtDiffElement >> ribbonPathFor: aSyncScrollRange [
	| leftTop leftBottom rightTop rightBottom leftBounds rightBounds leftRadius rightRadius connectorMiddle |
	leftTop := self leftTopFor: aSyncScrollRange leftFirst + 1.
	leftBottom := self leftBottomFor: aSyncScrollRange leftLast.
	rightTop := self rightTopFor: aSyncScrollRange rightFirst + 1.
	rightBottom := self rightBottomFor: aSyncScrollRange rightLast.
	aSyncScrollRange isLeftEmpty
		ifTrue: [ leftBottom := leftTop + self theme diffElement ribbonBorderWidth ].
	aSyncScrollRange isRightEmpty
		ifTrue: [ rightBottom := rightTop + self theme diffElement ribbonBorderWidth ].
	leftBounds := leftElement bounds inParent inParent.
	rightBounds := rightElement bounds inParent inParent.
	connectorMiddle := (leftBounds right + rightBounds left) / 2.
	leftRadius := self ribbonCornerRadius min: ((leftBottom - leftTop) / 2 max: 0).
	rightRadius := self ribbonCornerRadius
			min: ((rightBottom - rightTop) / 2 max: 0).
	^ BlSvgPath new
		build: [ :path | 
			path
				absolute;
				moveTo: leftBounds left @ (leftTop + leftRadius);
				curveVia: leftBounds left @ leftTop
					to: (leftBounds left + leftRadius) @ leftTop;
				lineTo: leftBounds right @ leftTop;
				curveVia: connectorMiddle @ leftTop
					and: connectorMiddle @ rightTop
					to: rightBounds left @ rightTop;
				lineTo: (rightBounds right - rightRadius) @ rightTop;
				curveVia: rightBounds right @ rightTop
					to: rightBounds right @ (rightTop + rightRadius);
				lineTo: rightBounds right @ (rightBottom - rightRadius);
				curveVia: rightBounds right @ rightBottom
					to: (rightBounds right - rightRadius) @ rightBottom;
				lineTo: rightBounds left @ rightBottom;
				curveVia: connectorMiddle @ rightBottom
					and: connectorMiddle @ leftBottom
					to: leftBounds right @ leftBottom;
				lineTo: (leftBounds left + leftRadius) @ leftBottom;
				curveVia: leftBounds left @ leftBottom
					to: leftBounds left @ (leftBottom - leftRadius);
				close ]
		viewbox: (0 @ 0 extent: self extent)
]

{ #category : #'event handling' }
GtDiffElement >> rightBottomFor: anInteger [
	| range element index parentBounds |
	range := self rightRange.
	parentBounds := rightElement bounds inParent inParent.
	range isEmpty ifTrue: [ ^ parentBounds top + rightElement padding top ].
	index := (anInteger max: range first) min: range last.
	element := rightElement children at: index - range first + 1.
	^ ((anInteger < range first
		ifTrue: [ element bounds top ]
		ifFalse: [ element bounds bottom ])
		+ rightElement bounds inParent inParent top max: parentBounds top)
		min: parentBounds bottom
]

{ #category : #private }
GtDiffElement >> rightChangeColorFor: aRange [
	^ (insertedLines anySatisfy: [ :line | aRange includesRightLine: line ])
		ifTrue: [ self theme diffElement addedLineBackgroundColor ]
		ifFalse: [ self theme diffElement unchangedSideBackgroundColor ]
]

{ #category : #'event handling' }
GtDiffElement >> rightCursorChanged [
	| newPosition rightLine range |
	rightLine := self rightLineForCursor ifNil: [ self rightRange first ].
	range := syncScrollRanges rangeForRight: rightLine.
	syncScrollRanges selectRange: range.
	newPosition := syncScrollRanges leftLineFor: rightLine.
	(self leftRange includes: newPosition)
		ifFalse: [ leftElement scrollToPosition: newPosition ].
	self updateProgressLabel.
	self invalidate
]

{ #category : #accessing }
GtDiffElement >> rightEditorLook: aLook [
	rightElement aptitude: aLook
]

{ #category : #'event handling' }
GtDiffElement >> rightLineForCursor [
	rightElement editor cursors
		do: [ :each | ^ rightElement text asString lineNumberCorrespondingToIndex: each position + 1 ].
	^ nil
]

{ #category : #private }
GtDiffElement >> rightRange [
	| first |
	first := (rightElement findMinMaxChildLayoutPositions
			ifNil: [ 1 ]
			ifNotNil: [ :interval | interval first ]) max: 1.
	^ first to: first + rightElement children size - 1
]

{ #category : #'event handling' }
GtDiffElement >> rightScrolled [
	self updateRibbonPaths
]

{ #category : #accessing }
GtDiffElement >> rightStyler [
	^ rightElement editor styler
]

{ #category : #accessing }
GtDiffElement >> rightStyler: aStyler [
	rightElement editor styler: aStyler
]

{ #category : #'event handling' }
GtDiffElement >> rightTopFor: anInteger [
	| range element index |
	range := self rightRange.
	range isEmpty ifTrue: [ ^ rightElement bounds inParent inParent top + rightElement padding top ].
	index := (anInteger max: range first) min: range last.
	element := rightElement children at: index - range first + 1.
	^ (anInteger > range last
		ifTrue: [ element bounds bottom ]
		ifFalse: [ element bounds top ]) + rightElement bounds inParent inParent top
		max: rightElement bounds inParent inParent top
]

{ #category : #'event handling' }
GtDiffElement >> scrollNext [
	| range |
	range := syncScrollRanges selectNext.
	range ifNil: [ ^ self ].
	leftElement scrollToPosition: range leftFirst + 1.
	rightElement scrollToPosition: range rightFirst + 1.
	self updateProgressLabel
]

{ #category : #'event handling' }
GtDiffElement >> scrollPrevious [
	| range |
	range := syncScrollRanges selectPrevious.
	range ifNil: [ ^ self ].
	leftElement scrollToPosition: range leftFirst + 1.
	rightElement scrollToPosition: range rightFirst + 1.
	self updateProgressLabel
]

{ #category : #accessing }
GtDiffElement >> showButtons [
	buttonsElement visibility: BlVisibility visible
]

{ #category : #accessing }
GtDiffElement >> styler [
	^ styler
]

{ #category : #accessing }
GtDiffElement >> styler: anObject [
	styler := anObject.
	styler
		ifNotNil: [ leftElement styler: styler.
			rightElement styler: styler ]
]

{ #category : #accessing }
GtDiffElement >> toLabel [
	^ rightLabelElement text asString
]

{ #category : #accessing }
GtDiffElement >> toLabel: aText [
	rightLabelElement
		text: (aText ifNil: [ '' ]) asRopedText glamorousCodeSmallSize.
	self updateLabelsVisibility
]

{ #category : #private }
GtDiffElement >> updateLabelsVisibility [
	| visibility |
	visibility := (self fromLabel isEmpty and: [ self toLabel isEmpty ])
			ifTrue: [ BlVisibility gone ]
			ifFalse: [ BlVisibility visible ].
	{leftLabelElement.
		headerSeparatorElement.
		rightLabelElement} do: [ :element | element visibility: visibility ]
]

{ #category : #initialize }
GtDiffElement >> updateProgressLabel [
	| progress |
	progress := syncScrollRanges selectedProgress.
	progressLabel
		text: (progress first printString , '/' , progress last printString) asRopedText
				glamorousRegularFont
]

{ #category : #updating }
GtDiffElement >> updateRibbonPaths [
	| ranges |
	leftElement visibility = BlVisibility gone
		ifTrue: [ ribbonPaths := Dictionary new.
			self invalidate.
			^ self ].
	ribbonPaths := Dictionary new.
	ranges := syncScrollRanges
			rangesForLeft: self leftRange
			andRight: self rightRange.
	ranges
		do: [ :each | 
			each isDifference
				ifTrue: [ ribbonPaths at: each put: (self ribbonPathFor: each) ] ].
	self invalidate
]
