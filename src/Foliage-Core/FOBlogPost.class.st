Class {
	#name : #FOBlogPost,
	#superclass : #FOFoliagePage,
	#category : #'Foliage-Core-Blog'
}

{ #category : #accessing }
FOBlogPost >> abstract [
	"The abstract: the 'abstract:' frontmatter field if the author wrote one,
	otherwise a plain-text excerpt of the post body. The leading level-1
	heading is the post title, which the abstract templates already show, so
	it is left out of the excerpt."
	| written fullText |
	written := self meta at: #abstract ifAbsent: [ nil ].
	(written isString and: [ written trimBoth notEmpty ])
		ifTrue: [ ^ written trimBoth ].
	fullText := String streamContents: [ :out |
		self abstractBlocks
			do: [ :each | out nextPutAll: (FOPlainTextVisitor render: each) ]
			separatedBy: [ out space ] ].
	^ fullText first: (fullText size min: self abstractAmountOfCharacters)
]

{ #category : #accessing }
FOBlogPost >> abstractAmountOfCharacters [
	^ 400
]

{ #category : #private }
FOBlogPost >> abstractBlocks [
	| blocks |
	blocks := self document children.
	^ (blocks notEmpty and: [ (blocks first isKindOf: FOHeader) and: [ blocks first level = 1 ] ])
		ifTrue: [ blocks allButFirst ]
		ifFalse: [ blocks ]
]

{ #category : #accessing }
FOBlogPost >> abstractLayout [
	^ self meta
		at: #abstractLayout
		ifAbsent: [ self defaultAbstractLayout ]
]

{ #category : #accessing }
FOBlogPost >> abstractTemplate [
	^ (self website templatePathForLayout: self abstractLayout) asMustacheTemplate
]

{ #category : #visiting }
FOBlogPost >> acceptFOVisitor: aFOVisitor [
	^ aFOVisitor visitBlogPost: self
]

{ #category : #accessing }
FOBlogPost >> defaultAbstractLayout [
	^ 'blog-post-abstract'
]

{ #category : #accessing }
FOBlogPost >> defaultLayout [
	"The old code's default here was 'blogpost' (no hyphen), which never
	matches the actual template file name ('blog-post') or the layout real
	content always sets explicitly in its own frontmatter - fixed to match,
	since a post that ever fell back to this default would otherwise fail to
	find its template."
	^ 'blog-post'
]

{ #category : #testing }
FOBlogPost >> hasSeries [
	^ self series notNil
]

{ #category : #testing }
FOBlogPost >> hasTags [
	^ self tags notEmpty
]

{ #category : #testing }
FOBlogPost >> isPost [
	^ true
]

{ #category : #accessing }
FOBlogPost >> renderAbstract [
	^ self newRenderContext renderTemplate: self abstractTemplate
]

{ #category : #accessing }
FOBlogPost >> series [
	"The frontmatter 'series: <slug>' key, e.g. 'series: soil' - a post
	belongs to at most one series; absent means it isn't part of one."
	^ self meta at: #series ifAbsent: [ nil ]
]

{ #category : #accessing }
FOBlogPost >> tags [
	"Frontmatter 'tags: [a, b]'. A missing key yields no tags; a value that
	came through as a plain string (e.g. a forgotten-brackets typo, 'tags: a')
	is treated as a single-element list rather than iterated character-by-
	character."
	| raw |
	raw := self meta at: #tags ifAbsent: [ #() ].
	^ raw isString ifTrue: [ { raw } ] ifFalse: [ raw ]
]

{ #category : #'instance creation' }
FOBlogPost >> renderContextClass [
	^ FOBlogPostRenderContext
]
