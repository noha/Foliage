Class {
	#name : #FOSeriesRenderContextTest,
	#superclass : #TestCase,
	#category : #'Foliage-Core-Tests'
}

{ #category : #tests }
FOSeriesRenderContextTest >> testPartCountStringIsPluralForSeveralParts [
	| context |
	context := FOSeriesRenderContext new series: (FOSeries new posts: #(1 2 3); yourself); yourself.
	self assert: context partCountString equals: '3 parts'
]

{ #category : #tests }
FOSeriesRenderContextTest >> testPartCountStringIsSingularForOnePart [
	| context |
	context := FOSeriesRenderContext new series: (FOSeries new posts: #(1); yourself); yourself.
	self assert: context partCountString equals: '1 part'
]
