Class {
	#name : #GtCoderContextMenuAction,
	#superclass : #GtCoderAction,
	#instVars : [
		'hoverAction',
		'leaveAction',
		'group'
	],
	#category : #'GToolkit-Coder-Coders - Addons'
}

{ #category : #accessing }
GtCoderContextMenuAction >> group [
	<return: #BrMenuItemGroupConfiguration or: nil>
	^ group
]

{ #category : #accessing }
GtCoderContextMenuAction >> group: aMenuItemGroupConfiguration [
	group := aMenuItemGroupConfiguration
]

{ #category : #accessing }
GtCoderContextMenuAction >> hoverAction [
	^ hoverAction
]

{ #category : #accessing }
GtCoderContextMenuAction >> hoverAction: aBlock [
	hoverAction := aBlock
]

{ #category : #testing }
GtCoderContextMenuAction >> isSafeForReadOnlyEditor [
	^ self propertyAt: #isSafeForReadOnlyEditor ifAbsent: [ false ]
]

{ #category : #accessing }
GtCoderContextMenuAction >> leaveAction [
	^ leaveAction
]

{ #category : #accessing }
GtCoderContextMenuAction >> leaveAction: aBlock [
	leaveAction := aBlock
]

{ #category : #testing }
GtCoderContextMenuAction >> requiresSelectionInReadOnlyEditor [
	^ self propertyAt: #requiresSelectionInReadOnlyEditor ifAbsent: [ false ]
]

{ #category : #accessing }
GtCoderContextMenuAction >> requiresSelectionInReadOnlyEditor: aBoolean [
	self propertyAt: #requiresSelectionInReadOnlyEditor put: aBoolean
]

{ #category : #accessing }
GtCoderContextMenuAction >> safeForReadOnlyEditor: aBoolean [
	self propertyAt: #isSafeForReadOnlyEditor put: aBoolean
]
