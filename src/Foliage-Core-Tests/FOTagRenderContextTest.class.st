Class {
	#name : #FOTagRenderContextTest,
	#superclass : #TestCase,
	#category : #'Foliage-Core-Tests'
}

{ #category : #tests }
FOTagRenderContextTest >> testPostCountStringIsPluralForSeveralPosts [
	| context |
	context := FOTagRenderContext new tag: (FOTag new posts: #(1 2 3); yourself); yourself.
	self assert: context postCountString equals: '3 posts'
]

{ #category : #tests }
FOTagRenderContextTest >> testPostCountStringIsSingularForOnePost [
	| context |
	context := FOTagRenderContext new tag: (FOTag new posts: #(1); yourself); yourself.
	self assert: context postCountString equals: '1 post'
]
