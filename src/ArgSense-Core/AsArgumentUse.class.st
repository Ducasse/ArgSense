"
I represent the use that a method makes of one of its arguments: the messages it sends to it.

## Examples

```
AsArgumentUse exampleMessages
```

## Design Rationale

- I look only at the messages sent directly to the argument, also inside blocks. I do not follow the argument when it is stored in another variable or passed to another method.
- `messagesNotUnderstoodBy:` should receive the classes that were really observed, not their common type. An argument may receive several classes that all understand a message that their common superclass does not define.
- A message that is not understood is a possible mismatch, not a certain one: the method may test the argument before it sends the message.

## Usage

Create me with `onMethod:index:`, then ask for `messages` or `messagesNotUnderstoodBy:`.
"
Class {
	#name : 'AsArgumentUse',
	#superclass : 'Object',
	#instVars : [
		'method',
		'argumentIndex'
	],
	#category : 'ArgSense-Core',
	#package : 'ArgSense-Core'
}

{ #category : 'examples' }
AsArgumentUse class >> exampleMessages [
	"The messages that a method sends to its argument, then the ones that a string would not understand."

	<example>
	| use |
	use := self instanceAddClass.
	^ {
		  use messages.
		  (use messagesNotUnderstoodBy: ByteString) } inspect
]

{ #category : 'instances' }
AsArgumentUse class >> instanceAddClass [

	<sampleInstance>
	^ self onMethod: AsRegistry >> #recordFor: index: 1
]

{ #category : 'instance creation' }
AsArgumentUse class >> onMethod: aCompiledMethod index: anInteger [

	^ self new
		  setMethod: aCompiledMethod index: anInteger;
		  yourself
]

{ #category : 'private' }
AsArgumentUse >> acceptsAnyMessage: aClass [

	^ (aClass lookupSelector: #doesNotUnderstand:) methodClass ~~ Object
]

{ #category : 'private' }
AsArgumentUse >> is: aNode aUseOf: anArgumentVariable [
	"Inside a block, the compiler may replace the argument by a copy, whose originalVar is the argument"

	^ aNode isVariable and: [ aNode variable isLocalVariable and: [ aNode variable originalVar == anArgumentVariable ] ]
]

{ #category : 'accessing' }
AsArgumentUse >> messages [
	"The selectors that the method sends directly to its argument. What it does with the argument through other variables or methods is unknown"

	| ast argument |
	ast := method ast.
	argument := (ast arguments at: argumentIndex) variable.
	^ (ast allChildren select: [ :each | each isMessage and: [ self is: each receiver aUseOf: argument ] ])
		  collect: [ :each | each selector ]
		  as: Set
]

{ #category : 'accessing' }
AsArgumentUse >> messagesNotUnderstoodBy: aClass [
	"A class with its own doesNotUnderstand: accepts any message"

	(self acceptsAnyMessage: aClass) ifTrue: [ ^ Set new ].
	^ self messages reject: [ :each | aClass canUnderstand: each ]
]

{ #category : 'printing' }
AsArgumentUse >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: method;
		space;
		nextPutAll: (method argumentNames at: argumentIndex);
		nextPut: $)
]

{ #category : 'initialization' }
AsArgumentUse >> setMethod: aCompiledMethod index: anInteger [

	method := aCompiledMethod.
	argumentIndex := anInteger
]
