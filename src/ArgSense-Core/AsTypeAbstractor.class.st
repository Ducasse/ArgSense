"
I turn the classes that an argument received into one type: the class whose name describes them all. I also tell whether a class is compatible with a type.

## Examples

```
AsTypeAbstractor exampleTypes
```

## Design Rationale

- Some classes are chosen by the virtual machine or the compiler, as `ByteString`, `SmallInteger` or `FullBlockClosure`. I answer the class that developers name: `String`, `Integer`, `BlockClosure`.
- When an argument receives classes, as `String` itself, the type is `Class`.
- Several classes give their closest common superclass. When it is `Object`, I answer nil, because `Object` says nothing about the argument.
- Inheritance is not enough: `OrderedDictionary` and `SmallDictionary` replace a `Dictionary` without inheriting from it, and the character streams of Zinc do not inherit from `Stream`. `typeParentNames` declares these relations.

## Usage

Send `typeOf:` with an `AsArgumentEvidence`, or `typeOfClasses:` with classes. `evidence:agreesWith:` compares an evidence with the type suggested by a name, given by `AsNameInterpreter`.
I have no state, so I can be used as often as needed.

## Implementation Notes

- Classes are declared by name, so that my package does not depend on the packages that define them.
"
Class {
	#name : 'AsTypeAbstractor',
	#superclass : 'Object',
	#category : 'ArgSense-Core',
	#package : 'ArgSense-Core'
}

{ #category : 'examples' }
AsTypeAbstractor class >> exampleTypes [
	"The types abstracted from several groups of classes. The last group has no useful type."

	<example>
	| abstractor |
	abstractor := self new.
	^ ({
		   {
			   ByteString.
			   WideString }.
		   {
			   1 class.
			   1.5 class }.
		   { String class }.
		   {
			   Dictionary.
			   OrderedDictionary }.
		   {
			   ByteString.
			   1 class } } collect: [ :each | each -> (abstractor typeOfClasses: each) ]) inspect
]

{ #category : 'accessing' }
AsTypeAbstractor class >> implementationClassNames [
	"Classes chosen by the virtual machine or the compiler, not by the developer: their superclass is the type to show"

	^ #( ByteString WideString ByteSymbol WideSymbol SmallInteger LargeInteger LargePositiveInteger LargeNegativeInteger
	     SmallFloat64 BoxedFloat64 True False FullBlockClosure CleanBlockClosure ConstantBlockClosure ConstantBlockClosure1Arg
	     ConstantBlockClosure2Arg ConstantBlockClosure3Arg )
]

{ #category : 'accessing' }
AsTypeAbstractor class >> typeParentNames [
	"Classes used in place of another one that they do not inherit from"

	^ Dictionary newFrom: {
		  (#OrderedDictionary -> #Dictionary).
		  (#SmallDictionary -> #Dictionary).
		  (#ZnEncodedStream -> #Stream) }
]

{ #category : 'testing' }
AsTypeAbstractor >> evidence: anArgumentEvidence agreesWith: aType [

	^ anArgumentEvidence classes allSatisfy: [ :each | self is: each compatibleWith: aType ]
]

{ #category : 'testing' }
AsTypeAbstractor >> is: aClass compatibleWith: aType [
	"Tell whether the instances of aClass can be called by the name of aType"

	^ (aClass includesBehavior: aType) or: [ (self typesOf: aClass) includes: aType ]
]

{ #category : 'abstracting' }
AsTypeAbstractor >> typeOf: anArgumentEvidence [

	^ self typeOfClasses: anArgumentEvidence classes
]

{ #category : 'abstracting' }
AsTypeAbstractor >> typeOfClasses: aCollection [
	"Answer the most precise type that covers all these classes, or nil when it would say nothing"

	| common |
	aCollection ifEmpty: [ ^ nil ].
	common := aCollection inject: (self typesOf: aCollection anyOne) into: [ :types :each |
		          | others |
		          others := self typesOf: each.
		          types select: [ :type | others includes: type ] ].
	^ common ifEmpty: [ nil ] ifNotEmpty: [ common first ]
]

{ #category : 'private' }
AsTypeAbstractor >> typeParentOf: aClass [

	| parentName |
	parentName := self class typeParentNames at: aClass name ifAbsent: [ ^ aClass superclass ].
	^ self class environment at: parentName
]

{ #category : 'private' }
AsTypeAbstractor >> typesOf: aClass [
	"Answer the types of the instances of aClass, from the most to the least precise. Object is left out, because it says nothing"

	| types current |
	types := OrderedCollection new.
	current := aClass isMeta
		           ifTrue: [ Class ]
		           ifFalse: [ aClass ].
	[ current isNil or: [ current == Object or: [ current == ProtoObject ] ] ] whileFalse: [
		(self class implementationClassNames includes: current name) ifFalse: [ types add: current ].
		current := self typeParentOf: current ].
	^ types
]
