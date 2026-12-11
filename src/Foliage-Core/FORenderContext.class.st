Class {
	#name : #FORenderContext,
	#superclass : #Object,
	#instVars : [
		'website'
	],
	#category : #'Foliage-Core-Base'
}

{ #category : #formatting }
FORenderContext >> count: anInteger singular: singularString plural: pluralString [
	"Mustache cannot choose between singular and plural, so templates get a
	ready-made string such as '1 post' or '8 posts'."
	^ anInteger printString, ' ', (anInteger = 1
		ifTrue: [ singularString ]
		ifFalse: [ pluralString ])
]

{ #category : #accessing }
FORenderContext >> layout [
	^ self subclassResponsibility
]

{ #category : #accessing }
FORenderContext >> partials [
	^ FOPartialProvider new
		layout: self layout;
		website: website;
		yourself
]

{ #category : #rendering }
FORenderContext >> renderTemplate: template [
	^ template
		value: self
		partials: self partials
]

{ #category : #accessing }
FORenderContext >> website [
	^ website
]

{ #category : #accessing }
FORenderContext >> website: anObject [
	website := anObject
]
