Class {
	#name : #GtExpandedCoderElementWithRustTextEditorStencil,
	#superclass : #GtCoderElementStencil,
	#category : #'GToolkit-Coder-UI-Coder - Source'
}

{ #category : #'api - instantiation' }
GtExpandedCoderElementWithRustTextEditorStencil >> defaultElement [
	<return: #BlElement>
	^ GtSourceCoderExpandedContentElement new
		initializeEditorElement: (GtTextEditorElement new
				defaultFont: BlTheme default editor defaultCodeFont;
				defaultForeground: Color black;
				in: [ :anEditor | anEditor privateEditorHandle enableInMemoryCommandsRecorder ];
				yourself)
]
