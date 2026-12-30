# ArgSense

ArgSense helps realign the names of method arguments with the objects they really receive, in [Pharo](https://pharo.org).

It spies the methods of a project while its tests run, and records the classes of every argument. An argument named `aString` that receives an `Array` then becomes visible.

**Status:** work in progress. ArgSense collects the evidence. It does not raise critiques or propose better names yet, so comparing names and classes is up to you.

## Install

ArgSense is developed in Pharo 15.

```smalltalk
Metacello new
	baseline: 'ArgSense';
	repository: 'github://Ducasse/ArgSense:master/src';
	load.
```

It loads [MethodProxies](https://github.com/pharo-contributions/MethodProxies), which provides the method spies.

## Record

Run the tests of a project while recording. Include its test packages: they provide the tests to run.

```smalltalk
recorder := AsRecorder forPackages: ({ 'Microdown'. 'Microdown-Tests' }
	collect: [ :each | PackageOrganizer default packageNamed: each ]).
recorder runTests.
```

`runTests` answers the usual test result. You can also record any other code:

```smalltalk
recorder recordDuring: [ Microdown parse: '# Hello *world*' ].
```

The spies are installed only during the recording. The original methods are put back afterwards, even when the code fails.

## Read the evidence

Look at one method. Its record has one evidence per argument, in order.

```smalltalk
(recorder registry
	recordOf: MicInlineBlockWithUrl class
	selector: #parse:stream:for:
	ifAbsent: [ nil ]) inspect.
```

| Message to an evidence | Answer |
|---|---|
| `classes` | the classes seen, without the one of `nil` |
| `mayBeNil` | whether `nil` was passed |
| `countOf: ByteString` | how many times this class was seen |
| `exampleTestFor: ByteString` | a test that passed an object of this class |

Find the arguments that received several classes. They are the first ones to compare with their names.

```smalltalk
(recorder registry allRecords select: [ :each |
	each evidences anySatisfy: [ :evidence | evidence classes size > 1 ] ]) inspect.
```

## Good to know

- The evidence accumulates over the recordings. `AsRegistry uniqueInstance removeAll` starts again from nothing.
- The evidence lives only in the image.
- An empty evidence means that the method was not executed, not that something is wrong.
- Methods without arguments, methods of test classes and methods of traits are not recorded.
- Do not compile methods in the recorded classes, or in their subclasses, during a recording: MethodProxies does not support it in Pharo 15.
- If an interrupted recording leaves spies behind, `AsRecorder uninstallActiveRecorder` removes them.

The comment of the class `AsRecorder` gives more details and runnable examples.

## License

ArgSense is distributed under the [MIT license](LICENSE).
