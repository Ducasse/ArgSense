"
I test `AsRecorder` and its handler `AsArgumentRecorder` on the methods of the fixture class.
I cannot run while another recorder is active, since only one can be.
"
Class {
	#name : 'AsRecorderTest',
	#superclass : 'AsFixtureTestCase',
	#instVars : [
		'recorder'
	],
	#category : 'ArgSense-Tests',
	#package : 'ArgSense-Tests'
}

{ #category : 'helpers' }
AsRecorderTest >> assertOnlyOriginalMethods: aDictionary [

	self assert: fixtureClass methodDict size equals: aDictionary size.
	aDictionary keysAndValuesDo: [ :selector :method | self assert: fixtureClass >> selector identicalTo: method ]
]

{ #category : 'helpers' }
AsRecorderTest >> originalMethods [

	^ (fixtureClass methods collect: [ :each | each selector -> each ]) asDictionary
]

{ #category : 'running' }
AsRecorderTest >> setUp [

	super setUp.
	recorder := AsRecorder onMethods: fixtureClass methods.
	recorder registry: registry
]

{ #category : 'running' }
AsRecorderTest >> tearDown [

	recorder ifNotNil: [ recorder uninstall ].
	super tearDown
]

{ #category : 'tests' }
AsRecorderTest >> testEvidenceAccumulatesOverRecordings [

	2 timesRepeat: [ recorder recordDuring: [ fixtureClass new take: 'abc' ] ].
	self assert: ((self evidenceOf: #take:) countOf: ByteString) equals: 2
]

{ #category : 'tests' }
AsRecorderTest >> testForPackages [

	| packageRecorder |
	packageRecorder := AsRecorder forPackages: {
		                   AsRecorder package.
		                   self class package }.
	self assert: (packageRecorder methods includes: AsRecorder >> #recordDuring:).
	self assert: (packageRecorder testClasses includes: self class)
]

{ #category : 'tests - errors' }
AsRecorderTest >> testInstallWhileAnotherIsActiveRaisesError [

	recorder install.
	self
		should: [ (AsRecorder onMethods: #(  )) install ]
		raise: Error
		whoseDescriptionIncludes: 'Another recorder is active'
		description: 'Only one recorder can be active'
]

{ #category : 'tests - uninstall' }
AsRecorderTest >> testMethodRecompiledWhileRecordingIsKept [
	"The new version is put directly in the method dictionary: MethodProxies does not support compiling in a class that has a proxy (P15-MethodProxiesBacklog)"

	| original newVersion |
	original := fixtureClass >> #take:.
	self compileFixture: 'take: anObject
	^ #new'.
	newVersion := fixtureClass >> #take:.
	fixtureClass methodDict at: #take: put: original.
	recorder recordDuring: [ fixtureClass methodDict at: #take: put: newVersion ].
	self assert: fixtureClass >> #take: identicalTo: newVersion.
	self assert: fixtureClass methodDict size equals: 5
]

{ #category : 'tests - uninstall' }
AsRecorderTest >> testMethodRemovedWhileRecordingStaysRemoved [

	| originals |
	originals := self originalMethods.
	originals removeKey: #take:.
	recorder recordDuring: [ fixtureClass methodDict removeKey: #take: ].
	self assertOnlyOriginalMethods: originals
]

{ #category : 'tests' }
AsRecorderTest >> testNothingIsRecordedOutsideRecordDuring [

	recorder recordDuring: [ ].
	fixtureClass new take: 'abc'.
	self assert: (self evidenceOf: #take:) observationCount equals: 0
]

{ #category : 'tests' }
AsRecorderTest >> testOnlyMethodsWithArgumentsAreSpied [

	self
		assertCollection: (recorder methods collect: [ :each | each selector ])
		hasSameElements: #( #take: #fail: #first:second: #a:b:c:d:e:f: )
]

{ #category : 'tests - uninstall' }
AsRecorderTest >> testOriginalMethodsAreBackAfterFailure [

	| originals |
	originals := self originalMethods.
	[ recorder recordDuring: [ fixtureClass new fail: 1 ] ]
		on: Error
		do: [ :error | error return ].
	self assertOnlyOriginalMethods: originals.
	self assert: ((self evidenceOf: #fail:) countOf: SmallInteger) equals: 1
]

{ #category : 'tests - uninstall' }
AsRecorderTest >> testOriginalMethodsAreBackAfterRecording [

	| originals |
	originals := self originalMethods.
	recorder recordDuring: [ self deny: fixtureClass >> #take: identicalTo: (originals at: #take:) ].
	self assertOnlyOriginalMethods: originals.
	self assert: AsRecorder activeRecorder isNil
]

{ #category : 'tests - uninstall' }
AsRecorderTest >> testRecompiledMethodIsSpiedInItsNewVersion [

	self compileFixture: 'take: anObject
	^ #new'.
	self assert: (recorder recordDuring: [ fixtureClass new take: 'abc' ]) equals: #new.
	self assert: ((self evidenceOf: #take:) countOf: ByteString) equals: 1
]

{ #category : 'tests' }
AsRecorderTest >> testRecordArgumentClass [

	| result |
	result := recorder recordDuring: [
		          fixtureClass new take: 'abc'.
		          fixtureClass new take: nil.
		          fixtureClass new take: #( 1 ) ].
	self assert: result equals: #( 1 ).
	self assertCollection: (self evidenceOf: #take:) classes hasSameElements: {
		ByteString.
		Array }.
	self assert: (self evidenceOf: #take:) mayBeNil
]

{ #category : 'tests' }
AsRecorderTest >> testRecordEachArgumentAtItsPosition [

	| evidences |
	recorder recordDuring: [ fixtureClass new first: 'abc' second: 3 ].
	evidences := (registry recordOf: fixtureClass selector: #first:second: ifAbsent: [ ]) evidences.
	self assert: evidences first classes asArray equals: { ByteString }.
	self assert: evidences second classes asArray equals: { SmallInteger }
]

{ #category : 'tests' }
AsRecorderTest >> testRecordMethodWithSixArguments [
	"Beyond five arguments the proxy calls another hook"

	| evidences |
	recorder recordDuring: [
		fixtureClass new
			a: 1
			b: 2
			c: 3
			d: 4
			e: 5
			f: 'six' ].
	evidences := (registry recordOf: fixtureClass selector: #a:b:c:d:e:f: ifAbsent: [ ]) evidences.
	self assert: (evidences collect: [ :each | each classes asArray first ]) equals: {
		SmallInteger.
		SmallInteger.
		SmallInteger.
		SmallInteger.
		SmallInteger.
		ByteString }
]

{ #category : 'tests' }
AsRecorderTest >> testTestMethodsAreNotSpied [

	self assertEmpty: (AsRecorder onMethods: { (AsFixtureTestCase >> #compileFixture:) }) methods
]

{ #category : 'tests - uninstall' }
AsRecorderTest >> testUninstallActiveRecorder [

	| originals |
	originals := self originalMethods.
	recorder install.
	self assert: AsRecorder activeRecorder identicalTo: recorder.
	AsRecorder uninstallActiveRecorder.
	self assertOnlyOriginalMethods: originals
]
