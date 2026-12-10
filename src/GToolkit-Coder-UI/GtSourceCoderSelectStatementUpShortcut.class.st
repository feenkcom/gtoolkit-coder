Class {
	#name : #GtSourceCoderSelectStatementUpShortcut,
	#superclass : #GtSourceCoderShortcut,
	#category : #'GToolkit-Coder-UI'
}

{ #category : #accessing }
GtSourceCoderSelectStatementUpShortcut >> description [
	^ 'Selects current statement or expands selection to previous statement.'
]

{ #category : #initialization }
GtSourceCoderSelectStatementUpShortcut >> initialize [
	super initialize.
	
	combination := BlKeyCombination builder shift primary arrowUp build.
	self coderShortcutId: GtCoderShortcutIds default selectStatementUpShortcutId
]

{ #category : #testing }
GtSourceCoderSelectStatementUpShortcut >> isSafeForReadOnlyEditor [
	^ true
]

{ #category : #accessing }
GtSourceCoderSelectStatementUpShortcut >> name [
	^ 'Selection statement up'
]

{ #category : #accessing }
GtSourceCoderSelectStatementUpShortcut >> performOnEditor: aBrTextEditor element: aBrEditorElement coderViewModel: aSourceCoderViewModel dueTo: aShortcutEvent [
	aBrEditorElement
		selectedStringAndIntervalDo: [ :aSelectedString :aSelectionInterval | 
			aSourceCoderViewModel coder
				expandStatementSelection: aSelectionInterval
				upIn: aSourceCoderViewModel ]
		orCursorPositionDo: [ :aCursorTextPosition | 
			aSourceCoderViewModel coder
				selectStatementOrCascadeAt: aCursorTextPosition
				in: aSourceCoderViewModel ]
]
