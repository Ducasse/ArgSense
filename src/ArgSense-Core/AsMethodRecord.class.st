"
I represent the evidence collected for one method: one `AsArgumentEvidence` for each argument, in order.

## Examples

```
AsMethodRecord exampleRecord
```

## Design Rationale

- I identify the method by its class and selector and do not keep the compiled method, so I survive a change of its body.
- I remember the argument names the evidence was collected for. `isValidFor:` compares them with the current ones to tell whether the evidence still applies.

## Usage

`AsRegistry>>recordFor:` creates me, keeps me, and replaces me when the arguments of the method changed.
`AsArgumentRecorder` adds observations to my evidences while tests run.
"
Class {
	#name : 'AsMethodRecord',
	#superclass : 'Object',
	#instVars : [
		'methodClass',
		'selector',
		'argumentNames',
		'evidences'
	],
	#category : 'ArgSense-Core',
	#package : 'ArgSense-Core'
}

{ #category : 'examples' }
AsMethodRecord class >> exampleRecord [
	"The record of a method that received a class as argument."

	<example>
	^ self instanceCountOf inspect
]

{ #category : 'instances' }
AsMethodRecord class >> instanceCountOf [

	<sampleInstance>
	| record |
	record := self onMethod: AsArgumentEvidence >> #countOf:.
	record evidences first addClass: ByteString class.
	^ record
]

{ #category : 'instance creation' }
AsMethodRecord class >> onMethod: aCompiledMethod [

	^ self new
		  setMethod: aCompiledMethod;
		  yourself
]

{ #category : 'accessing' }
AsMethodRecord >> argumentNames [

	^ argumentNames
]

{ #category : 'accessing' }
AsMethodRecord >> evidences [

	^ evidences
]

{ #category : 'testing' }
AsMethodRecord >> isValidFor: aCompiledMethod [
	"Tell whether my evidence still applies to this version of the method: its body may have changed, but not its arguments"

	^ methodClass == aCompiledMethod methodClass and: [
		  selector = aCompiledMethod selector and: [ argumentNames asArray = aCompiledMethod argumentNames asArray ] ]
]

{ #category : 'accessing' }
AsMethodRecord >> methodClass [

	^ methodClass
]

{ #category : 'printing' }
AsMethodRecord >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: methodClass;
		nextPutAll: '>>';
		print: selector;
		nextPut: $)
]

{ #category : 'accessing' }
AsMethodRecord >> selector [

	^ selector
]

{ #category : 'initialization' }
AsMethodRecord >> setMethod: aCompiledMethod [

	methodClass := aCompiledMethod methodClass.
	selector := aCompiledMethod selector.
	argumentNames := aCompiledMethod argumentNames.
	evidences := argumentNames collect: [ :each | AsArgumentEvidence new ] as: Array
]
