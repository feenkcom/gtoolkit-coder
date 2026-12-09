"
I spawn a compiled method in {{gtClass:GtMethodCoderTool}}. I live in the coder package so that {{gtClass:GtMethodSpawner}} does not depend on it; {{gtMethod:GtMethodSpawner class>>#coderToolSpawner}} contributes me as a provider.
"
Class {
	#name : #GtMethodCoderToolSpawner,
	#superclass : #GtMethodSpawner,
	#category : #'GToolkit-Coder-UI-Tools'
}

{ #category : #spawning }
GtMethodCoderToolSpawner >> spawnMethod: aCompiledMethod from: anElement [
	anElement phlow spawnTool: (GtMethodCoderTool compiledMethod: aCompiledMethod)
]
