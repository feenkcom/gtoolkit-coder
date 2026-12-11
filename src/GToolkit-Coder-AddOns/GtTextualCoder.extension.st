Extension { #name : #GtTextualCoder }

{ #category : #'*GToolkit-Coder-AddOns' }
GtTextualCoder >> addContextMenuItemFrom: aShortcut group: aGroup withId: anId shortcutKey: aShortcutKey to: addOns [
	| action |
	action := addOns
			addContextMenuItem: aShortcut name
			group: aGroup
			action: [ :viewModel :editorElement | 
				aShortcut
					performOnEditor: editorElement editor
					element: editorElement
					dueTo: nil ]
			id: anId
			shortcutKey: aShortcutKey.
	action
		ifNotNil: [ action
				safeForReadOnlyEditor: ((aShortcut respondsTo: #isSafeForReadOnlyEditor)
						and: [ aShortcut isSafeForReadOnlyEditor ]) ].
	^ action
]

{ #category : #'*GToolkit-Coder-AddOns' }
GtTextualCoder >> addContextMenuItemFrom: shortcut group: menuGroup withId: menuId to: coderAddOns [
	^ self
		addContextMenuItemFrom: shortcut
		group: menuGroup
		withId: menuId
		shortcutKey: shortcut combinationForPlatform gtDisplayString
		to: coderAddOns
]

{ #category : #'*GToolkit-Coder-AddOns' }
GtTextualCoder >> addContextMenuItemFrom: shortcut withId: menuId to: coderAddOns [
	^ self
		addContextMenuItemFrom: shortcut
		group: nil
		withId: menuId
		shortcutKey: shortcut combinationForPlatform gtDisplayString
		to: coderAddOns
]

{ #category : #'*GToolkit-Coder-AddOns' }
GtTextualCoder >> addContextMenuItemWithNoShortcutFrom: shortcut group: menuGroup withId: menuId to: coderAddOns [
	^ self
		addContextMenuItemFrom: shortcut
		group: menuGroup
		withId: menuId
		shortcutKey: nil
		to: coderAddOns
]

{ #category : #'*GToolkit-Coder-AddOns' }
GtTextualCoder >> addContextMenuItemWithNoShortcutFrom: shortcut withId: menuId to: coderAddOns [
	^ self
		addContextMenuItemFrom: shortcut
		group: nil
		withId: menuId
		shortcutKey: nil
		to: coderAddOns
]

{ #category : #'*GToolkit-Coder-AddOns' }
GtTextualCoder >> addCopyCutPasteContextMenuAddOnsAst: anAst to: coderAddOns [
	<gtCoderContextMenuAddOns>
	(self
		addContextMenuItemFrom: BrEditorShortcut cut
		group: BrMenuItemGroupConfiguration editing
		withId: GtTextualCoderCutContextMenuItemId
		to: coderAddOns) ifNotNil: [ :anAction | anAction priority: 1000.01 ].
	(self
		addContextMenuItemFrom: BrEditorShortcut copy
		group: BrMenuItemGroupConfiguration editing
		withId: GtTextualCoderCopyContextMenuItemId
		to: coderAddOns)
		ifNotNil: [ :anAction | 
			anAction
				safeForReadOnlyEditor: true;
				priority: 1000.02 ].
	(self
		addContextMenuItemFrom: BrEditorShortcut paste
		group: BrMenuItemGroupConfiguration editing
		withId: GtTextualCoderPasteContextMenuItemId
		to: coderAddOns) ifNotNil: [ :anAction | anAction priority: 1000.03 ]
]

{ #category : #'*GToolkit-Coder-AddOns' }
GtTextualCoder >> addExplicitContextMenu: aString block: aBlock to: coderAddOns [
	<return: #GtCoderExplicitContextMenuItemAction>
	^ coderAddOns addExplicitContextMenu: aString block: aBlock
]

{ #category : #'*GToolkit-Coder-AddOns' }
GtTextualCoder >> initializeSearchTextAddOns: addOns viewModel: aCoderViewModel [
	GtTextualCoderSearchTextSettings isEnabledInCoder ifFalse: [ ^ self ].

	addOns
		addMainAction: (GtCoderCustomAction new
				title: 'Search';
				stencil: [ BrButton new
						aptitude: BrGlamorousButtonWithIconAptitude;
						icon: BrGlamorousVectorIcons search;
						id: GtCoderSearchActionId;
						label: 'Search';
						beTinySize;
						when: BrDropdownIsHidden
							do: [ :anEvent | aCoderViewModel announce: GtSourceCoderViewModelSearchTextCancelRequested new ];
						addAptitude: (BrGlamorousWithExplicitDropdownAptitude new
								in: [ :theAptitude | 
									aCoderViewModel weak
										when: GtSourceCoderViewModelSearchTextRequested
										send: #show
										to: theAptitude ];
								withVisibleWidgetBoundsRelocator;
								withContainerPermanentVisibilityUpdater;
								menuContainerDo: [ :aContainer | 
									aContainer layout
										areaBuilders: {BlSteppedLayoutAreaBuilder dropdownBottomRight.
												BlSteppedLayoutAreaBuilder dropdownBottomLeft.
												BlSteppedLayoutAreaBuilder allToBottom.
												BlSteppedLayoutAreaBuilder allToRight.
												BlSteppedLayoutAreaBuilder allToLeft.
												BlSteppedLayoutAreaBuilder dropdownUpRight.
												BlSteppedLayoutAreaBuilder dropdownUpLeft.
												BlSteppedLayoutAreaBuilder allToUp} ];
								handle: [ BrButton new
											aptitude: BrGlamorousButtonWithIconAptitude - BrGlamorousButtonExteriorAptitude
													- BrGlamorousButtonWithLabelTooltipAptitude2;
											icon: BrGlamorousVectorIcons search;
											beTinySize ]
									content: [ :anExplicitMenu | 
										| anElement |
										anElement := GtCoderSearchReplaceTextElement new
												textualCoderViewModel: aCoderViewModel;
												editorDo: [ :anEditor |
													anEditor requestFocus.
													aCoderViewModel selection isEmpty ifFalse: [
														| text |
														text := (aCoderViewModel sourceText
															copyFrom: aCoderViewModel selection from + 1
															to: aCoderViewModel selection to) asString.
														anEditor doBlockSoon: [
															(anEditor inserter)
																atCursor;
																string: text;
																insert.
															(anEditor selecter)
																all;
																select ] ] ];
												hFitContentLimited;
												constraintsDo: [ :c | 
													c minWidth: 500.
													c frame horizontal alignCenter.
													c frame vertical alignCenter ].
										BrFrame new
											fitContentLimited;
											padding: (BlInsets all: 5);
											addChild: anElement ]) ])
]

{ #category : #'*GToolkit-Coder-AddOns' }
GtTextualCoder >> initializeShortcuts: addOns [
	super initializeShortcuts: addOns.

	addOns addShortcut: GtSourceCoderSearchTextShortcut new
]
