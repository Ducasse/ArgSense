"
I give my subclasses a class with a few methods to spy. setUp builds it without installing it in the image.
"
Class {
	#name : 'AsFixtureTestCase',
	#superclass : 'TestCase',
	#instVars : [
		'fixtureClass',
		'registry'
	],
	#category : 'ArgSense-Tests',
	#package : 'ArgSense-Tests'
}

{ #category : 'helpers' }
AsFixtureTestCase >> compileFixture: aString [

	fixtureClass
		compile: aString
		classified: #fixture
		withStamp: nil
		logSource: false
]

{ #category : 'helpers' }
AsFixtureTestCase >> evidenceOf: aSelector [
	"Answer the evidence for the first argument"

	^ (registry recordOf: fixtureClass selector: aSelector ifAbsent: [ self fail: 'No record of ' , aSelector ]) evidences first
]

{ #category : 'helpers' }
AsFixtureTestCase >> newFixtureClass [
	"A class in a private environment, so that nothing is installed or announced"

	| environment |
	environment := SystemEnvironment new.
	environment codeChangeAnnouncer: Announcer new.
	environment at: #Object put: Object.
	environment at: #FixedLayout put: FixedLayout.
	^ (Object << #AsFixture)
		  environment: environment;
		  build
]

{ #category : 'running' }
AsFixtureTestCase >> setUp [

	super setUp.
	registry := AsRegistry new.
	fixtureClass := self newFixtureClass.
	self compileFixture: 'take: anObject
	^ anObject'.
	self compileFixture: 'fail: anObject
	^ self error: ''expected failure'''.
	self compileFixture: 'unary
	^ 1'.
	self compileFixture: 'first: a second: b
	^ { a. b }'.
	self compileFixture: 'a: a b: b c: c d: d e: e f: f
	^ f'
]
