"
I exemplify {{gtClass:GtMethodCoderToolSpawner}}.
"
Class {
	#name : #GtMethodCoderToolSpawnerExamples,
	#superclass : #Object,
	#category : #'GToolkit-Coder-UI-Examples'
}

{ #category : #examples }
GtMethodCoderToolSpawnerExamples >> currentIsCoderToolSpawner [
	<gtExample>
	<return: #GtMethodCoderToolSpawner>
	| aSpawner |
	aSpawner := GtMethodSpawner current.
	self assert: aSpawner class equals: GtMethodCoderToolSpawner.
	^ aSpawner
]

{ #category : #examples }
GtMethodCoderToolSpawnerExamples >> spawnedEvent [
	<gtExample>
	<return: #GtPhlowObjectToSpawn>
	| anElement aMethod anEvent |
	anElement := BlElement new.
	aMethod := Object >> #printString.
	anElement
		addEventHandlerOn: GtPhlowObjectToSpawn
		do: [ :aSpawnEvent | anEvent := aSpawnEvent ].
	GtMethodSpawner current spawnMethod: aMethod from: anElement.
	self assert: anEvent isNotNil.
	self assert: anEvent tool class equals: GtMethodCoderTool.
	self assert: anEvent tool compiledMethod equals: aMethod.
	^ anEvent
]
