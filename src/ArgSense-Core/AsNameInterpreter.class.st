"
I interpret argument names: I tell which class a name such as `aTokenStream` suggests, and answer an `AsNameHint`.

## Examples

```
AsNameInterpreter exampleInterpret
```

## Design Rationale

Only names starting with `a`, `an` or `another` suggest a type. I try these rules in order, and the first one that finds a class wins:

- `#convention`: a usual Pharo name. `aBlock` is a `BlockClosure`.
- `#projectClass`: a class of the project without its prefix. In Microdown, `aCodeBlock` is a `MicCodeBlock`.
- `#projectClassStart`: the first words of such a class, when it ends with the most common last word of the project. `aHeader` is a `MicHeaderBlock`, because `Block` is the usual ending in Microdown.
- `#className`: the full name of a class of the image. `aString` is a `String`.
- `#ending`: the longest ending that is a convention, a class of the project without its prefix, or the full name of a class. `aTokenStream` is a `Stream`.

Two rules give no type:

- `#alternatives`: the name contains the word `Or`, as `aStringOrText`.
- `#role`: anything else, as `index` or `anObject`.

The project classes come before the other classes: in Microdown, `aLink` is a `MicLinkBlock`, not the `Link` of Pharo. They also come before the endings, otherwise `aCodeBlock` would be a `BlockClosure`. For the same reason, endings are ignored when the name contains the prefix of the project, as `aMicCenterBlock`.

People leave out the ending that most classes of a project share, not the word that tells what the class is. In Bloc, `anObject` is therefore not a `BlObjectPool`, nor `aNumber` a `BlNumberTransition`.

When several unrelated classes match, I choose none.

## Usage

Create me with `forPackages:`, giving the packages of the project, then send `interpret:` as often as needed. I read the project classes only once: create a new interpreter when classes are added or renamed.

## Invariants and Assumptions

- A prefix is the first word of at least two class names of the project. It is deduced, not declared.
- The common ending is deduced too. When two endings are equally frequent, there is none, and `#projectClassStart` finds nothing.
- Test classes of the project are ignored.
"
Class {
	#name : 'AsNameInterpreter',
	#superclass : 'Object',
	#instVars : [
		'environment',
		'projectNouns',
		'projectPrefixes',
		'commonEnding'
	],
	#category : 'ArgSense-Core',
	#package : 'ArgSense-Core'
}

{ #category : 'accessing' }
AsNameInterpreter class >> conventions [
	"Usual names of Pharo arguments that are not the name of their class"

	^ Dictionary newFrom: {
		  ('Block' -> BlockClosure).
		  ('Selector' -> Symbol) }
]

{ #category : 'examples' }
AsNameInterpreter class >> exampleInterpret [
	"The hints given by several argument names, one for each rule."

	<example>
	| interpreter |
	interpreter := self instanceArgSense.
	^ (#( 'aBlock' 'aString' 'aRegistry' 'anArgument' 'aSortBlock' 'aStringOrText' 'index' ) collect: [ :each |
		   interpreter interpret: each ]) inspect
]

{ #category : 'instance creation' }
AsNameInterpreter class >> forPackages: aCollection [
	"Aliases such as aHeader for MicHeaderBlock are looked for in the classes of these packages"

	^ self new
		  projectClasses: (aCollection flatCollect: [ :each | each definedClasses asArray ]);
		  yourself
]

{ #category : 'instances' }
AsNameInterpreter class >> instanceArgSense [

	<sampleInstance>
	^ self forPackages: { self package }
]

{ #category : 'private - rules' }
AsNameInterpreter >> classNamed: words [
	"Answer the class with exactly this name, or nil. Object is ignored, because anObject says nothing about the argument"

	| found |
	found := environment at: ('' join: words) asSymbol ifAbsent: [ ^ nil ].
	found isClass ifFalse: [ ^ nil ].
	({
		 Object.
		 ProtoObject } includes: found) ifTrue: [ ^ nil ].
	^ found
]

{ #category : 'private - rules' }
AsNameInterpreter >> conventionFor: words [

	^ self class conventions at: ('' join: words) ifAbsent: [ nil ]
]

{ #category : 'initialization' }
AsNameInterpreter >> environment: anEnvironment [
	"Look up the class names in this environment instead of mine"

	environment := anEnvironment
]

{ #category : 'private' }
AsNameInterpreter >> hintNamed: aString type: aClass rule: aSymbol [

	^ AsNameHint name: aString type: aClass rule: aSymbol
]

{ #category : 'initialization' }
AsNameInterpreter >> initialize [

	super initialize.
	environment := self class environment.
	projectNouns := Dictionary new.
	projectPrefixes := Set new
]

{ #category : 'interpreting' }
AsNameInterpreter >> interpret: aString [
	"Answer an AsNameHint telling which type this argument name suggests, and why"

	| words |
	words := self wordsOf: aString.
	(words includes: 'Or') ifTrue: [ ^ self hintNamed: aString type: nil rule: #alternatives ].
	(self startsWithArticle: words) ifFalse: [ ^ self hintNamed: aString type: nil rule: #role ].
	^ self interpretNoun: (self withoutFinalDigits: words allButFirst) of: aString
]

{ #category : 'private' }
AsNameInterpreter >> interpretNoun: words of: aString [
	"The first rule that finds a class wins. The class comment explains the order"

	(self conventionFor: words) ifNotNil: [ :type | ^ self hintNamed: aString type: type rule: #convention ].
	(self projectClassNamed: words) ifNotNil: [ :type | ^ self hintNamed: aString type: type rule: #projectClass ].
	(self projectClassStartingWith: words) ifNotNil: [ :type | ^ self hintNamed: aString type: type rule: #projectClassStart ].
	(self classNamed: words) ifNotNil: [ :type | ^ self hintNamed: aString type: type rule: #className ].
	(self typeOfLongestEndingOf: words) ifNotNil: [ :type | ^ self hintNamed: aString type: type rule: #ending ].
	^ self hintNamed: aString type: nil rule: #role
]

{ #category : 'private - words' }
AsNameInterpreter >> isWordStart: index in: aString [

	(aString at: index) isUppercase ifFalse: [ ^ false ].
	(aString at: index - 1) isUppercase ifFalse: [ ^ true ].
	^ index < aString size and: [ (aString at: index + 1) isLowercase ]
]

{ #category : 'initialization' }
AsNameInterpreter >> mostFrequentOf: aCollection [
	"Answer nil when several elements are equally frequent"

	| bag highest candidates |
	bag := aCollection asBag.
	highest := bag asSet inject: 0 into: [ :max :each | max max: (bag occurrencesOf: each) ].
	candidates := bag asSet select: [ :each | (bag occurrencesOf: each) = highest ].
	candidates size = 1 ifFalse: [ ^ nil ].
	^ candidates anyOne
]

{ #category : 'private - rules' }
AsNameInterpreter >> projectClassNamed: words [

	^ self rootOf: (projectNouns keys select: [ :each | (projectNouns at: each) = words ])
]

{ #category : 'private - rules' }
AsNameInterpreter >> projectClassStartingWith: words [
	"aHeader finds MicHeaderBlock, because Block is the usual ending in Microdown. anObject does not find BlObjectPool: Pool says what the class is, so nobody would leave it out"

	| root |
	root := self rootOf: (projectNouns keys select: [ :each | (projectNouns at: each) beginsWith: words ]).
	root ifNil: [ ^ nil ].
	(projectNouns at: root) last = commonEnding ifFalse: [ ^ nil ].
	^ root
]

{ #category : 'initialization' }
AsNameInterpreter >> projectClasses: aCollection [
	"Remember the words of each class name, without the prefix of the project. A first word is a prefix when several classes share it. Test classes are ignored: arguments are not named after them"

	| wordsOfClasses firstWords |
	wordsOfClasses := Dictionary new.
	aCollection
		reject: [ :each | each includesBehavior: TestCase ]
		thenDo: [ :each | wordsOfClasses at: each put: (self wordsOf: each name) ].
	firstWords := (wordsOfClasses values collect: [ :each | each first ]) asBag.
	projectPrefixes := firstWords asSet select: [ :each | (firstWords occurrencesOf: each) > 1 ].
	projectNouns := wordsOfClasses collect: [ :words |
		                (words size > 1 and: [ self startsWithPrefix: words ])
			                ifTrue: [ words allButFirst ]
			                ifFalse: [ words ] ].
	commonEnding := self mostFrequentOf: (projectNouns values collect: [ :each | each last ])
]

{ #category : 'private - rules' }
AsNameInterpreter >> rootOf: classes [
	"Answer the class that all the others inherit from, or nil: with unrelated candidates we cannot choose"

	^ classes detect: [ :candidate | classes allSatisfy: [ :each | each includesBehavior: candidate ] ] ifNone: [ nil ]
]

{ #category : 'private - words' }
AsNameInterpreter >> startsWithArticle: words [

	^ words size > 1 and: [ #( 'a' 'an' 'another' ) includes: words first ]
]

{ #category : 'private - words' }
AsNameInterpreter >> startsWithPrefix: words [

	^ projectPrefixes includes: words first
]

{ #category : 'private - rules' }
AsNameInterpreter >> typeOfLongestEndingOf: words [
	"A name with the prefix of the project, as aMicCenterBlock, announces a class of the project: its ending would mislead us"

	(self startsWithPrefix: words) ifTrue: [ ^ nil ].
	2 to: words size do: [ :start |
		| ending |
		ending := words copyFrom: start to: words size.
		(self conventionFor: ending) ifNotNil: [ :type | ^ type ].
		(self projectClassNamed: ending) ifNotNil: [ :type | ^ type ].
		(self classNamed: ending) ifNotNil: [ :type | ^ type ] ].
	^ nil
]

{ #category : 'private - words' }
AsNameInterpreter >> withoutFinalDigits: words [
	"aString2 is one more string"

	| last |
	last := words last trimRight: [ :each | each isDigit ].
	^ last isEmpty
		  ifTrue: [ words ]
		  ifFalse: [ words allButLast copyWith: last ]
]

{ #category : 'private - words' }
AsNameInterpreter >> wordsOf: aString [
	"Split at the uppercase letters and keep acronyms whole: anHTMLTag gives an, HTML and Tag. String>>#splitCamelCase answers HTMLTag as one word"

	| words start |
	words := OrderedCollection new.
	start := 1.
	2 to: aString size do: [ :index |
		(self isWordStart: index in: aString) ifTrue: [
			words add: (aString copyFrom: start to: index - 1) asString.
			start := index ] ].
	words add: (aString copyFrom: start to: aString size) asString.
	^ words asArray
]
