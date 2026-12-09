Extension { #name : #GtMethodSpawner }

{ #category : #'*GToolkit-Coder-UI' }
GtMethodSpawner class >> coderToolSpawner [
	<gtMethodSpawner>
	^ GtMethodAvailableSpawner new
		priority: 50;
		creator: [ GtMethodCoderToolSpawner new ]
]
