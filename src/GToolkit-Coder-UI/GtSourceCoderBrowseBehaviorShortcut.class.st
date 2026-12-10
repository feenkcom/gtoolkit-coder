Class {
	#name : #GtSourceCoderBrowseBehaviorShortcut,
	#superclass : #GtSourceCoderShortcut,
	#category : #'GToolkit-Coder-UI-Shortcuts'
}

{ #category : #accessing }
GtSourceCoderBrowseBehaviorShortcut >> description [
	^ 'Browses behavior (class, method, pool etc) near the cursor or selection.'
]

{ #category : #initialization }
GtSourceCoderBrowseBehaviorShortcut >> initialize [
	super initialize.
	
	combination := BlKeyCombination primaryB.
	self coderShortcutId: GtCoderShortcutIds default browseBehaviorShortcutId
]

{ #category : #testing }
GtSourceCoderBrowseBehaviorShortcut >> isSafeForReadOnlyEditor [
	^ true
]

{ #category : #accessing }
GtSourceCoderBrowseBehaviorShortcut >> name [
	^ 'Browse behavior'
]

{ #category : #evaluation }
GtSourceCoderBrowseBehaviorShortcut >> performOnEditor: aBrTextEditor element: aBrEditorElement coder: aGtSourceCoder dueTo: aShortcutEvent requesterObject: aRequester [
	aBrEditorElement
		selectedStringAndIntervalDo: [ :aSelectedString | aGtSourceCoder browseBehaviorIn: aSelectedString requesterObject: aRequester ]
		orCursorPositionDo: [ :aStringPosition | aGtSourceCoder browseBehaviorAt: aStringPosition requesterObject: aRequester ]
]
