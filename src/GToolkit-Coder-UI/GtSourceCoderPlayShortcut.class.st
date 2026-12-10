Class {
	#name : #GtSourceCoderPlayShortcut,
	#superclass : #GtSourceCoderShortcut,
	#category : #'GToolkit-Coder-UI-Shortcuts'
}

{ #category : #accessing }
GtSourceCoderPlayShortcut >> description [
	^ 'Compiles, saves and evaluates the whole source code (method) or just the selection.'
]

{ #category : #initialization }
GtSourceCoderPlayShortcut >> initialize [
	super initialize.
	
	combination := BlKeyCombination primaryD.
	self coderShortcutId: GtCoderShortcutIds default playShortcutId
]

{ #category : #testing }
GtSourceCoderPlayShortcut >> isSafeForReadOnlyEditor [
	^ true
]

{ #category : #accessing }
GtSourceCoderPlayShortcut >> name [
	^ 'Save and play'
]

{ #category : #evaluation }
GtSourceCoderPlayShortcut >> performOnEditor: aBrTextEditor element: aBrEditorElement coder: aGtSourceCoder dueTo: aShortcutEvent requesterObject: aRequester [	
	GtCoderExecutionContextVariable
		element: aBrEditorElement
		do: [
			aBrEditorElement
				selectedStringAndIntervalDo: [ :aSelectedString | 
					"only execute if there is selection"
					GtSourceCoderDoItShortcut new performDueTo: aShortcutEvent  ]
				orCursorPositionDo: [ :aStringPosition |  ] ].
]
