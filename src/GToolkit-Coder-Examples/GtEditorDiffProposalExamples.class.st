Class {
	#name : #GtEditorDiffProposalExamples,
	#superclass : #Object,
	#category : #'GToolkit-Coder-Examples-Diff'
}

{ #category : #examples }
GtEditorDiffProposalExamples >> acceptsAllRemainingChangesInOneUndoStep [
	<gtExample>
	<return: #BlScripter>
	| scripter editor model buffer previousText undoCount |
	scripter := self
			scripterFrom: 'A brave cat on a tiny mat.' , String crlf , 'The tail ends here.'
			to: 'A calm cat on a much larger mat.' , String crlf , 'The tail stops here.'
					, String tab , String lf.
	editor := scripter element.
	model := editor editor.
	buffer := model text.
	self moveCaretInto: 'brave' in: scripter.
	scripter editor
		typeText: 'X';
		play.
	previousText := editor text asString.
	self assert: (previousText includesSubstring: 'brXave').
	undoCount := model history undoCommands size.
	scripter
		doStep: [ :step | 
			step
				label: 'Accept the rebased suggestions in the existing editor';
				onSelf;
				block: [ :anEditor | self assert: scripter model acceptAll ] ].
	self
		assert: editor text asString
		equals: 'A brXave cat on a much larger mat.' , String crlf , 'The tail stops here.'
				, String tab , String lf.
	self assert: model text == buffer.
	self assert: model history undoCommands size equals: undoCount + 1.
	self assert: scripter model isActive not.
	self assertPreviewIsGoneIn: editor.
	scripter
		doStep: [ :step | 
			step
				label: 'Undo all accepted suggestions together';
				onSelf;
				block: [ :anEditor | anEditor editor undo ] ].
	self assert: editor text asString equals: previousText.
	^ scripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> acceptsCoincidentInsertionsInProposalOrder [
	<gtExample>
	<return: #BlScripter>
	| scripter editor |
	scripter := self scripterFrom: 'First x Last' to: 'First A x B Last'.
	editor := scripter element.
	scripter
		doStep: [ :step | 
			step
				label: 'Remove the character between the insertion points';
				onSelf;
				block: [ :anEditor | 
					anEditor editor deleter
						from: 6 to: 7;
						delete ] ].
	self assert: editor text asString equals: 'First  Last'.
	scripter
		doStep: [ :step | 
			step
				label: 'Accept both suggestions at their shared position';
				onSelf;
				block: [ :anEditor | self assert: scripter model acceptAll ] ].
	self assert: editor text asString equals: 'First A  B Last'.
	self assertPreviewIsGoneIn: editor.
	^ scripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> acceptsDeletionFromDropdown [
	<gtExample>
	<return: #BlScripter>
	| scripter editor deletionButton |
	scripter := self opensDropdownForDeletion.
	editor := scripter element.
	deletionButton := (editor query // #inlineDiffProposalDeletion) all first.
	scripter
		clickStep: [ :step | 
			step
				label: 'Click the empty handle to close the deletion dropdown';
				onSpaceRoot;
				id: #inlineDiffProposalHandle ].
	self assertDropdownClosedIn: scripter.
	self assert: deletionButton visibility equals: BlVisibility visible.
	self assert: editor text asString equals: 'one two three'.
	scripter clickStep: [ :step | step id: #inlineDiffProposalDeletion ].
	self clickDropdownAction: #inlineDiffProposalAccept in: scripter.
	self assert: editor text asString equals: 'one three'.
	self assert: scripter model isActive not.
	self assertPreviewIsGoneIn: editor.
	^ scripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> acceptsInsertionsAtEitherSelectionBoundary [
	<gtExample>
	<return: #BlScripter>
	| scripter editor selection |
	scripter := self scripterFrom: 'First x Last.' to: 'First A x B Last very.'.
	editor := scripter element.
	selection := BlSelection from: 6 to: 8.
	scripter
		doStep: [ :step | 
			step
				label: 'Accept insertions anchored at the two selection boundaries';
				onSelf;
				block: [ :anEditor | self assert: (scripter model acceptAllWithin: {selection}) ] ].
	self assert: editor text asString equals: 'First A x B Last.'.
	self assert: editor editor history undoCommands size equals: 1.
	self assert: (self proposalTextsIn: editor) equals: #(' very').
	^ scripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> acceptsOnlyCompleteSelectedChangesInOneUndoStep [
	<gtExample>
	<return: #BlScripter>
	| scripter editor model original selection undoCount |
	original := 'A brave cat on a tiny mat before a dark gate.'.
	scripter := self
			scripterFrom: original
			to: 'A calm cat on a large mat before a bright gate.'.
	editor := scripter element.
	model := editor editor.
	undoCount := model history undoCommands size.
	selection := BlSelection from: 0 to: (original findString: 'tiny') + 1.
	self assert: (scripter model hasChangesWithin: {selection}).
	scripter
		doStep: [ :step | 
			step
				label: 'Accept changes completely contained in the selection';
				onSelf;
				block: [ :anEditor | self assert: (scripter model acceptAllWithin: {selection}) ] ].
	self
		assert: editor text asString
		equals: 'A calm cat on a tiny mat before a dark gate.'.
	self assert: model history undoCommands size equals: undoCount + 1.
	self assert: (self proposalTextsIn: editor) equals: #('large' 'bright').
	scripter
		doStep: [ :step | 
			step
				label: 'Undo the selected acceptance';
				onSelf;
				block: [ :anEditor | anEditor editor undo ] ].
	self assert: editor text asString equals: original.
	self assert: (self proposalTextsIn: editor) equals: #('large' 'bright').
	^ scripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> acceptsOpenDeletionWithEnter [
	<gtExample>
	<return: #BlScripter>
	| scripter editor |
	scripter := self opensDropdownForDeletion.
	editor := scripter element.
	(scripter keyPress: BlKeyboardKey return)
		label: 'Press Enter to apply the deletion';
		play.
	self assertDropdownClosedIn: scripter.
	self assert: editor text asString equals: 'one three'.
	self assert: editor editor history undoCommands size equals: 1.
	self assert: scripter model isActive not.
	self assertPreviewIsGoneIn: editor.
	^ scripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> acceptsOpenProposalWithEnter [
	<gtExample>
	<return: #BlScripter>
	| scripter editor |
	scripter := self
			scripterFrom: 'A brave cat on a tiny mat.'
			to: 'A calm cat on a large mat.'.
	editor := scripter element.
	self openDropdownFor: 'large' in: scripter.
	(scripter keyPress: BlKeyboardKey return)
		label: 'Press Enter immediately after opening the proposal';
		play.
	self assertDropdownClosedIn: scripter.
	self assert: editor text asString equals: 'A brave cat on a large mat.'.
	self assert: (self proposalTextsIn: editor) equals: #('calm').
	self assert: editor editor history undoCommands size equals: 1.
	scripter
		doStep: [ :step | 
			step
				label: 'Undo the accepted suggestion in one step';
				onSelf;
				block: [ :anEditor | anEditor editor undo ] ].
	self assert: editor text asString equals: 'A brave cat on a tiny mat.'.
	self assert: (self proposalTextsIn: editor) equals: #('calm').
	self assert: editor editor history undoCommands isEmpty.
	^ scripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> acceptsProposalInOneUndoStep [
	<gtExample>
	<return: #BlScripter>
	| scripter editor buffer |
	scripter := self showsProposedTextInEditableEditor.
	editor := scripter element.
	buffer := editor editor text.
	self openDropdownFor: 'calm' in: scripter.
	self clickDropdownAction: #inlineDiffProposalAccept in: scripter.
	self assert: editor text asString equals: 'One calm cat.'.
	self assert: editor editor text == buffer.
	self assert: editor editor history undoCommands size equals: 1.
	self assert: scripter model isActive not.
	self assertPreviewIsGoneIn: editor.
	scripter
		doStep: [ :step | 
			step
				label: 'Undo the accepted change in the existing editor';
				onSelf;
				block: [ :anEditor | anEditor editor undo ] ].
	self assert: editor text asString equals: 'One brave cat.'.
	self assertPreviewIsGoneIn: editor.
	^ scripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> acceptsRemainingProposalAfterCharactersShift [
	<gtExample>
	<return: #BlScripter>
	| scripter editor |
	scripter := self
			scripterFrom: 'A brave cat on a tiny mat.'
			to: 'A calm cat on a large mat.'.
	editor := scripter element.
	self assert: (self proposalTextsIn: editor) equals: #('calm' 'large').
	self openDropdownFor: 'calm' in: scripter.
	self clickDropdownAction: #inlineDiffProposalAccept in: scripter.
	self assert: editor text asString equals: 'A calm cat on a tiny mat.'.
	self assert: scripter model isActive.
	self assert: (self proposalTextsIn: editor) equals: #('large').
	self openDropdownFor: 'large' in: scripter.
	self clickDropdownAction: #inlineDiffProposalAccept in: scripter.
	self assert: editor text asString equals: 'A calm cat on a large mat.'.
	self assert: editor editor history undoCommands size equals: 2.
	self assert: scripter model isActive not.
	self assertPreviewIsGoneIn: editor.
	^ scripter
]

{ #category : #support }
GtEditorDiffProposalExamples >> actionsPanelIn: aScripter [
	| panels |
	panels := (aScripter space root query // #inlineDiffProposalActions) all.
	self assert: panels size equals: 1.
	^ panels first
]

{ #category : #asserting }
GtEditorDiffProposalExamples >> assertDropdownClosedIn: aScripter [
	#(inlineDiffProposalActions inlineDiffProposalHandle)
		do: [ :id | self assert: (aScripter space root query // id) all isEmpty ]
]

{ #category : #asserting }
GtEditorDiffProposalExamples >> assertHighlightedRemoval: aString in: anEditor [
	| text start stop removal style |
	text := anEditor text.
	start := text asString findString: aString.
	self assert: start > 0.
	stop := start + aString size - 1.
	removal := (text attributesAt: start)
			detect: [ :attribute | attribute isKindOf: GtEditorDiffProposalRemovalAttribute ].
	1
		to: text size
		do: [ :index | 
			self
				assert: ((text attributesAt: index)
						anySatisfy: [ :attribute | attribute isKindOf: GtEditorDiffProposalRemovalAttribute ])
				equals: (index between: start and: stop) ].
	style := BlTextFontAndStyleBuilder new.
	removal applyOnFontAndStyleBuilder: style theme: anEditor theme.
	self
		assert: style background
		equals: (anEditor theme diffElement deletedTextBackgroundColor
				blocResolveColorForTheme: anEditor theme)
]

{ #category : #asserting }
GtEditorDiffProposalExamples >> assertIconControlsIn: anActionsPanel [
	self assert: (anActionsPanel query // BrButton) all size equals: 2.
	#(inlineDiffProposalAccept inlineDiffProposalDismiss)
		do: [ :id | 
			| buttons button |
			buttons := (anActionsPanel query // id) all.
			self assert: buttons size equals: 1.
			button := buttons first.
			self assert: (button aptitude isKindOf: BrGlamorousButtonWithIconAptitude).
			self assert: button icon notNil ]
]

{ #category : #asserting }
GtEditorDiffProposalExamples >> assertPreviewIsGoneIn: anEditor [
	#(inlineDiffProposalAdornment inlineDiffProposalText inlineDiffProposalActions inlineDiffProposalAccept inlineDiffProposalDismiss)
		do: [ :id | self assert: (anEditor query // id) all isEmpty ].
	self
		assert: (anEditor text
				hasAttributeSuchThat: [ :attribute | attribute isKindOf: GtEditorDiffProposalRemovalAttribute ])
				not
]

{ #category : #support }
GtEditorDiffProposalExamples >> clickDropdownAction: anId in: aScripter [
	aScripter
		clickStep: [ :step | 
			step
				onSpaceRoot;
				id: #inlineDiffProposalActions;
				id: anId ].
	self assertDropdownClosedIn: aScripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> closesDropdownWithEscape [
	<gtExample>
	<return: #BlScripter>
	| scripter editor original |
	scripter := self showsProposedTextInEditableEditor.
	editor := scripter element.
	original := editor text asString.
	self moveCaretTo: editor text size in: scripter.
	self openDropdownFor: 'calm' in: scripter.
	(scripter keyPress: BlKeyboardKey escape)
		label: 'Press Escape while the proposal dropdown is open';
		play.
	self assertDropdownClosedIn: scripter.
	self assert: editor text asString equals: original.
	self assert: editor editor history undoCommands isEmpty.
	self assert: editor editor history redoCommands isEmpty.
	self assert: scripter model isActive.
	self assert: (self proposalTextsIn: editor) equals: #('calm').
	scripter editor
		assertHasFocus;
		play.
	(scripter keyPress: BlKeyboardKey return)
		label: 'Type a line ending in the editor with the dropdown closed';
		play.
	self
		assert: editor text asString
		equals: original , OSPlatform current lineEnding.
	self assert: editor editor history undoCommands size equals: 1.
	self assert: (self proposalTextsIn: editor) equals: #('calm').
	self assertDropdownClosedIn: scripter.
	^ scripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> discardsAllWithoutEditingTheDraft [
	<gtExample>
	<return: #BlScripter>
	| scripter editor model buffer undoCount |
	scripter := self
			scripterFrom: 'A brave cat on a tiny mat.'
			to: 'A calm cat on a large mat.'.
	editor := scripter element.
	model := editor editor.
	buffer := model text.
	undoCount := model history undoCommands size.
	self assert: (self proposalTextsIn: editor) equals: #('calm' 'large').
	scripter
		doStep: [ :step | 
			step
				label: 'Discard all suggestions in the existing editor';
				onSelf;
				block: [ :anEditor | self assert: scripter model discardAll ] ].
	self assert: editor text asString equals: 'A brave cat on a tiny mat.'.
	self assert: model text == buffer.
	self assert: model history undoCommands size equals: undoCount.
	self assert: scripter model isActive not.
	self assert: scripter model discardAll not.
	self assert: scripter model acceptAll not.
	self assertPreviewIsGoneIn: editor.
	^ scripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> discardsOnlyChangesContainedInDisjointSelections [
	<gtExample>
	<return: #BlScripter>
	| scripter editor original selections first last |
	original := 'A brave cat on a tiny mat before a dark gate.'.
	scripter := self
			scripterFrom: original
			to: 'A calm cat on a large mat before a bright gate.'.
	editor := scripter element.
	selections := BlCompositeSelection new.
	first := (original findString: 'brave') - 1.
	last := (original findString: 'dark') - 1.
	selections
		select: first to: first + 'brave' size;
		select: last to: last + 'dark' size.
	self assert: (scripter model hasChangesWithin: selections allSelections).
	scripter
		doStep: [ :step | 
			step
				label: 'Discard the selected changes and keep the change between them';
				onSelf;
				block: [ :anEditor | self assert: (scripter model discardAllWithin: selections allSelections) ] ].
	self assert: editor text asString equals: original.
	self assert: editor editor history undoCommands isEmpty.
	self assert: (self proposalTextsIn: editor) equals: #('large').
	self assert: (scripter model hasChangesWithin: selections allSelections) not.
	self assert: (scripter model discardAllWithin: selections allSelections) not.
	^ scripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> dismissesProposal [
	<gtExample>
	<return: #BlScripter>
	| scripter editor documentId existingUnderlay |
	existingUnderlay := BlTextUnderlayAttribute paint: Color blue.
	scripter := self
			scripterFrom: 'One brave cat.'
			to: 'One calm cat.'
			prepareEditor: [ :anEditor | 
				anEditor text
					attribute: existingUnderlay
					from: 5
					to: 9 ].
	editor := scripter element.
	documentId := editor editor documentId.
	self
		assert: ((editor text attributesAt: 5)
				anySatisfy: [ :attribute | attribute == existingUnderlay ]).
	self openDropdownFor: 'calm' in: scripter.
	self clickDropdownAction: #inlineDiffProposalDismiss in: scripter.
	self assert: editor text asString equals: 'One brave cat.'.
	self assert: editor editor documentId equals: documentId.
	self assert: editor editor history undoCommands isEmpty.
	self assert: scripter model isActive not.
	self assertPreviewIsGoneIn: editor.
	5
		to: 9
		do: [ :index | 
			self
				assert: ((editor text attributesAt: index)
						anySatisfy: [ :attribute | attribute == existingUnderlay ]) ].
	^ scripter
]

{ #category : #support }
GtEditorDiffProposalExamples >> dropdownHandleIn: aScripter [
	| handles |
	handles := (aScripter space root query // #inlineDiffProposalHandle) all.
	self assert: handles size equals: 1.
	^ handles first
]

{ #category : #examples }
GtEditorDiffProposalExamples >> expiresProposalOnManualEdit [
	<gtExample>
	<return: #BlScripter>
	| scripter editor |
	scripter := self showsProposedTextInEditableEditor.
	editor := scripter element.
	scripter editor
		requestFocus;
		assertHasFocus;
		selectAll;
		typeText: 'Manually edited draft.';
		play.
	self assert: editor text asString equals: 'Manually edited draft.'.
	self assert: scripter model isActive not.
	self assertPreviewIsGoneIn: editor.
	^ scripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> manualEditDropsOnlyIntersectingHunk [
	<gtExample>
	<return: #BlScripter>
	| scripter editor |
	scripter := self
			scripterFrom: 'A brave cat on a tiny mat.'
			to: 'A calm cat on a large mat.'.
	editor := scripter element.
	self assert: (self proposalTextsIn: editor) equals: #('calm' 'large').
	self moveCaretInto: 'brave' in: scripter.
	scripter editor
		typeText: 'X';
		play.
	self assert: editor text asString equals: 'A brXave cat on a tiny mat.'.
	self assert: scripter model isActive.
	self assert: (self proposalTextsIn: editor) equals: #('large').
	self assertHighlightedRemoval: 'tiny' in: editor.
	self openDropdownFor: 'large' in: scripter.
	self clickDropdownAction: #inlineDiffProposalAccept in: scripter.
	self assert: editor text asString equals: 'A brXave cat on a large mat.'.
	self assert: scripter model isActive not.
	self assertPreviewIsGoneIn: editor.
	^ scripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> manualEditShiftsDisjointHunk [
	<gtExample>
	<return: #BlScripter>
	| scripter editor |
	scripter := self showsProposedTextInEditableEditor.
	editor := scripter element.
	self moveCaretTo: 0 in: scripter.
	scripter editor
		typeText: 'Very ';
		play.
	self assert: editor text asString equals: 'Very One brave cat.'.
	self assert: scripter model isActive.
	self assert: (self proposalTextsIn: editor) equals: #('calm').
	self assertHighlightedRemoval: 'brave' in: editor.
	self openDropdownFor: 'calm' in: scripter.
	self clickDropdownAction: #inlineDiffProposalAccept in: scripter.
	self assert: editor text asString equals: 'Very One calm cat.'.
	self assert: scripter model isActive not.
	self assertPreviewIsGoneIn: editor.
	^ scripter
]

{ #category : #support }
GtEditorDiffProposalExamples >> moveCaretInto: aString in: aScripter [
	| start |
	start := aScripter element text asString findString: aString.
	self assert: start > 0.
	self moveCaretTo: start + (aString size // 2) - 1 in: aScripter
]

{ #category : #support }
GtEditorDiffProposalExamples >> moveCaretTo: anIndex in: aScripter [
	aScripter editor
		requestFocus;
		assertHasFocus;
		play.
	aScripter
		doStep: [ :step | 
			step
				label: 'Move the caret in the draft';
				onSelf;
				block: [ :editor | editor moveCursorTo: anIndex ] ]
]

{ #category : #support }
GtEditorDiffProposalExamples >> openDropdownFor: aString in: aScripter [
	aScripter
		clickStep: [ :step | 
			step
				label: 'Click the selected proposal';
				onChildFromBlock: [ :editor | 
					(editor query // #inlineDiffProposalAdornment) all
						detect: [ :adornment | 
							(adornment query // #inlineDiffProposalText) all
								anySatisfy: [ :preview | preview text asString = aString ] ] ] ].
	self actionsPanelIn: aScripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> opensDropdownForDeletion [
	<gtExample>
	<return: #BlScripter>
	| scripter editor deletionButton buttonExtent actionsPanel acceptButton binIcon handle adornment |
	scripter := self scripterFrom: 'one two three' to: 'one three'.
	editor := scripter element.
	deletionButton := (editor query // #inlineDiffProposalDeletion) all first.
	buttonExtent := deletionButton extent.
	adornment := deletionButton parent.
	binIcon := BrGlamorousVectorIcons bin valuable compiledBlock.
	self assert: scripter model isActive.
	self assertDropdownClosedIn: scripter.
	self assert: deletionButton visibility equals: BlVisibility visible.
	self assert: (deletionButton isKindOf: BrButton).
	self
		assert: (deletionButton aptitude isKindOf: BrGlamorousButtonWithIconAptitude).
	self assert: (deletionButton states hasState: BrSizeAdjustmentState mini).
	self assert: deletionButton icon valuable compiledBlock equals: binIcon.
	scripter
		clickStep: [ :step | 
			step
				label: 'Click the deletion button to open its actions';
				id: #inlineDiffProposalDeletion ].
	actionsPanel := self actionsPanelIn: scripter.
	self assertIconControlsIn: actionsPanel.
	acceptButton := (actionsPanel query // #inlineDiffProposalAccept) all first.
	self assert: acceptButton icon valuable compiledBlock equals: binIcon.
	self assert: deletionButton visibility equals: BlVisibility hidden.
	self assert: deletionButton extent equals: buttonExtent.
	handle := self dropdownHandleIn: scripter.
	self assert: handle class equals: BlElement.
	self assert: handle children isEmpty.
	self assert: (handle extent closeTo: adornment extent).
	self
		assert: (handle bounds inSpace asRectangle origin
				closeTo: adornment bounds inSpace asRectangle origin).
	self assert: editor text asString equals: 'one two three'.
	^ scripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> opensDropdownForMultilineProposal [
	<gtExample>
	<return: #BlScripter>
	| heading original replacement builder scripter preview lineHeights handle |
	heading := 'Release notes' , String cr.
	original := heading , 'Write a short summary.'.
	replacement := String cr
			join: #('Explain what changed and who will notice it.' 'Show one example of the new workflow and link to the updated instructions.' 'List follow-up work and its owner.').
	builder := GtDiffBuilder new
			from: original;
			to: heading , replacement;
			splitter: GtLineDiffSplitter new;
			yourself.
	scripter := self
			scripterWithDiffBuilder: builder
			extent: 360 @ 280
			prepareEditor: [ :editor |  ].
	preview := (scripter element query // #inlineDiffProposalText) all first.
	self assert: preview text asString equals: replacement.
	lineHeights := preview children collect: #height.
	self assert: lineHeights size equals: 3.
	self assert: lineHeights second > lineHeights last.
	self openDropdownFor: replacement in: scripter.
	handle := self dropdownHandleIn: scripter.
	self assert: handle text asString equals: replacement.
	self
		assert: (handle bounds inSpace asRectangle origin
				closeTo: preview bounds inSpace asRectangle origin).
	self assert: (handle extent closeTo: preview extent).
	self assert: (handle children collect: #height) equals: lineHeights.
	self assertIconControlsIn: (self actionsPanelIn: scripter).
	self assert: scripter element text asString equals: original.
	^ scripter
]

{ #category : #examples }
GtEditorDiffProposalExamples >> opensOnlyClickedProposalDropdown [
	<gtExample>
	<return: #BlScripter>
	| scripter editor |
	scripter := self
			scripterFrom: 'A brave cat on a tiny mat.'
			to: 'A calm cat on a large mat.'.
	editor := scripter element.
	self assert: (self proposalTextsIn: editor) equals: #('calm' 'large').
	self assertDropdownClosedIn: scripter.
	self openDropdownFor: 'calm' in: scripter.
	self assert: (self dropdownHandleIn: scripter) text asString equals: 'calm'.
	self openDropdownFor: 'large' in: scripter.
	self assert: (self dropdownHandleIn: scripter) text asString equals: 'large'.
	self assertIconControlsIn: (self actionsPanelIn: scripter).
	self clickDropdownAction: #inlineDiffProposalAccept in: scripter.
	self assert: editor text asString equals: 'A brave cat on a large mat.'.
	self assert: (self proposalTextsIn: editor) equals: #('calm').
	self openDropdownFor: 'calm' in: scripter.
	self clickDropdownAction: #inlineDiffProposalDismiss in: scripter.
	self assert: editor text asString equals: 'A brave cat on a large mat.'.
	self assert: scripter model isActive not.
	self assertPreviewIsGoneIn: editor.
	^ scripter
]

{ #category : #support }
GtEditorDiffProposalExamples >> proposalTextsIn: anEditor [
	^ ((anEditor query // #inlineDiffProposalText) all
		collect: [ :each | each text asString ]) asArray
]

{ #category : #examples }
GtEditorDiffProposalExamples >> requiresClickToOpenDropdown [
	<gtExample>
	<return: #BlScripter>
	| scripter editor anchor preview initialExtent handle underlayPaint |
	scripter := self showsProposedTextInEditableEditor.
	editor := scripter element.
	anchor := (editor query // #inlineDiffProposalAdornment) all first.
	preview := (anchor query // #inlineDiffProposalText) all first.
	initialExtent := anchor extent.
	self assert: initialExtent x > 0.
	self moveCaretInto: 'brave' in: scripter.
	self assertDropdownClosedIn: scripter.
	scripter
		mouseMoveOverStep: [ :step | 
			step
				label: 'Hover over the proposed text';
				id: #inlineDiffProposalText ].
	self assertDropdownClosedIn: scripter.
	scripter
		clickStep: [ :step | 
			step
				label: 'Click the proposed text to open its actions';
				id: #inlineDiffProposalText ].
	self assertIconControlsIn: (self actionsPanelIn: scripter).
	handle := self dropdownHandleIn: scripter.
	self assert: (handle isKindOf: BrEditor).
	self assert: handle isReadOnly.
	self assert: handle text asString equals: preview text asString.
	self assert: handle extent equals: preview extent.
	underlayPaint := [ :anEditor | 
		((anEditor text attributesAt: 1)
			detect: [ :attribute | attribute isKindOf: BlTextUnderlayAttribute ]) paint ].
	self
		assert: (underlayPaint value: handle)
		equals: (underlayPaint value: preview).
	self assert: (editor query // #inlineDiffProposalHandle) all isEmpty.
	self assert: (editor query // #inlineDiffProposalActions) all isEmpty.
	self assert: (editor query // #inlineDiffProposalAccept) all isEmpty.
	self assert: (editor query // #inlineDiffProposalDismiss) all isEmpty.
	self assert: anchor extent equals: initialExtent.
	self assert: editor text asString equals: 'One brave cat.'.
	self assert: editor editor history undoCommands isEmpty.
	^ scripter
]

{ #category : #support }
GtEditorDiffProposalExamples >> scripterFrom: original to: revised [
	^ self
		scripterFrom: original
		to: revised
		prepareEditor: [ :editor |  ]
]

{ #category : #support }
GtEditorDiffProposalExamples >> scripterFrom: original to: revised prepareEditor: aBlock [
	| builder |
	builder := GtDiffBuilder new
			from: original;
			to: revised;
			splitter: GtCharacterGroupDiffSplitter words includeWhitespace;
			yourself.
	^ self
		scripterWithDiffBuilder: builder
		extent: 560 @ 220
		prepareEditor: aBlock
]

{ #category : #support }
GtEditorDiffProposalExamples >> scripterWithDiffBuilder: aBuilder extent: anExtent prepareEditor: aBlock [
	| editor textModel buffer proposal |
	editor := BrEditor new
			aptitude: BrGlamorousCodeEditorAptitude;
			beEditable;
			matchParent;
			text: aBuilder from;
			yourself.
	textModel := editor editor.
	buffer := textModel text.
	textModel history: BrTextEditorHistory new.
	aBlock value: editor.
	proposal := GtEditorDiffProposal on: editor diffBuilder: aBuilder.
	self assert: editor editor == textModel.
	self assert: textModel text == buffer.
	^ BlScripter new
		extent: anExtent;
		model: proposal;
		element: editor;
		yourself
]

{ #category : #examples }
GtEditorDiffProposalExamples >> showsProposedTextInEditableEditor [
	<gtExample>
	<return: #BlScripter>
	| scripter preview removedEnd proposedStart |
	scripter := self scripterFrom: 'One brave cat.' to: 'One calm cat.'.
	self assert: scripter model isActive.
	self assert: scripter element isEditable.
	self assert: scripter element text asString equals: 'One brave cat.'.
	self assert: scripter element editor history undoCommands isEmpty.
	self assertHighlightedRemoval: 'brave' in: scripter element.
	scripter
		checkStep: [ :step | 
			step
				label: 'Render the revised word as an adornment within the editor';
				id: #inlineDiffProposalText;
				value: [ :element | element text asString ] equals: 'calm' ].
	preview := (scripter element query // #inlineDiffProposalText) all first.
	removedEnd := scripter element children first
			globalCursorBoundsForIndex: 'One brave' size.
	proposedStart := preview children first globalCursorBoundsForIndex: 0.
	self assert: (removedEnd left closeTo: proposedStart left).
	self assertDropdownClosedIn: scripter.
	^ scripter
]
