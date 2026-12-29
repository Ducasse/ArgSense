"
I am the handler that records the classes of the arguments of one spied method, before each of its executions.
I add them to the evidences of an `AsMethodRecord` and never change what the method does.

## Examples

```
AsArgumentRecorder exampleRecording
```

## Design Rationale

- The hooks of `MpHandler` do not receive the spied method. There is therefore one of me per method, created with the record of that method.

## Usage

`AsRecorder>>install` creates me and gives me to an `MpMethodProxy`, which calls me until it is uninstalled.

## Implementation Notes

- I override the hooks for one to five arguments, and not only `beforeExecutionWithReceiver:arguments:`. `MpMethodProxy>>prototypeTrapMethod` looks at these hooks to choose its trap: without them it would take the slower one that also wraps the return.
- The class is read with a mirror, without sending a message to the argument, which can be a proxy.
"
Class {
	#name : 'AsArgumentRecorder',
	#superclass : 'MpHandler',
	#instVars : [
		'evidences'
	],
	#category : 'ArgSense-Recorder',
	#package : 'ArgSense-Recorder'
}

{ #category : 'examples' }
AsArgumentRecorder class >> exampleRecording [
	"A handler that was called once, with a string as argument."

	<example>
	^ self instanceForCountOf
		  beforeExecutionWithReceiver: nil with: 'a string';
		  inspect
]

{ #category : 'instances' }
AsArgumentRecorder class >> instanceForCountOf [

	<sampleInstance>
	^ self onRecord: AsMethodRecord instanceCountOf
]

{ #category : 'instance creation' }
AsArgumentRecorder class >> onRecord: aMethodRecord [

	^ self new
		  evidences: aMethodRecord evidences;
		  yourself
]

{ #category : 'evaluating' }
AsArgumentRecorder >> beforeExecutionWithReceiver: anObject arguments: anArrayOfObjects [

	anArrayOfObjects withIndexDo: [ :argument :index | self record: argument at: index ]
]

{ #category : 'evaluating' }
AsArgumentRecorder >> beforeExecutionWithReceiver: anObject with: arg1 [

	self record: arg1 at: 1
]

{ #category : 'evaluating' }
AsArgumentRecorder >> beforeExecutionWithReceiver: anObject with: arg1 with: arg2 [

	self record: arg1 at: 1.
	self record: arg2 at: 2
]

{ #category : 'evaluating' }
AsArgumentRecorder >> beforeExecutionWithReceiver: anObject with: arg1 with: arg2 with: arg3 [

	self record: arg1 at: 1.
	self record: arg2 at: 2.
	self record: arg3 at: 3
]

{ #category : 'evaluating' }
AsArgumentRecorder >> beforeExecutionWithReceiver: anObject with: arg1 with: arg2 with: arg3 with: arg4 [

	self record: arg1 at: 1.
	self record: arg2 at: 2.
	self record: arg3 at: 3.
	self record: arg4 at: 4
]

{ #category : 'evaluating' }
AsArgumentRecorder >> beforeExecutionWithReceiver: anObject with: arg1 with: arg2 with: arg3 with: arg4 with: arg5 [

	self record: arg1 at: 1.
	self record: arg2 at: 2.
	self record: arg3 at: 3.
	self record: arg4 at: 4.
	self record: arg5 at: 5
]

{ #category : 'accessing' }
AsArgumentRecorder >> evidences: aCollection [

	evidences := aCollection
]

{ #category : 'private' }
AsArgumentRecorder >> record: anObject at: anIndex [

	(evidences at: anIndex) addClass: (MirrorPrimitives classOf: anObject)
]
