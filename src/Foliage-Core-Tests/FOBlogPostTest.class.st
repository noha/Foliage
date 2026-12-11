Class {
	#name : #FOBlogPostTest,
	#superclass : #TestCase,
	#category : #'Foliage-Core-Tests'
}

{ #category : #private }
FOBlogPostTest >> postFromMarkdown: aString [
	^ FOBlogPost new
		document: (FOMarkdownParser parse: aString);
		yourself
]

{ #category : #tests }
FOBlogPostTest >> testAbstractDoesNotStartWithTheTitle [
	| post |
	post := self postFromMarkdown: '# My title

First paragraph.

Second paragraph.'.
	self assert: post abstract equals: 'First paragraph. Second paragraph.'
]

{ #category : #tests }
FOBlogPostTest >> testAbstractFromFrontmatterIsNotShortened [
	| post text |
	text := String new: 600 withAll: $b.
	post := self postFromMarkdown: '# Title

Body text.'.
	post meta at: #abstract put: text.
	self assert: post abstract equals: text
]

{ #category : #tests }
FOBlogPostTest >> testAbstractFromFrontmatterReplacesTheExcerpt [
	| post |
	post := self postFromMarkdown: '# Title

Body text.'.
	post meta at: #abstract put: 'Written by hand.'.
	self assert: post abstract equals: 'Written by hand.'
]

{ #category : #tests }
FOBlogPostTest >> testAbstractIgnoresAnEmptyFrontmatterField [
	| post |
	post := self postFromMarkdown: '# Title

Body text.'.
	post meta at: #abstract put: ''.
	self assert: post abstract equals: 'Body text.'
]

{ #category : #tests }
FOBlogPostTest >> testAbstractIsLimitedInLength [
	| post |
	post := self postFromMarkdown: '# Title

', (String new: 1000 withAll: $a).
	self assert: post abstract size equals: post abstractAmountOfCharacters
]

{ #category : #tests }
FOBlogPostTest >> testAbstractKeepsLaterHeadings [
	| post |
	post := self postFromMarkdown: '# My title

Intro.

## Section

Body.'.
	self assert: post abstract equals: 'Intro. Section Body.'
]

{ #category : #tests }
FOBlogPostTest >> testAbstractKeepsLeadingTextWithoutTitle [
	| post |
	post := self postFromMarkdown: 'Just text.

More text.'.
	self assert: post abstract equals: 'Just text. More text.'
]

{ #category : #tests }
FOBlogPostTest >> testAbstractOfEmptyDocumentIsEmpty [
	self assert: (self postFromMarkdown: '') abstract equals: ''
]

{ #category : #tests }
FOBlogPostTest >> testAbstractOfTitleOnlyDocumentIsEmpty [
	self assert: (self postFromMarkdown: '# My title') abstract equals: ''
]
