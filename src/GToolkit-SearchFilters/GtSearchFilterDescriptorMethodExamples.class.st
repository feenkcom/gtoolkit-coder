"
I exemplify {{gtMethod:GtSearchFilter class>>#filterDescriptorMethod}}.
"
Class {
	#name : #GtSearchFilterDescriptorMethodExamples,
	#superclass : #Object,
	#category : #'GToolkit-SearchFilters-Examples'
}

{ #category : #examples }
GtSearchFilterDescriptorMethodExamples >> filterWithGlobalDescriptorOnly [
	<gtExample>
	<return: #CompiledMethod>
	| aMethod |
	aMethod := GtSearchClassMethodsFilter filterDescriptorMethod.
	self assert: aMethod selector equals: #globalFilterDescriptor2.
	self assert: aMethod methodClass equals: GtSearchClassMethodsFilter class.
	^ aMethod
]

{ #category : #examples }
GtSearchFilterDescriptorMethodExamples >> filterWithOwnDescriptorFor [
	<gtExample>
	<return: #CompiledMethod>
	| aMethod |
	aMethod := GtSearchMethodCategoryFilter filterDescriptorMethod.
	self assert: aMethod selector equals: #filterDescriptor2For:.
	self assert: aMethod methodClass equals: GtSearchMethodCategoryFilter class.
	^ aMethod
]

{ #category : #examples }
GtSearchFilterDescriptorMethodExamples >> filterWithoutDescriptor [
	<gtExample>
	<return: #CompiledMethod>
	| aMethod |
	aMethod := GtSearchFilter filterDescriptorMethod.
	self assert: aMethod equals: GtSearchFilter class >> #globalFilterDescriptor2.
	^ aMethod
]
