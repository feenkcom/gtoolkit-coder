Class {
	#name : #GtSourceCoderBrowseReferencesShortcut,
	#superclass : #GtSourceCoderShortcut,
	#category : #'GToolkit-Coder-UI-Shortcuts'
}

{ #category : #accessing }
GtSourceCoderBrowseReferencesShortcut >> description [
	^ 'Browses references of the class or sender of the method near the cursor or selection.'
]

{ #category : #initialization }
GtSourceCoderBrowseReferencesShortcut >> initialize [
	super initialize.
	
	combination := BlKeyCombination primaryN.
	self coderShortcutId: GtCoderShortcutIds default browseReferencesShortcutId
]

{ #category : #testing }
GtSourceCoderBrowseReferencesShortcut >> isSafeForReadOnlyEditor [
	^ true
]

{ #category : #accessing }
GtSourceCoderBrowseReferencesShortcut >> name [
	^ 'Browse references'
]

{ #category : #evaluation }
GtSourceCoderBrowseReferencesShortcut >> performOnEditor: aBrTextEditor element: aBrEditorElement coder: aGtSourceCoder dueTo: aShortcutEvent requesterObject: aRequester [
	aBrEditorElement
		selectedStringAndIntervalDo: [ :aSelectedString | 
			aGtSourceCoder 
				browseReferencesIn: aSelectedString 
				requesterObject: aRequester ]
		orCursorPositionDo: [ :aStringPosition | 
			aGtSourceCoder 
				browseReferencesAt: aStringPosition 
				requesterObject: aRequester ]
]
