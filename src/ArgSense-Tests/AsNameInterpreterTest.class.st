Class {
	#name : 'AsNameInterpreterTest',
	#superclass : 'TestCase',
	#instVars : [
		'environment',
		'interpreter'
	],
	#category : 'ArgSense-Tests',
	#package : 'ArgSense-Tests'
}

{ #category : 'helpers' }
AsNameInterpreterTest >> assert: aString suggests: aClassName by: aRule [

	| hint |
	hint := interpreter interpret: aString.
	self assert: (hint type ifNotNil: [ :type | type name ]) equals: aClassName.
	self assert: hint rule equals: aRule
]

{ #category : 'helpers' }
AsNameInterpreterTest >> newClass: aSymbol from: aClass [

	| class |
	class := (aClass << aSymbol)
		         environment: environment;
		         build.
	environment at: aSymbol put: class.
	^ class
]

{ #category : 'running' }
AsNameInterpreterTest >> setUp [
	"The classes are built in a private environment, so that nothing is installed or announced"

	| block |
	super setUp.
	environment := SystemEnvironment new.
	environment codeChangeAnnouncer: Announcer new.
	{
		Object.
		FixedLayout.
		TestCase.
		String.
		Stream.
		Text.
		Link } do: [ :each | environment at: each name put: each ].
	environment at: #Transcript put: 'not a class'.
	block := self newClass: #FooBlock from: Object.
	interpreter := AsNameInterpreter new
		               environment: environment;
		               projectClasses: {
			               block.
			               (self newClass: #FooCodeBlock from: block).
			               (self newClass: #FooHeaderBlock from: block).
			               (self newClass: #FooHeaderBlockTest from: TestCase).
			               (self newClass: #FooHTMLTag from: Object).
			               (self newClass: #FooLinkBlock from: block).
			               (self newClass: #FooListBlock from: block).
			               (self newClass: #FooListWriter from: Object).
			               (self newClass: #FooStringMorph from: Object).
			               (self newClass: #FooText from: Object).
			               (self newClass: #FooTreeWriter from: Object).
			               (self newClass: #BarParser from: Object) };
		               yourself
]

{ #category : 'tests' }
AsNameInterpreterTest >> testAcronym [

	self assert: 'anHTMLTag' suggests: #FooHTMLTag by: #projectClass
]

{ #category : 'tests' }
AsNameInterpreterTest >> testAlternatives [

	self assert: 'aStringOrText' suggests: nil by: #alternatives.
	self assert: (interpreter interpret: 'aStringOrText') hasAlternatives.
	self deny: (interpreter interpret: 'anOrder') hasAlternatives
]

{ #category : 'tests' }
AsNameInterpreterTest >> testAnotherAndFinalDigits [

	self assert: 'anotherString' suggests: #String by: #className.
	self assert: 'aString2' suggests: #String by: #className
]

{ #category : 'tests' }
AsNameInterpreterTest >> testClassName [

	self assert: 'aString' suggests: #String by: #className.
	self assert: 'aFooListBlock' suggests: #FooListBlock by: #className
]

{ #category : 'tests' }
AsNameInterpreterTest >> testConvention [

	self assert: 'aBlock' suggests: #BlockClosure by: #convention.
	self assert: 'aSelector' suggests: #Symbol by: #convention
]

{ #category : 'tests' }
AsNameInterpreterTest >> testGlobalThatIsNotAClassSuggestsNothing [

	self assert: 'aTranscript' suggests: nil by: #role
]

{ #category : 'tests' }
AsNameInterpreterTest >> testLongestEnding [

	self assert: 'aTokenStream' suggests: #Stream by: #ending.
	self assert: 'aSortBlock' suggests: #BlockClosure by: #ending.
	self assert: 'aBigCodeBlock' suggests: #FooCodeBlock by: #ending
]

{ #category : 'tests' }
AsNameInterpreterTest >> testNoCommonEndingWhenSeveralAreEquallyFrequent [

	interpreter projectClasses: {
		(environment at: #FooHeaderBlock).
		(environment at: #FooTreeWriter) }.
	self assert: 'aHeader' suggests: nil by: #role
]

{ #category : 'tests' }
AsNameInterpreterTest >> testObjectSuggestsNothing [

	self assert: 'anObject' suggests: nil by: #role
]

{ #category : 'tests' }
AsNameInterpreterTest >> testProjectClassStart [

	self assert: 'aHeader' suggests: #FooHeaderBlock by: #projectClassStart
]

{ #category : 'tests' }
AsNameInterpreterTest >> testProjectClassStartNeedsTheCommonEnding [
	"Most Foo classes end with Block: Writer cannot be left out of FooTreeWriter"

	self assert: 'aTree' suggests: nil by: #role
]

{ #category : 'tests' }
AsNameInterpreterTest >> testProjectClassStartStopsAtWords [

	self assert: 'aHead' suggests: nil by: #role
]

{ #category : 'tests' }
AsNameInterpreterTest >> testProjectClassWinsOverClassName [
	"Text and Link also exist outside the project"

	self assert: 'aText' suggests: #FooText by: #projectClass.
	self assert: 'aLink' suggests: #FooLinkBlock by: #projectClassStart.
	self assert: 'aBigText' suggests: #FooText by: #ending
]

{ #category : 'tests' }
AsNameInterpreterTest >> testProjectClassWinsOverEnding [
	"By its ending, aCodeBlock would be a BlockClosure"

	self assert: 'aCodeBlock' suggests: #FooCodeBlock by: #projectClass
]

{ #category : 'tests' }
AsNameInterpreterTest >> testProjectClassWithoutPrefix [
	"Only one class starts with Bar: it is not a prefix"

	self assert: 'aParser' suggests: nil by: #role.
	self assert: 'aBarParser' suggests: #BarParser by: #projectClass
]

{ #category : 'tests' }
AsNameInterpreterTest >> testProjectPrefixDisablesEnding [
	"Foo announces a class of the project: the ending Block does not make it a BlockClosure"

	self assert: 'aFooCenterBlock' suggests: nil by: #role.
	self assert: 'aFooTokenStream' suggests: nil by: #role
]

{ #category : 'tests' }
AsNameInterpreterTest >> testRoleName [

	#( 'index' 'start' 'a' 'string' 'theString' 'arrayString' ) do: [ :each | self assert: each suggests: nil by: #role ]
]

{ #category : 'tests' }
AsNameInterpreterTest >> testUnrelatedCandidatesSuggestNothing [
	"FooListBlock or FooListWriter?"

	self assert: 'aList' suggests: nil by: #role
]
