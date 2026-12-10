Class {
	#name : #GtSourceCoderPlayAndInspectShortcut,
	#superclass : #GtSourceCoderShortcut,
	#category : #'GToolkit-Coder-UI-Shortcuts'
}

{ #category : #accessing }
GtSourceCoderPlayAndInspectShortcut >> description [
	^ 'Compiles, saves and evaluates the whole source code (method) or just the selection and inspects the result.'
]

{ #category : #initialization }
GtSourceCoderPlayAndInspectShortcut >> initialize [
	super initialize.
	
	combination := BlKeyCombination primaryG.
	self coderShortcutId: GtCoderShortcutIds default playAndInspectShortcutId
]

{ #category : #testing }
GtSourceCoderPlayAndInspectShortcut >> isSafeForReadOnlyEditor [
	^ true
]

{ #category : #accessing }
GtSourceCoderPlayAndInspectShortcut >> name [
	^ 'Save, play and inspect'
]

{ #category : #evaluation }
GtSourceCoderPlayAndInspectShortcut >> performOnEditor: aBrTextEditor element: aBrEditorElement coder: aGtSourceCoder dueTo: aShortcutEvent requesterObject: aRequester [
	GtCoderExecutionContextVariable
		element: aBrEditorElement
		do: [
			aBrEditorElement
				selectedStringAndIntervalDo: [ :aSelectedString | 
					"only execute if there is selection"
					GtSourceCoderDoItAndInspectShortcut new performDueTo: aShortcutEvent  ]
				orCursorPositionDo: [ :aStringPosition |  ] ].
]
