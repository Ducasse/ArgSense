Class {
	#name : 'AsArgumentUseTest',
	#superclass : 'AsFixtureTestCase',
	#category : 'ArgSense-Tests',
	#package : 'ArgSense-Tests'
}

{ #category : 'running' }
AsArgumentUseTest >> setUp [

	super setUp.
	self compileFixture: 'use: anObject with: other
	anObject size; first.
	#( 1 ) do: [ :each | anObject asUppercase. each printString ].
	other foo: anObject.
	^ anObject size negated'
]

{ #category : 'tests' }
AsArgumentUseTest >> testArgumentThatReceivesNoMessage [

	self assertEmpty: (self useOf: #take: index: 1) messages
]

{ #category : 'tests' }
AsArgumentUseTest >> testBlockArgumentWithTheSameNameIsAnotherVariable [

	self compileFixture: 'shadow: anObject
	anObject size.
	^ [ :anObject | anObject asUppercase ]'.
	self assertCollection: (self useOf: #shadow: index: 1) messages hasSameElements: #( size )
]

{ #category : 'tests' }
AsArgumentUseTest >> testClassWithItsOwnDoesNotUnderstand [

	| use |
	use := self useOf: #use:with: index: 2.
	self assertCollection: (use messagesNotUnderstoodBy: fixtureClass) hasSameElements: #( foo: ).
	self compileFixture: 'doesNotUnderstand: aMessage
	^ self'.
	self assertEmpty: (use messagesNotUnderstoodBy: fixtureClass)
]

{ #category : 'tests' }
AsArgumentUseTest >> testMessagesNotUnderstood [

	| use |
	use := self useOf: #use:with: index: 1.
	self assertEmpty: (use messagesNotUnderstoodBy: ByteString).
	self assertCollection: (use messagesNotUnderstoodBy: Array) hasSameElements: #( asUppercase )
]

{ #category : 'tests' }
AsArgumentUseTest >> testMessagesOfEachArgument [

	self assertCollection: (self useOf: #use:with: index: 1) messages hasSameElements: #( size first asUppercase ).
	self assertCollection: (self useOf: #use:with: index: 2) messages hasSameElements: #( foo: )
]

{ #category : 'helpers' }
AsArgumentUseTest >> useOf: aSelector index: anInteger [

	^ AsArgumentUse onMethod: fixtureClass >> aSelector index: anInteger
]
