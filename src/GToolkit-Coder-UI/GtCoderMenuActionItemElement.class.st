Class {
	#name : #GtCoderMenuActionItemElement,
	#superclass : #BrMenuActionItemElement,
	#category : #'GToolkit-Coder-UI-Coder - Addons'
}

{ #category : #'event handling' }
GtCoderMenuActionItemElement >> leaveOnEvent: anEvent [
	| aMenuModel |
	aMenuModel := self menuModel.
	aMenuModel ifNil: [ ^ self ].
	aMenuModel leaveAction ifNotNil: [ :aLeaveBlock | 
		aLeaveBlock cull: aMenuModel textualCoderViewModel cull: anEvent ]
]

{ #category : #'event handling' }
GtCoderMenuActionItemElement >> onClick: anEvent element: anElement model: aButtonModel [
	| aMenuModel aCoderAction editorElement |
	aMenuModel := self menuModel.
	aMenuModel ifNil: [ ^ self ].
	self leaveOnEvent: anEvent.
	aCoderAction := aMenuModel coderContextMenuAction.
	aCoderAction ifNil: [ ^ self ].
	editorElement := aMenuModel textualCoderEditorElement.
	((editorElement respondsTo: #allowsContextMenuAction:) not
		or: [ editorElement allowsContextMenuAction: aCoderAction ])
		ifTrue: [ aCoderAction action
				ifNotNil: [ :action | 
					action
						gtValueWithArgs: {editorElement textualCoderViewModel.
								editorElement.
								anEvent} ] ].
	aMenuModel hideOnClick ifTrue: [ aMenuModel hideAll ]
]

{ #category : #'event handling' }
GtCoderMenuActionItemElement >> onMouseEnterEvent: anEvent [
	| aMenuModel |
	super onMouseEnterEvent: anEvent.
	aMenuModel := self menuModel.
	aMenuModel ifNil: [ ^ self ].
	aMenuModel hoverAction ifNotNil: [ :aHoverBlock | 
		aHoverBlock cull: aMenuModel textualCoderViewModel cull: anEvent ]
]

{ #category : #'event handling' }
GtCoderMenuActionItemElement >> onMouseLeaveEvent: anEvent [
	super onMouseLeaveEvent: anEvent.
	self leaveOnEvent: anEvent
]
