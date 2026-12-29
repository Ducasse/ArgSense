Class {
	#name : 'AsRegistryTest',
	#superclass : 'AsFixtureTestCase',
	#category : 'ArgSense-Tests',
	#package : 'ArgSense-Tests'
}

{ #category : 'tests' }
AsRegistryTest >> testEvidenceIsDroppedWhenAnArgumentIsRenamed [

	(registry recordFor: fixtureClass >> #take:) evidences first addClass: ByteString.
	self compileFixture: 'take: aString
	^ aString'.
	self assert: (registry recordFor: fixtureClass >> #take:) evidences first observationCount equals: 0.
	self assert: registry allRecords size equals: 1
]

{ #category : 'tests' }
AsRegistryTest >> testEvidenceIsKeptWhenOnlyTheBodyChanges [

	| record |
	record := registry recordFor: fixtureClass >> #take:.
	self compileFixture: 'take: anObject
	^ nil'.
	self assert: (registry recordFor: fixtureClass >> #take:) identicalTo: record
]

{ #category : 'tests' }
AsRegistryTest >> testRecordHasOneEvidencePerArgument [

	| record |
	record := registry recordFor: fixtureClass >> #first:second:.
	self assert: record argumentNames asArray equals: #( 'a' 'b' ).
	self assert: record evidences size equals: 2.
	self deny: record evidences first identicalTo: record evidences second
]

{ #category : 'tests' }
AsRegistryTest >> testRecordOfUnknownMethod [

	registry recordFor: fixtureClass >> #take:.
	self assert: (registry recordOf: fixtureClass selector: #unary ifAbsent: [ #none ]) equals: #none.
	self assert: (registry recordOf: Object selector: #take: ifAbsent: [ #none ]) equals: #none
]

{ #category : 'tests' }
AsRegistryTest >> testRemoveAll [

	registry recordFor: fixtureClass >> #take:.
	registry removeAll.
	self assertEmpty: registry allRecords
]
