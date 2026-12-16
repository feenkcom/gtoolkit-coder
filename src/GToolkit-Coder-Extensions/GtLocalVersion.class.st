Class {
	#name : #GtLocalVersion,
	#superclass : #Object,
	#instVars : [
		'previousChangeRecord',
		'currentMethod',
		'changeRecord'
	],
	#category : #'GToolkit-Coder-Extensions'
}

{ #category : #'instance creation' }
GtLocalVersion class >> change: aChangeRecord previousChange: aPreviousChangeRecord currentMethod: aMethod [
	^ self new
		initializeWithChange: aChangeRecord
		previousChange: aPreviousChangeRecord
		currentMethod: aMethod
]

{ #category : #accessing }
GtLocalVersion >> currentSourceCodeInImage [
	^ currentMethod 
		ifNil: [ '' ]
		ifNotNil: [ :aMethod |
			aMethod sourceCode ]
]

{ #category : #private }
GtLocalVersion >> diffFrom: beforeSource to: afterSource fromLabel: beforeLabel toLabel: afterLabel [
	(currentMethod respondsTo: #gtMethodDiffFrom:to:fromLabel:toLabel:)
		ifTrue: [ ^ currentMethod
				gtMethodDiffFrom: beforeSource
				to: afterSource
				fromLabel: beforeLabel
				toLabel: afterLabel ].
	^ (GtDiffElementWithLabelStencil new
		fromLabelText: beforeLabel;
		toLabelText: afterLabel;
		change: (GtDiffBuilder
				computeDifferencesFrom: beforeSource
				to: afterSource
				using: GtSmaCCDiffSplitter forPharo);
		styler: GtCodeDiffRBTextStyler new) create
]

{ #category : #'gt - extensions' }
GtLocalVersion >> gtActionLoadVersionFor: anAction [
	<gtAction>
	
	^ changeRecord gtActionLoadVersionFor: anAction
]

{ #category : #'gt - extensions' }
GtLocalVersion >> gtViewDiffWithInImageCodeFor: aView [
	<gtView>
	^ aView explicit
		title: 'Diff (current)';
		priority: 10;
		stencil: [ self
				diffFrom: self sourceCode
				to: self currentSourceCodeInImage
				fromLabel: 'Version'
				toLabel: 'Image' ]
]

{ #category : #'gt - extensions' }
GtLocalVersion >> gtViewDiffWithPreviousFor: aView [
	<gtView>
	^ aView explicit
		title: 'Diff';
		priority: 5;
		stencil: [ self previousDiffElement ]
]

{ #category : #testing }
GtLocalVersion >> hasPreviousVersion [
	^ previousChangeRecord notNil
]

{ #category : #initialization }
GtLocalVersion >> initializeWithChange: aChangeRecord previousChange: aPreviousChangeRecord currentMethod: aMethod [ 
	changeRecord := aChangeRecord.
	previousChangeRecord := aPreviousChangeRecord.
	currentMethod := aMethod.
]

{ #category : #actions }
GtLocalVersion >> loadChange [ 
	^ changeRecord gtLoadWithUndo
]

{ #category : #actions }
GtLocalVersion >> loadPreviousChange [
	^ previousChangeRecord
		ifNotNil: [ :aChangeRecord | aChangeRecord gtLoadWithUndo ]
]

{ #category : #accessing }
GtLocalVersion >> previousDiffElement [
	^ self
		diffFrom: self previousSourceCode
		to: self sourceCode
		fromLabel: 'Previous'
		toLabel: 'Changed'
]

{ #category : #accessing }
GtLocalVersion >> previousSourceCode [
	^ previousChangeRecord
		ifNil: [ '' ] 
		ifNotNil: [ :aChangeRecord |
			aChangeRecord sourceCode ]
]

{ #category : #accessing }
GtLocalVersion >> printOn: aStream [ 
	super printOn: aStream .
	
	aStream parenthesize: [
		changeRecord printOn: aStream ]
]

{ #category : #accessing }
GtLocalVersion >> sourceCode [
	^ changeRecord sourceCode
]

{ #category : #accessing }
GtLocalVersion >> timeStamp [
	^ changeRecord timeStamp
]
