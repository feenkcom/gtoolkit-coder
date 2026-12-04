Class {
	#name : #GtDiffFlatAptitude,
	#superclass : #GtDiffAptitude,
	#category : #'GToolkit-Coder-UI-Diff'
}

{ #category : #initialization }
GtDiffFlatAptitude >> initialize [
	super initialize.
	
	self add: (BrLayoutResizerAptitude new
		inherit: GtDiffOldTextId;
		inherit: GtDiffNewTextId).

"	self add: (BrSizeAdjustmentAptitude new
		normal: [ :aStyle | aStyle padding: (BlInsets all: 10) ];
		small: [ :aStyle | aStyle padding: (BlInsets all: 8) ];
		tiny: [ :aStyle | aStyle padding: (BlInsets all: 6) ];
		mini: [ :aStyle | aStyle padding: (BlInsets all: 6) ])."
		
	self add: (self newSeparatorLook // GtDiffSeparatorId).

	self add: (self newTextLook // GtDiffOldTextId).
	self add: (self newTextLook // GtDiffNewTextId)
]

{ #category : #accessing }
GtDiffFlatAptitude >> newSeparatorLook [
	^ BrSizeAdjustmentAptitude new
		normal: [ :aStyle | aStyle hExact: 40 ];
		small: [ :aStyle | aStyle hExact: 25 ];
		tiny: [ :aStyle | aStyle hExact: 20 ];
		mini: [ :aStyle | aStyle hExact: 10 ]
]

{ #category : #private }
GtDiffFlatAptitude >> newTextLook [
	^ BrSizeAdjustmentAptitude new
		normal: [ :aStyle :aTheme | aStyle do: [ :aWidget | aTheme editor defaultCodeFont fontSize ] after: [  ] ];
		small: [ :aStyle :aTheme  | aStyle do: [ :aWidget | aTheme editor defaultCodeFont fontSize - 1] after: [  ] ];
		tiny: [ :aStyle :aTheme  | aStyle do: [ :aWidget | aTheme editor defaultCodeFont fontSize - 2 ] after: [  ] ];
		mini: [ :aStyle :aTheme  | aStyle do: [ :aWidget | aTheme editor defaultCodeFont fontSize - 4 ] after: [  ] ]
]
