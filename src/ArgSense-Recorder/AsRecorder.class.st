"
I record the classes of the arguments that a set of methods receives while some code runs, usually the tests of a project.
I spy the methods with `MpMethodProxy` and put the evidence in an `AsRegistry`.

## Examples

```
AsRecorder exampleRecordDuring
```

## Design Rationale

- Spies replace methods in their method dictionary. I therefore install them only while the code runs, and `recordDuring:` uninstalls them even when that code fails or is interrupted: browsing and committing then see the original methods.
- Methods without arguments, methods of test classes and methods of traits are not spied. Tests still count as callers.
- Only one recorder can be active at a time, since `MpMethodProxy` turns the instrumentation on and off globally. `install` signals an error when another one is active.

## Usage

1. Create me with `forPackages:` or `onMethods:`, and optionally give me a `registry:`.
2. `runTests` runs the test classes of the packages while recording, and answers the `TestResult`. `recordDuring:` records any other code.
3. Read the evidence in the registry.

I can be used several times: the evidence accumulates. Methods recompiled in between are spied in their current version, but methods added after my creation are not.
If spies are ever left behind, `AsRecorder uninstallActiveRecorder` removes them.

## Implementation Notes

- Installing or uninstalling any `MpMethodProxy` turns off the instrumentation of all of them. It is turned on once all my spies are in place.
- When a spied method is recompiled during the recording, `MpMethodProxy>>uninstall` does nothing and leaves the old method under its hidden selector. `removeHiddenMethodOf:` removes it, and the new method stays.
"
Class {
	#name : 'AsRecorder',
	#superclass : 'Object',
	#instVars : [
		'methods',
		'testClasses',
		'registry',
		'proxies'
	],
	#classInstVars : [
		'activeRecorder'
	],
	#category : 'ArgSense-Recorder',
	#package : 'ArgSense-Recorder'
}

{ #category : 'accessing' }
AsRecorder class >> activeRecorder [

	^ activeRecorder
]

{ #category : 'accessing' }
AsRecorder class >> activeRecorder: aRecorder [

	activeRecorder := aRecorder
]

{ #category : 'examples' }
AsRecorder class >> exampleRecordDuring [
	"The registry filled by a recorder that spied one method while it was executed once."

	<example>
	| recorder |
	recorder := self instanceForCountOf.
	recorder recordDuring: [ AsArgumentEvidence instanceStringOrNil countOf: ByteString ].
	^ recorder registry inspect
]

{ #category : 'instance creation' }
AsRecorder class >> forPackages: aCollection [
	"Spy the methods of these packages, and run their test classes"

	^ (self onMethods: (aCollection flatCollect: [ :each | each methods ]))
		  testClasses:
			  (aCollection flatCollect: [ :each | each definedClasses select: [ :class | class isTestCase and: [ class isAbstract not ] ] ]);
		  yourself
]

{ #category : 'instances' }
AsRecorder class >> instanceForCountOf [

	<sampleInstance>
	^ (self onMethods: { (AsArgumentEvidence >> #countOf:) })
		  registry: AsRegistry new;
		  yourself
]

{ #category : 'instance creation' }
AsRecorder class >> onMethods: aCollection [

	^ self new
		  methods: aCollection;
		  yourself
]

{ #category : 'uninstalling' }
AsRecorder class >> uninstallActiveRecorder [
	"Remove the spies that an interrupted recording left behind"

	activeRecorder ifNotNil: [ :recorder | recorder uninstall ]
]

{ #category : 'testing' }
AsRecorder >> canSpy: aCompiledMethod [

	| class |
	class := aCompiledMethod methodClass.
	^ aCompiledMethod numArgs > 0 and: [
		  class instanceSide isTestCase not and: [
			  class instanceSide isTrait not and: [ (aCompiledMethod hasPragmaNamed: #noInstrumentation) not ] ] ]
]

{ #category : 'private' }
AsRecorder >> currentMethods [
	"Answer the current version of my methods, without the ones removed since I was created"

	^ methods
		  select: [ :each | each methodClass includesLocalSelector: each selector ]
		  thenCollect: [ :each | each methodClass >> each selector ]
]

{ #category : 'initialization' }
AsRecorder >> initialize [

	super initialize.
	methods := #(  ).
	testClasses := #(  ).
	proxies := OrderedCollection new
]

{ #category : 'installing' }
AsRecorder >> install [

	self class activeRecorder ifNotNil: [
		self error: 'Another recorder is active. Remove its spies with: AsRecorder uninstallActiveRecorder' ].
	self class activeRecorder: self.
	self currentMethods do: [ :each | self spy: each ].
	MpMethodProxy enableInstrumentation
]

{ #category : 'accessing' }
AsRecorder >> methods [

	^ methods
]

{ #category : 'accessing' }
AsRecorder >> methods: aCollection [
	"Keep only the methods that can be spied"

	methods := aCollection select: [ :each | self canSpy: each ]
]

{ #category : 'recording' }
AsRecorder >> recordDuring: aBlock [
	"Answer the value of the block. The spies are removed even when it fails"

	^ [
		  self install.
		  aBlock value ] ensure: [ self uninstall ]
]

{ #category : 'accessing' }
AsRecorder >> registry [

	^ registry ifNil: [ registry := AsRegistry uniqueInstance ]
]

{ #category : 'accessing' }
AsRecorder >> registry: aRegistry [

	registry := aRegistry
]

{ #category : 'private' }
AsRecorder >> removeHiddenMethodOf: aProxy [
	"The spied method was recompiled or removed while recording: only its old version, under a hidden selector, has to go"

	| methodDictionary |
	methodDictionary := aProxy methodClass methodDict.
	(methodDictionary keys select: [ :each | each ~~ aProxy selector and: [ (methodDictionary at: each) == aProxy proxifiedMethod ] ])
		do: [ :each | methodDictionary removeKey: each ]
]

{ #category : 'private' }
AsRecorder >> removeProxy: aProxy [
	"MpMethodProxy>>isInstalled fails when the method was removed, hence the first condition"

	((aProxy methodClass includesLocalSelector: aProxy selector) and: [ aProxy isInstalled ])
		ifTrue: [ aProxy uninstall ]
		ifFalse: [ self removeHiddenMethodOf: aProxy ].
	proxies remove: aProxy
]

{ #category : 'recording' }
AsRecorder >> runTests [
	"Run all the test classes while recording, and answer the test result"

	| suite |
	suite := TestSuite named: 'ArgSense recording'.
	testClasses do: [ :each | suite addTests: each buildSuite tests ].
	^ self recordDuring: [ suite run ]
]

{ #category : 'private' }
AsRecorder >> spy: aCompiledMethod [

	| proxy |
	proxy := MpMethodProxy
		         onMethod: aCompiledMethod
		         handler: (AsArgumentRecorder onRecord: (self registry recordFor: aCompiledMethod)).
	proxies add: proxy.
	proxy install
]

{ #category : 'accessing' }
AsRecorder >> testClasses [

	^ testClasses
]

{ #category : 'accessing' }
AsRecorder >> testClasses: aCollection [

	testClasses := aCollection
]

{ #category : 'installing' }
AsRecorder >> uninstall [

	[ proxies isEmpty ] whileFalse: [ self removeProxy: proxies last ].
	self class activeRecorder == self ifTrue: [ self class activeRecorder: nil ]
]
