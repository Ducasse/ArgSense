"
I represent what was observed about one argument of one method: the classes of the objects it received, how often each was seen, and one test that shows it.
An `AsMethodRecord` keeps one of me for each argument.

## Examples

```
AsArgumentEvidence exampleEvidence
```

## Design Rationale

- I keep classes and never the observed objects, so recording a test run does not keep its objects alive.
- I keep one example test per class, not one per argument, because the reader of a mismatch wants to see the test that passed the surprising class.
- `nil` is counted like any other object, but `classes` leaves it out and `mayBeNil` reports it: `nil` says that the argument is optional, not what its type is.

## Usage

1. `AsMethodRecord` creates me, empty, when a method is first recorded.
2. `AsArgumentRecorder` sends me `addClass:` each time the spied method is executed.
3. Clients then read `classes`, `countOf:` and `exampleTestFor:`.

I am mutable and only grow. I am discarded with my record when the arguments of the method change.

## Implementation Notes

- The running test is looked up only the first time a class is seen, because `addClass:` runs on every execution of a spied method.
- `addClass:` is not protected against concurrent access: counts may be slightly low when a test uses several processes.
- I reference the observed classes strongly, including the ones a test builds and forgets.
"
Class {
	#name : 'AsArgumentEvidence',
	#superclass : 'Object',
	#instVars : [
		'counts',
		'exampleTests'
	],
	#category : 'ArgSense-Core',
	#package : 'ArgSense-Core'
}

{ #category : 'examples' }
AsArgumentEvidence class >> exampleEvidence [
	"Evidence for an argument that received two strings and nil."

	<example>
	^ self instanceStringOrNil inspect
]

{ #category : 'instances' }
AsArgumentEvidence class >> instanceStringOrNil [

	<sampleInstance>
	^ self new
		  addClass: ByteString;
		  addClass: ByteString;
		  addClass: UndefinedObject;
		  yourself
]

{ #category : 'adding' }
AsArgumentEvidence >> addClass: aClass [
	"Count one more object of this class"

	counts at: aClass put: (counts at: aClass ifAbsent: [
		 self rememberTestFor: aClass.
		 0 ]) + 1
]

{ #category : 'accessing' }
AsArgumentEvidence >> classes [
	"Answer the classes seen, without the one of nil: see mayBeNil"

	^ counts keys reject: [ :each | each == UndefinedObject ]
]

{ #category : 'accessing' }
AsArgumentEvidence >> countOf: aClass [

	^ counts at: aClass ifAbsent: [ 0 ]
]

{ #category : 'accessing' }
AsArgumentEvidence >> exampleTestFor: aClass [
	"Answer an association from the test class to the test selector, or nil when the class was not seen in a test"

	^ exampleTests at: aClass ifAbsent: [ nil ]
]

{ #category : 'initialization' }
AsArgumentEvidence >> initialize [

	super initialize.
	counts := IdentityDictionary new.
	exampleTests := IdentityDictionary new
]

{ #category : 'testing' }
AsArgumentEvidence >> isEmpty [

	^ counts isEmpty
]

{ #category : 'testing' }
AsArgumentEvidence >> mayBeNil [

	^ counts includesKey: UndefinedObject
]

{ #category : 'accessing' }
AsArgumentEvidence >> observationCount [

	^ counts values inject: 0 into: [ :sum :each | sum + each ]
]

{ #category : 'printing' }
AsArgumentEvidence >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	counts associations
		do: [ :each |
			aStream
				print: each key;
				space;
				print: each value ]
		separatedBy: [ aStream nextPutAll: ', ' ].
	aStream nextPut: $)
]

{ #category : 'private' }
AsArgumentEvidence >> rememberTestFor: aClass [

	| environment |
	environment := CurrentExecutionEnvironment value.
	environment isTest ifFalse: [ ^ self ].
	environment testCase ifNotNil: [ :testCase | exampleTests at: aClass put: testCase class -> testCase selector ]
]
