Class {
	#name : #FOTagTest,
	#superclass : #TestCase,
	#instVars : [
		'tempDir',
		'site',
		'blog'
	],
	#category : #'Foliage-Core-Tests'
}

{ #category : #running }
FOTagTest >> setUp [
	super setUp.
	tempDir := FileLocator temp / ('fo-tag-test-', UUID new asString36).
	(tempDir / 'data' / 'tags') ensureCreateDirectory.
	site := FOWebSite new
		outputPath: (tempDir / 'docs');
		dataPath: (tempDir / 'data');
		yourself.
	blog := FOBlog new title: 'My Blog'; yourself.
	site root at: #blog put: blog
]

{ #category : #running }
FOTagTest >> tearDown [
	tempDir ifNotNil: [ tempDir exists ifTrue: [ tempDir deleteAll ] ].
	super tearDown
]

{ #category : #private }
FOTagTest >> tagNamed: aSlug [
	^ FOTag new slug: aSlug; blog: blog; yourself
]

{ #category : #private }
FOTagTest >> writeTagFile: aSlug contents: aString [
	(tempDir / 'data' / 'tags' / (aSlug, '.md')) writeStreamDo: [ :s | s nextPutAll: aString ]
]

{ #category : #tests }
FOTagTest >> testPostCountIsPostsSize [
	| tag |
	tag := FOTag new posts: #(1 2 3); yourself.
	self assert: tag postCount equals: 3
]

{ #category : #tests }
FOTagTest >> testTitleFallsBackToSlugWhenDataFileHasNoTitle [
	self writeTagFile: 'soil' contents: 'Just a description.'.
	self assert: (self tagNamed: 'soil') title equals: 'Soil'
]

{ #category : #tests }
FOTagTest >> testTitleFallsBackToSlugWithoutDataFile [
	self assert: (self tagNamed: 'soil') title equals: 'Soil'
]

{ #category : #tests }
FOTagTest >> testTitleFromSlugCapitalizesEachHyphenatedWord [
	self assert: (FOTag titleFromSlug: 'soil') equals: 'Soil'.
	self assert: (FOTag titleFromSlug: 'byob-database') equals: 'Byob Database'
]

{ #category : #tests }
FOTagTest >> testTitleFromSlugHandlesSingleLetterWords [
	self assert: (FOTag titleFromSlug: 'a-b') equals: 'A B'
]

{ #category : #tests }
FOTagTest >> testTitleIsTakenFromDataFile [
	self writeTagFile: 'devops' contents: 'title: DevOps
slug: devops

Running things.'.
	self assert: (self tagNamed: 'devops') title equals: 'DevOps'
]
