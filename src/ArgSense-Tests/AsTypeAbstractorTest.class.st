Class {
	#name : 'AsTypeAbstractorTest',
	#superclass : 'TestCase',
	#instVars : [
		'abstractor'
	],
	#category : 'ArgSense-Tests',
	#package : 'ArgSense-Tests'
}

{ #category : 'running' }
AsTypeAbstractorTest >> setUp [

	super setUp.
	abstractor := AsTypeAbstractor new
]

{ #category : 'tests' }
AsTypeAbstractorTest >> testBlocks [
	"The compiler chooses a different class for each of these blocks"

	self
		assert: (abstractor typeOfClasses: {
			 [ 3 ] class.
			 [ :x | x ] class.
			 [ self ] class.
			 [ :x | 3 ] class })
		equals: BlockClosure
]

{ #category : 'tests' }
AsTypeAbstractorTest >> testClassesAsArguments [

	self
		assert: (abstractor typeOfClasses: {
			 String class.
			 Object class })
		equals: Class
]

{ #category : 'tests' }
AsTypeAbstractorTest >> testCommonSuperclass [

	self
		assert: (abstractor typeOfClasses: {
			 1 class.
			 1.5 class })
		equals: Number.
	self
		assert: (abstractor typeOfClasses: {
			 Array.
			 OrderedCollection })
		equals: SequenceableCollection.
	self
		assert: (abstractor typeOfClasses: {
			 ByteString.
			 ByteSymbol })
		equals: String
]

{ #category : 'tests' }
AsTypeAbstractorTest >> testCompatibility [

	self assert: (abstractor is: ByteString compatibleWith: String).
	self assert: (abstractor is: ByteString compatibleWith: ByteString).
	self assert: (abstractor is: OrderedDictionary compatibleWith: Dictionary).
	self assert: (abstractor is: ZnCharacterReadStream compatibleWith: Stream).
	self assert: (abstractor is: String class compatibleWith: Class).
	self deny: (abstractor is: Array compatibleWith: String).
	self deny: (abstractor is: Dictionary compatibleWith: OrderedDictionary)
]

{ #category : 'tests' }
AsTypeAbstractorTest >> testDictionariesWithoutCommonInheritance [

	self
		assert: (abstractor typeOfClasses: {
			 Dictionary.
			 OrderedDictionary })
		equals: Dictionary.
	self assert: (abstractor typeOfClasses: { OrderedDictionary }) equals: OrderedDictionary
]

{ #category : 'tests' }
AsTypeAbstractorTest >> testEvidenceAgreesOnlyWhenAllClassesDo [

	| evidence |
	evidence := AsArgumentEvidence new.
	evidence addClass: ByteString.
	self assert: (abstractor evidence: evidence agreesWith: String).
	evidence addClass: Array.
	self deny: (abstractor evidence: evidence agreesWith: String)
]

{ #category : 'tests' }
AsTypeAbstractorTest >> testImplementationClassesAreHidden [

	self assert: (abstractor typeOfClasses: { ByteString }) equals: String.
	self assert: (abstractor typeOfClasses: { ByteSymbol }) equals: Symbol.
	self assert: (abstractor typeOfClasses: { 1 class }) equals: Integer.
	self assert: (abstractor typeOfClasses: { (2 raisedTo: 100) class }) equals: Integer.
	self assert: (abstractor typeOfClasses: { 1.5 class }) equals: Float.
	self assert: (abstractor typeOfClasses: { true class }) equals: Boolean
]

{ #category : 'tests' }
AsTypeAbstractorTest >> testObjectIsNoType [

	self assert: (abstractor typeOfClasses: {
		 ByteString.
		 1 class }) isNil.
	self assert: (abstractor typeOfClasses: { Object }) isNil
]

{ #category : 'tests' }
AsTypeAbstractorTest >> testOtherClassesAreKept [

	self assert: (abstractor typeOfClasses: { ReadStream }) equals: ReadStream
]

{ #category : 'tests' }
AsTypeAbstractorTest >> testTypeOfEvidence [

	| evidence |
	evidence := AsArgumentEvidence new.
	self assert: (abstractor typeOf: evidence) isNil.
	evidence addClass: UndefinedObject.
	self assert: (abstractor typeOf: evidence) isNil.
	evidence addClass: ByteString.
	self assert: (abstractor typeOf: evidence) equals: String
]
