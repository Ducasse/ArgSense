"
I represent what an argument name suggests about the type of the argument: a class or nothing, and the rule that decided it.

## Examples

```
AsNameHint exampleBlock
```

## Design Rationale

- I keep the rule because the rules are not equally reliable: a client can trust `#className` more than `#ending`.
- A name that suggests no type still gets a hint, so clients never test for nil. `hasType` tells the difference.

## Usage

`AsNameInterpreter>>interpret:` creates me and documents the rules. I do not change afterwards.
"
Class {
	#name : 'AsNameHint',
	#superclass : 'Object',
	#instVars : [
		'name',
		'type',
		'rule'
	],
	#category : 'ArgSense-Core',
	#package : 'ArgSense-Core'
}

{ #category : 'examples' }
AsNameHint class >> exampleBlock [
	"The hint given by the name aBlock."

	<example>
	^ self instanceBlock inspect
]

{ #category : 'instances' }
AsNameHint class >> instanceBlock [

	<sampleInstance>
	^ self name: 'aBlock' type: BlockClosure rule: #convention
]

{ #category : 'instance creation' }
AsNameHint class >> name: aString type: aClass rule: aSymbol [

	^ self new
		  setName: aString type: aClass rule: aSymbol;
		  yourself
]

{ #category : 'testing' }
AsNameHint >> hasAlternatives [
	"Tell whether the name announces several types, as aStringOrText does"

	^ rule = #alternatives
]

{ #category : 'testing' }
AsNameHint >> hasType [

	^ type isNotNil
]

{ #category : 'accessing' }
AsNameHint >> name [

	^ name
]

{ #category : 'printing' }
AsNameHint >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: name;
		nextPutAll: ' -> ';
		print: type;
		space;
		nextPutAll: rule;
		nextPut: $)
]

{ #category : 'accessing' }
AsNameHint >> rule [
	"The symbol of the rule that explains the hint. AsNameInterpreter documents them"

	^ rule
]

{ #category : 'initialization' }
AsNameHint >> setName: aString type: aClass rule: aSymbol [

	name := aString.
	type := aClass.
	rule := aSymbol
]

{ #category : 'accessing' }
AsNameHint >> type [
	"The class suggested by the name, or nil when it suggests none"

	^ type
]
