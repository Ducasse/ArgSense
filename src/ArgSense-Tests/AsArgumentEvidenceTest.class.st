Class {
	#name : 'AsArgumentEvidenceTest',
	#superclass : 'TestCase',
	#category : 'ArgSense-Tests',
	#package : 'ArgSense-Tests'
}

{ #category : 'tests' }
AsArgumentEvidenceTest >> testAddClassCountsEachClass [

	| evidence |
	evidence := AsArgumentEvidence new.
	evidence
		addClass: ByteString;
		addClass: ByteString;
		addClass: Array.
	self assert: (evidence countOf: ByteString) equals: 2.
	self assert: (evidence countOf: Array) equals: 1.
	self assert: (evidence countOf: Set) equals: 0.
	self assert: evidence observationCount equals: 3
]

{ #category : 'tests' }
AsArgumentEvidenceTest >> testExampleTestIsTheRunningTest [

	| evidence |
	evidence := AsArgumentEvidence new.
	evidence addClass: ByteString.
	self assert: (evidence exampleTestFor: ByteString) equals: self class -> testSelector.
	self assert: (evidence exampleTestFor: Array) isNil
]

{ #category : 'tests' }
AsArgumentEvidenceTest >> testNewEvidenceIsEmpty [

	| evidence |
	evidence := AsArgumentEvidence new.
	self assert: evidence isEmpty.
	self assert: evidence observationCount equals: 0.
	evidence addClass: ByteString.
	self deny: evidence isEmpty
]

{ #category : 'tests' }
AsArgumentEvidenceTest >> testNilIsSetAside [

	| evidence |
	evidence := AsArgumentEvidence new.
	evidence addClass: ByteString.
	self deny: evidence mayBeNil.
	evidence addClass: UndefinedObject.
	self assert: evidence mayBeNil.
	self assert: evidence classes asArray equals: { ByteString }
]
