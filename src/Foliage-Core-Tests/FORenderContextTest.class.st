Class {
	#name : #FORenderContextTest,
	#superclass : #TestCase,
	#category : #'Foliage-Core-Tests'
}

{ #category : #tests }
FORenderContextTest >> testCountStringUsesPluralForZero [
	self
		assert: (FORenderContext new count: 0 singular: 'post' plural: 'posts')
		equals: '0 posts'
]

{ #category : #tests }
FORenderContextTest >> testCountStringUsesPluralForSeveral [
	self
		assert: (FORenderContext new count: 8 singular: 'post' plural: 'posts')
		equals: '8 posts'
]

{ #category : #tests }
FORenderContextTest >> testCountStringUsesSingularForOne [
	self
		assert: (FORenderContext new count: 1 singular: 'post' plural: 'posts')
		equals: '1 post'
]
