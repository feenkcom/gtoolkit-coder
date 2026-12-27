Extension { #name : #Package }

{ #category : #'*GToolkit-Coder-Extensions' }
Package >> gtAllowedDependenciesFor: aView [
	<gtPackageView>
	(self packageManifestOrNil
		ifNil: [ false ]
		ifNotNil:  [ :aPackage | 
			aPackage class canPerform: #mustOnlyDependOn ]) ifFalse: [ ^ aView empty ] .
					
	^ aView list
		title: 'Allowed Dependencies';
		priority: 50;
		items: [ 
			self packageManifestOrNil
				ifNil: [ #() ]
				ifNotNil:  [ :aPackage | 
					(aPackage class canPerform: #mustOnlyDependOn)
						ifTrue: [ aPackage mustOnlyDependOn collect: #asPackage ]
						ifFalse: [ #() ] ] ];
		itemText: [ :aPackage | aPackage name ]
]

{ #category : #'*GToolkit-Coder-Extensions' }
Package >> gtBaselinesFor: aView [
	<gtView>
	<gtPackageView>
	^ aView forward
		title: 'References';
		tooltip: 'References to the package name';
		priority: 30;
		object: [ self name gtStringLiteralCaseSensitiveMatch | self name gtReferences ];
		view: #gtItemsFor:
]

{ #category : #'*GToolkit-Coder-Extensions' }
Package >> gtBrowse [
	^ BlSpace new
		withSceneDriller;
		inPager: [ GtCoderElement forPackage: self ];
		title: self packageName;
		icon: BrGlamorousVectorIcons browse;
		show
]

{ #category : #'*GToolkit-Coder-Extensions' }
Package >> gtBrowseFrom: anElement [
	| aTool |

	aTool := self gtDefaultInspectorTool.

	^ BlSpace new
		withCommonSettings;
		inPager: aTool;
		withTitleAndIconOfTool: aTool;
		showFrom: anElement
]

{ #category : #'*GToolkit-Coder-Extensions' }
Package >> gtDefinedClassesFor: aView context: aPhlowContext [
	<gtPackageView>
	(aPhlowContext isKindOf: GtPhlowExecutionContext) ifFalse: [ ^ aView empty ].
	aPhlowContext hasPackageCoder ifFalse: [ ^ aView empty ].
	^ aView explicit
		priority: 1;
		title: 'Classes';
		disableAsync;
		stencil: [ aPhlowContext packageCoder classesCoder asElement ]
]

{ #category : #'*GToolkit-Coder-Extensions' }
Package >> gtDefinedTagsFor: aView context: aPhlowContext [
	<gtPackageView>
	(aPhlowContext isKindOf: GtPhlowExecutionContext) ifFalse: [ ^ aView empty ].
	aPhlowContext hasPackageCoder ifFalse: [ ^ aView empty ].
	^ aView explicit
		priority: 10.5;
		title: 'Tags';
		disableAsync;
		stencil: [ 
			BrSimpleList new
				itemStencil: [ GtPackageTagCardElement new ];
				itemDataBinder: [ :eachTagCard :eachTagCoder | 
					eachTagCard coder: eachTagCoder ];
				items: (aPhlowContext packageCoder packageTagsCoder coders
					asSortedCollection: [ :a :b | a packageTagName < b packageTagName ]);
				addEventFilterOn: BlClickEvent do: [ :anEvent | anEvent currentTarget requestFocus ] ]
]

{ #category : #'*GToolkit-Coder-Extensions' }
Package >> gtPackageCommentViewFor: aView context: aPhlowContext [
	"The package comment is the comment of the package's manifest. When the manifest has one and Lepiter shows class comments (Behavior>>#gtCoderLepiterCommentsFor:), forward to it, so that its annotations are rendered; otherwise edit the comment as plain text, which creates the manifest when it is saved."

	<gtPackageView>
	| aPackage |
	(aPhlowContext isKindOf: GtPhlowExecutionContext) ifFalse: [ ^ aView empty ].
	aPhlowContext hasPackageCoder ifFalse: [ ^ aView empty ].
	aPackage := aPhlowContext packageCoder package.
	aPackage packageManifestOrNil
		ifNotNil: [ :aManifest | 
			(aManifest hasComment and: [ aManifest respondsTo: #gtCoderLepiterCommentsFor: ])
				ifTrue: [ ^ aView forward
						priority: 5;
						title: 'Comment';
						object: [ aManifest ];
						view: #gtCoderLepiterCommentsFor: ] ].

	^ aView textEditor
		priority: 5;
		title: 'Comment';
		text: [ aPackage packageComment ];
		actionButtonIcon: BrGlamorousVectorIcons accept
			tooltip: 'Save package comment'
			action: [ :aButton | 
				aButton phlow firstParentWithViewContent
					ifNotNil: [ :anElement | 
						anElement phlow firstChildWithViewContent
							ifNotNil: [ :aChild | 
								aChild
									childWithId: #editor
									ifFound: [ :anEditor | aPackage packageComment: anEditor text asString ]
									ifNone: [  ] ] ] ]
]
