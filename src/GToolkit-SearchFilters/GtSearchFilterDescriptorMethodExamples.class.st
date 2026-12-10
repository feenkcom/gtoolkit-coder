"
I exemplify {{gtMethod:GtSearchFilter class>>#filterDescriptorMethod}}.
"
Class {
	#name : #GtSearchFilterDescriptorMethodExamples,
	#superclass : #Object,
	#category : #'GToolkit-SearchFilters-Examples'
}

{ #category : #examples }
GtSearchFilterDescriptorMethodExamples >> filterWithoutDescriptor [
	<gtExample>
	<return: #CompiledMethod>
	| aMethod |
	aMethod := GtSearchFilter filterDescriptorMethod.
	self assert: aMethod equals: GtSearchFilter class >> #globalFilterDescriptor2.
	^ aMethod
]
