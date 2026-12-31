Class {
	#name : #GtInlineDiffElementExamples,
	#superclass : #Object,
	#category : #'GToolkit-Coder-Examples-Diff'
}

{ #category : #asserting }
GtInlineDiffElementExamples >> assertHighlightOf: aString uses: aColorSelector in: aTextElement [
	| text start attribute expected style |
	text := aTextElement text.
	start := text asString findString: aString.
	self assert: start > 0.
	attribute := (text attributesAt: start)
			detect: [ :each | each isKindOf: BlTextUnderlayAttribute ].
	start
		to: start + aString size - 1
		do: [ :index | self assert: ((text attributesAt: index) includes: attribute) ].
	style := BlTextFontAndStyleBuilder new.
	attribute applyOnFontAndStyleBuilder: style theme: aTextElement theme.
	expected := (aTextElement theme diffElement perform: aColorSelector)
			blocResolveColorForTheme: aTextElement theme.
	self assert: style background equals: expected
]

{ #category : #asserting }
GtInlineDiffElementExamples >> assertReplacementHighlightsIn: aDiff [
	self
		assertHighlightOf: 'Old wording.'
		uses: #deletedTextBackgroundColor
		in: (self removedTextIn: aDiff).
	self
		assertHighlightOf: 'New wording.'
		uses: #addedTextBackgroundColor
		in: aDiff editor
]

{ #category : #asserting }
GtInlineDiffElementExamples >> assertSingleReadOnlyEditorIn: aDiff [
	| selectableEditors |
	selectableEditors := OrderedCollection new.
	aDiff
		allChildrenDepthFirstDo: [ :each | 
			((each isKindOf: BrEditor)
				and: [ each editor editorMode isKindOf: BrTextEditorReadonlyWithSelectionMode ])
				ifTrue: [ selectableEditors add: each ] ].
	self assert: selectableEditors asArray equals: {aDiff editor}.
	self assert: aDiff editor isReadOnly
]

{ #category : #examples }
GtInlineDiffElementExamples >> displaysLineEndingChanges [
	<gtExample>
	<return: #BlScripter>
	| scripter original revised |
	original := 'Keep this line.' , String cr , 'Résumé' , String crlf.
	revised := 'Keep this line.' , String cr , 'Résumé' , String lf.
	scripter := self
			scripterFrom: 'Draft'
			to: 'Draft' , String cr
			extent: 500 @ 220.
	scripter
		checkStep: [ :step | 
			step
				onModel;
				do: [ :diff | 
					self assert: diff editor text asString equals: 'Draft' , String cr.
					self
						assert: (self removedTextStringsIn: diff)
						equals: #('Draft [no EOL → CR]') ] ].
	scripter
		doStep: [ :step | 
			step
				onModel;
				block: [ :diff | 
					diff
						diffBuilder: (GtDiffBuilder new
								from: original;
								to: revised;
								splitter: GtLineDiffSplitter new;
								yourself) ] ].
	scripter
		checkStep: [ :step | 
			step
				onModel;
				do: [ :diff | 
					self assert: diff from equals: original.
					self assert: diff to equals: revised.
					self assert: diff editor text asString equals: revised.
					self
						assert: (self removedTextStringsIn: diff)
						equals: #('Résumé [CRLF → LF]') ] ].
	^ scripter
]

{ #category : #examples }
GtInlineDiffElementExamples >> displaysWhitespaceOnlyChanges [
	<gtExample>
	<return: #BlScripter>
	| scripter original revised |
	original := 'A word'.
	revised := 'A' , String tab , 'word '.
	scripter := self
			scripterFrom: original
			to: revised
			extent: 500 @ 220.
	scripter
		checkStep: [ :step | 
			step
				onModel;
				do: [ :diff | 
					self assert: diff from equals: original.
					self assert: diff to equals: revised.
					self assert: diff editor text asString equals: revised.
					self assert: (self removedTextStringsIn: diff) equals: #('A·word') ] ].
	^ scripter
]

{ #category : #examples }
GtInlineDiffElementExamples >> narrowDiffWraps [
	<gtExample>
	<return: #BlScripter>
	| previous proposed wide narrow |
	previous := 'The draft uses a sufficiently long sentence to demonstrate how a removal wraps inside a narrow pane.'.
	proposed := 'The proposed wording also wraps when the preview is constrained to a narrow pane.'.
	wide := self
			scripterFrom: previous
			to: proposed
			extent: 700 @ 260.
	narrow := self
			scripterFrom: previous
			to: proposed
			extent: 180 @ 260.
	narrow
		checkStep: [ :step | 
			step
				label: 'The current line and its removal adornment wrap inside the narrow preview';
				onModel;
				do: [ :diff | 
					| removedText |
					removedText := self removedTextIn: diff.
					self assert: diff editor width <= narrow extent x.
					self assert: removedText width <= diff editor width.
					self assert: removedText height > (self removedTextIn: wide model) height.
					self
						assert: diff editor children first height > wide model editor children first height.
					self assert: removedText text asString equals: previous.
					self assert: diff editor text asString equals: proposed ] ].
	^ narrow
]

{ #category : #asserting }
GtInlineDiffElementExamples >> removedTextIn: aDiff [
	| adornments |
	adornments := (aDiff editor query // #inlineDiffRemovedText) all.
	self assert: adornments size equals: 1.
	^ adornments first
]

{ #category : #support }
GtInlineDiffElementExamples >> removedTextStringsIn: aDiff [
	^ (aDiff editor query // #inlineDiffRemovedText) all
		collect: [ :removedEditor | removedEditor text asString ]
]

{ #category : #examples }
GtInlineDiffElementExamples >> rendersDeletionBetweenCrAndLf [
	<gtExample>
	<return: #BlScripter>
	| original revised builder diff scripter |
	original := 'A' , String cr , 'X' , String lf , 'B'.
	revised := 'A' , String crlf , 'B'.
	builder := GtDiffBuilder new
			from: original;
			to: revised;
			splitter: GtNullDiffSplitter new;
			yourself.
	diff := GtInlineDiffElement onDiffBuilder: builder.
	scripter := BlScripter new
			extent: 500 @ 180;
			model: diff;
			element: diff;
			yourself.
	scripter
		checkStep: [ :step | 
			step
				label: 'Render the old character without dividing the current CRLF';
				onModel;
				do: [ :element | 
					self assert: element editor text asString equals: revised.
					self assert: (self removedTextIn: element) text asString equals: 'X' ] ].
	^ scripter
]

{ #category : #examples }
GtInlineDiffElementExamples >> rendersEmptySides [
	<gtExample>
	<return: #BlScripter>
	| element scripter |
	element := GtInlineDiffElement from: '' to: ''.
	self assert: element editor text asString isEmpty.
	element
		diffBuilder: (GtDiffBuilder new
				from: '';
				to: String lf;
				splitter: GtLineDiffSplitter new;
				yourself).
	self assert: element editor text asString equals: String lf.
	self
		assert: ((element editor text attributesAt: 1)
				anySatisfy: [ :attribute | attribute isKindOf: BlTextUnderlayAttribute ]).
	scripter := self
			scripterFrom: 'Draft' , String lf , String lf
			to: ''
			extent: 500 @ 220.
	scripter
		checkStep: [ :step | 
			step
				onModel;
				do: [ :diff | 
					self assert: diff editor text asString isEmpty.
					self
						assert: (self removedTextStringsIn: diff)
						equals: {'Draft' , String cr , '[blank line]'} ] ].
	^ scripter
]

{ #category : #examples }
GtInlineDiffElementExamples >> rendersReplacementInOneColumn [
	<gtExample>
	<return: #BlScripter>
	| previous proposed scripter |
	previous := String cr join: #('Keep this line.' 'Old wording.').
	proposed := String cr join: #('Keep this line.' 'New wording.').
	scripter := self
			scripterFrom: previous
			to: proposed
			extent: 560 @ 200.
	scripter
		checkStep: [ :step | 
			step
				label: 'Display the current draft and render the old wording as an adornment';
				onModel;
				do: [ :diff | 
					self assert: diff from equals: previous.
					self assert: diff to equals: proposed.
					self assertSingleReadOnlyEditorIn: diff.
					self assert: diff editor text asString equals: proposed.
					self
						assert: (self removedTextIn: diff) text asString
						equals: 'Old wording.'.
					self
						assert: ((diff editor text attributesAt: proposed size)
								anySatisfy: [ :attribute | (attribute isKindOf: BrTextAdornmentAttribute) and: [ attribute shouldAppend ] ]).
					self
						assert: ((diff editor text attributesAt: 1)
								anySatisfy: [ :attribute | attribute isKindOf: BlTextUnderlayAttribute ])
								not.
					self assertReplacementHighlightsIn: diff ] ].
	^ scripter
]

{ #category : #examples }
GtInlineDiffElementExamples >> rendersWordDiffFromBuilder [
	<gtExample>
	<return: #BlScripter>
	| original revised builder diff scripter |
	original := 'One brave cat.'.
	revised := 'One calm cat.'.
	builder := GtDiffBuilder new
			from: original;
			to: revised;
			splitter: GtCharacterGroupDiffSplitter words includeWhitespace;
			yourself.
	diff := GtInlineDiffElement onDiffBuilder: builder.
	diff theme: BrGlamorousLightTheme new.
	scripter := BlScripter new
			extent: 560 @ 180;
			model: diff;
			element: diff;
			yourself.
	scripter
		checkStep: [ :step | 
			step
				label: 'Use the supplied word splitter for the highlight and old wording';
				onModel;
				do: [ :element | 
					| removedText start stop |
					self assert: element editor text asString equals: revised.
					self
						assertHighlightOf: 'calm'
						uses: #addedTextBackgroundColor
						in: element editor.
					start := revised findString: 'calm'.
					stop := start + 'calm' size - 1.
					1
						to: revised size
						do: [ :index | 
							(index between: start and: stop)
								ifFalse: [ self
										assert: ((element editor text attributesAt: index)
												anySatisfy: [ :attribute | attribute isKindOf: BlTextUnderlayAttribute ])
												not ] ].
					removedText := self removedTextIn: element.
					self assert: removedText text asString equals: 'brave'.
					self assert: removedText width < element editor width ] ].
	^ scripter
]

{ #category : #support }
GtInlineDiffElementExamples >> scripterFrom: previous to: proposed extent: anExtent [
	| diff |
	diff := GtInlineDiffElement from: previous to: proposed.
	diff theme: BrGlamorousLightTheme new.
	^ BlScripter new
		extent: anExtent;
		model: diff;
		element: diff;
		yourself
]

{ #category : #examples }
GtInlineDiffElementExamples >> selectingCurrentTextSkipsAdornments [
	<gtExample>
	<return: #BlScripter>
	| prefix suffix previous proposed scripter |
	prefix := 'Keep CRLF.' , String crlf.
	suffix := String lf , 'Keep CR.' , String cr , 'Done.'.
	previous := prefix , 'Old wording.' , suffix.
	proposed := prefix , 'New wording.' , suffix.
	scripter := self
			scripterFrom: previous
			to: proposed
			extent: 560 @ 220.
	scripter
		doStep: [ :step | 
			step
				label: 'Select all text in the editor';
				onModel;
				block: [ :diff | 
					diff editor selecter
						all;
						select ] ].
	scripter
		checkStep: [ :step | 
			step
				label: 'The selection contains only the current draft and keeps its line endings';
				onModel;
				do: [ :diff | 
					self assert: diff editor editor selectedText asString equals: proposed.
					self
						assert: (self removedTextIn: diff) text asString
						equals: 'Old wording.' ] ].
	^ scripter
]

{ #category : #examples }
GtInlineDiffElementExamples >> showsSharedLinesOnceAcrossChanges [
	<gtExample>
	<return: #BlScripter>
	| scripter original revised |
	original := (String lf join: #('Before' 'First' 'Old wording' 'Middle' 'Tail'))
			, String lf.
	revised := (String lf join: #('First' 'New wording' 'Middle')) , String lf.
	scripter := self
			scripterFrom: original
			to: revised
			extent: 500 @ 260.
	scripter
		checkStep: [ :step | 
			step
				onModel;
				do: [ :diff | 
					self assert: diff editor text asString equals: revised.
					self
						assert: (self removedTextStringsIn: diff)
						equals: #('Before' 'Old wording' 'Tail') ] ].
	^ scripter
]

{ #category : #examples }
GtInlineDiffElementExamples >> updatesHighlightsWhenThemeChanges [
	<gtExample>
	<return: #BlScripter>
	| scripter theme |
	scripter := self rendersReplacementInOneColumn.
	theme := BrGlamorousDarkTheme new.
	scripter
		doStep: [ :step | 
			step
				label: 'Switch to the dark theme';
				onModel;
				block: [ :diff | diff theme: theme ] ].
	scripter
		checkStep: [ :step | 
			step
				label: 'The current text and the adornment use the new theme palette';
				onModel;
				do: [ :diff | 
					self assert: diff editor theme == theme.
					self assert: (self removedTextIn: diff) theme == theme.
					self assertReplacementHighlightsIn: diff ] ].
	^ scripter
]
