Class {
	#name : #FOPublisherTest,
	#superclass : #TestCase,
	#instVars : [
		'tempDir',
		'publisher'
	],
	#category : #'Foliage-Publisher-Tests'
}

{ #category : #running }
FOPublisherTest >> setUp [
	super setUp.
	tempDir := FileLocator temp / ('fo-publisher-test-', UUID new asString36).
	tempDir ensureCreateDirectory.
	(tempDir / 'source' / 'blog') ensureCreateDirectory.
	(tempDir / 'source' / 'templates') ensureCreateDirectory.
	(tempDir / 'source' / 'blog' / 'jan.md') writeStreamDo: [ :s |
		s nextPutAll: 'title: Jan post', String lf,
			'layout: blog-post', String lf,
			'publishDate: 2020-01-01', String lf,
			String lf,
			'January text.' ].
	(tempDir / 'source' / 'templates' / 'blog-post') writeStreamDo: [ :s |
		s nextPutAll: '<html><title>{{page.title}}</title>{{{ body }}}</html>' ].
	(tempDir / 'source' / 'templates' / 'blog') writeStreamDo: [ :s |
		s nextPutAll: '<html><title>{{page.title}}</title>{{{ body }}}</html>' ].
	(tempDir / 'source' / 'templates' / 'blog-post-abstract') writeStreamDo: [ :s |
		s nextPutAll: '<article>{{abstract}}</article>' ].
	(tempDir / 'source' / 'templates' / 'series-abstract') writeStreamDo: [ :s |
		s nextPutAll: '<section><a href="{{pathString}}">{{title}}</a>: {{abstract}}</section>' ].
	(tempDir / 'source' / 'templates' / 'tag-abstract') writeStreamDo: [ :s |
		s nextPutAll: '<section><a href="{{pathString}}">{{title}}</a>: {{abstract}}</section>' ].
	(tempDir / 'source' / 'templates' / 'rss.xml') writeStreamDo: [ :s |
		s nextPutAll: '<rss>{{# channels }}<channel>{{# items }}<item><title>{{title}}</title></item>{{/ items }}</channel>{{/ channels }}</rss>' ].
	publisher := FOPublisher new
		baseUri: 'https://example.test';
		sourcePath: (tempDir / 'source') fullName;
		outputPath: (tempDir / 'generated') fullName;
		templatePath: 'templates';
		blogs: { #blog -> 'My Blog' };
		yourself
]

{ #category : #running }
FOPublisherTest >> tearDown [
	tempDir ifNotNil: [ tempDir exists ifTrue: [ tempDir deleteAll ] ].
	super tearDown
]

{ #category : #tests }
FOPublisherTest >> testPublishGeneratesPostOverviewAndFeed [
	publisher publish.
	self assert: (tempDir / 'generated' / 'blog' / 'jan.html') exists.
	self assert: (tempDir / 'generated' / 'blog' / 'index.html') exists.
	self assert: (tempDir / 'generated' / 'blog' / 'rss.xml') exists.
	self assert: ((tempDir / 'generated' / 'blog' / 'jan.html') contents includesSubstring: 'January text.').
	self assert: ((tempDir / 'generated' / 'blog' / 'index.html') contents includesSubstring: 'January text.').
	self assert: ((tempDir / 'generated' / 'blog' / 'rss.xml') contents includesSubstring: 'Jan post')
]

{ #category : #tests }
FOPublisherTest >> testPublishPaginatesOverviewPastDefaultPageSizeOfTen [
	"jan.md (from setUp) plus 10 more posts = 11 published posts total,
	one more than the default page size of 10 - should split into
	index.html (10 newest, 'older' link to page2) + page2.html (1 oldest,
	'newer' link back to index.html, no 'older' link since it's the last
	page)."
	1 to: 10 do: [ :n |
		(tempDir / 'source' / 'blog' / ('post', n printString, '.md')) writeStreamDo: [ :s |
			s nextPutAll: 'title: Post ', n printString, String lf,
				'layout: blog-post', String lf,
				'publishDate: 2020-02-', (n + 10) printString, String lf,
				String lf,
				'Post ', n printString, ' text.' ] ].
	publisher publish.
	self assert: (tempDir / 'generated' / 'blog' / 'index.html') exists.
	self assert: (tempDir / 'generated' / 'blog' / 'page2.html') exists.
	self assert: ((tempDir / 'generated' / 'blog' / 'index.html') contents includesSubstring: 'href="/blog/page2.html">&larr; older</a>').
	self assert: ((tempDir / 'generated' / 'blog' / 'index.html') contents includesSubstring: 'newer') not.
	self assert: ((tempDir / 'generated' / 'blog' / 'index.html') contents includesSubstring: 'January text.') not.
	self assert: ((tempDir / 'generated' / 'blog' / 'page2.html') contents includesSubstring: 'href="/blog/index.html">newer &rarr;</a>').
	self assert: ((tempDir / 'generated' / 'blog' / 'page2.html') contents includesSubstring: 'older') not.
	self assert: ((tempDir / 'generated' / 'blog' / 'page2.html') contents includesSubstring: 'January text.')
]

{ #category : #tests }
FOPublisherTest >> testPublishGeneratesSeriesOverviewPage [
	| html |
	(tempDir / 'source' / 'blog' / 'soil1.md') writeStreamDo: [ :s |
		s nextPutAll: 'title: Soil part 1', String lf,
			'layout: blog-post', String lf,
			'publishDate: 2026-07-20', String lf,
			'series: soil', String lf,
			String lf,
			'Soil part 1 text.' ].
	(tempDir / 'source' / 'blog' / 'soil2.md') writeStreamDo: [ :s |
		s nextPutAll: 'title: Soil part 2', String lf,
			'layout: blog-post', String lf,
			'publishDate: 2026-07-21', String lf,
			'series: soil', String lf,
			String lf,
			'Soil part 2 text.' ].
	publisher publish.
	self assert: (tempDir / 'generated' / 'blog' / 'series' / 'soil.html') exists.
	html := (tempDir / 'generated' / 'blog' / 'series' / 'soil.html') contents.
	self assert: (html includesSubstring: '<title>Soil</title>').
	self assert: (html includesSubstring: 'Soil part 1 text.').
	self assert: (html includesSubstring: 'Soil part 2 text.').
	self assert: (html indexOfSubCollection: 'Soil part 1 text.') <
		(html indexOfSubCollection: 'Soil part 2 text.').
	self assert: (tempDir / 'generated' / 'blog' / 'series' / 'index.html') exists.
	self assert: ((tempDir / 'generated' / 'blog' / 'series' / 'index.html') contents
		includesSubstring: '<a href="/blog/series/soil.html">Soil</a>')
]

{ #category : #tests }
FOPublisherTest >> testPublishCreatesNoSeriesFolderWhenNoPostHasASeries [
	publisher publish.
	self deny: (tempDir / 'generated' / 'blog' / 'series') exists
]

{ #category : #tests }
FOPublisherTest >> testPublishGeneratesTagOverviewPage [
	| html |
	(tempDir / 'source' / 'blog' / 'soil1.md') writeStreamDo: [ :s |
		s nextPutAll: 'title: Soil post 1', String lf,
			'layout: blog-post', String lf,
			'publishDate: 2026-07-20', String lf,
			'tags: [soil, database]', String lf,
			String lf,
			'Soil post 1 text.' ].
	(tempDir / 'source' / 'blog' / 'soil2.md') writeStreamDo: [ :s |
		s nextPutAll: 'title: Soil post 2', String lf,
			'layout: blog-post', String lf,
			'publishDate: 2026-07-21', String lf,
			'tags: [soil]', String lf,
			String lf,
			'Soil post 2 text.' ].
	publisher publish.
	self assert: (tempDir / 'generated' / 'blog' / 'tags' / 'soil' / 'index.html') exists.
	html := (tempDir / 'generated' / 'blog' / 'tags' / 'soil' / 'index.html') contents.
	self assert: (html includesSubstring: '<title>Soil</title>').
	self assert: (html includesSubstring: 'Soil post 1 text.').
	self assert: (html includesSubstring: 'Soil post 2 text.').
	self assert: (html indexOfSubCollection: 'Soil post 2 text.') <
		(html indexOfSubCollection: 'Soil post 1 text.').
	self assert: (tempDir / 'generated' / 'blog' / 'tags' / 'database' / 'index.html') exists.
	self assert: (tempDir / 'generated' / 'blog' / 'tags' / 'index.html') exists.
	self assert: ((tempDir / 'generated' / 'blog' / 'tags' / 'index.html') contents
		includesSubstring: '<a href="/blog/tags/soil/index.html">Soil</a>')
]

{ #category : #tests }
FOPublisherTest >> testPublishPaginatesTagOverviewPastDefaultPageSizeOfTen [
	1 to: 11 do: [ :n |
		(tempDir / 'source' / 'blog' / ('soil', n printString, '.md')) writeStreamDo: [ :s |
			s nextPutAll: 'title: Soil post ', n printString, String lf,
				'layout: blog-post', String lf,
				'publishDate: 2026-08-', (n < 10 ifTrue: [ '0', n printString ] ifFalse: [ n printString ]), String lf,
				'tags: [soil]', String lf,
				String lf,
				'Soil post ', n printString, ' text.' ] ].
	publisher publish.
	self assert: (tempDir / 'generated' / 'blog' / 'tags' / 'soil' / 'index.html') exists.
	self assert: (tempDir / 'generated' / 'blog' / 'tags' / 'soil' / 'page2.html') exists.
	self assert: ((tempDir / 'generated' / 'blog' / 'tags' / 'soil' / 'index.html') contents
		includesSubstring: 'href="/blog/tags/soil/page2.html">&larr; older</a>').
	self assert: ((tempDir / 'generated' / 'blog' / 'tags' / 'soil' / 'page2.html') contents
		includesSubstring: 'href="/blog/tags/soil/index.html">newer &rarr;</a>')
]

{ #category : #tests }
FOPublisherTest >> testPublishCreatesNoTagsFolderWhenNoPostHasATag [
	publisher publish.
	self deny: (tempDir / 'generated' / 'blog' / 'tags') exists
]

{ #category : #tests }
FOPublisherTest >> testDefaults [
	| fresh |
	fresh := FOPublisher new.
	self assert: fresh sourcePath equals: '.'.
	self assert: fresh outputPath equals: 'generated'.
	self assert: fresh templatePath equals: 'templates'.
	self assert: fresh blogs isEmpty
]
