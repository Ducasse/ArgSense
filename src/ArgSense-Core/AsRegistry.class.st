"
I keep the `AsMethodRecord` of every recorded method, found by class and selector.

## Examples

```
AsRegistry exampleRegistry
```

## Design Rationale

- I live only in the image. What I hold can be rebuilt by running the tests again, so nothing is written in the sources.
- `recordFor:` drops the evidence of a method whose arguments changed, and keeps it when only the body changed.

## Usage

`AsRegistry uniqueInstance` is the registry shared by the tools. `AsRecorder` uses it unless it is given another one.

1. `AsRecorder>>install` asks me the record of each method it spies with `recordFor:`.
2. The evidence is added directly to these records while tests run.
3. Clients read it with `recordOf:selector:ifAbsent:`, and forget it with `removeAll`.
"
Class {
	#name : 'AsRegistry',
	#superclass : 'Object',
	#instVars : [
		'records'
	],
	#classInstVars : [
		'uniqueInstance'
	],
	#category : 'ArgSense-Core',
	#package : 'ArgSense-Core'
}

{ #category : 'examples' }
AsRegistry class >> exampleRegistry [
	"A registry, separate from the shared one, that knows one method."

	<example>
	^ self instanceOneMethod inspect
]

{ #category : 'instances' }
AsRegistry class >> instanceOneMethod [

	<sampleInstance>
	| registry |
	registry := self new.
	(registry recordFor: AsArgumentEvidence >> #countOf:) evidences first addClass: ByteString class.
	^ registry
]

{ #category : 'accessing' }
AsRegistry class >> uniqueInstance [

	^ uniqueInstance ifNil: [ uniqueInstance := self new ]
]

{ #category : 'accessing' }
AsRegistry >> allRecords [

	^ records values flatCollect: [ :each | each values ]
]

{ #category : 'initialization' }
AsRegistry >> initialize [

	super initialize.
	records := IdentityDictionary new
]

{ #category : 'printing' }
AsRegistry >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: self allRecords size;
		nextPutAll: ' methods)'
]

{ #category : 'accessing' }
AsRegistry >> recordFor: aCompiledMethod [
	"Answer the record of this method. It is a new one, without evidence, when there was none or when the arguments of the method changed"

	| classRecords |
	classRecords := records at: aCompiledMethod methodClass ifAbsentPut: [ IdentityDictionary new ].
	classRecords at: aCompiledMethod selector ifPresent: [ :record | (record isValidFor: aCompiledMethod) ifTrue: [ ^ record ] ].
	^ classRecords at: aCompiledMethod selector put: (AsMethodRecord onMethod: aCompiledMethod)
]

{ #category : 'accessing' }
AsRegistry >> recordOf: aClass selector: aSelector ifAbsent: aBlock [

	^ (records at: aClass ifAbsent: [ ^ aBlock value ]) at: aSelector ifAbsent: aBlock
]

{ #category : 'removing' }
AsRegistry >> removeAll [

	records removeAll
]
