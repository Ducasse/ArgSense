"
I describe how Metacello loads ArgSense, a tool that compares the names of method arguments with the objects they receive.

## Design Rationale

- Only `ArgSense-Recorder` depends on MethodProxies. The group `Core` therefore loads without any external project.
- MethodProxies is pinned to a commit: its last tag, `v.2.0`, is older than the changes made for Pharo 15.

## Usage

Metacello creates and uses my instances. The groups are `Core`, `Recorder`, `Tests` and `default`, which loads everything.
"
Class {
	#name : 'BaselineOfArgSense',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfArgSense',
	#package : 'BaselineOfArgSense'
}

{ #category : 'baselines' }
BaselineOfArgSense >> baseline: spec [

	<baseline>
	spec for: #common do: [
		self methodProxies: spec.
		spec
			package: 'ArgSense-Core';
			package: 'ArgSense-Recorder' with: [ spec requires: #( 'ArgSense-Core' 'MethodProxies' ) ];
			package: 'ArgSense-Tests' with: [ spec requires: #( 'ArgSense-Recorder' ) ].
		spec
			group: 'Core' with: #( 'ArgSense-Core' );
			group: 'Recorder' with: #( 'ArgSense-Recorder' );
			group: 'Tests' with: #( 'ArgSense-Tests' );
			group: 'default' with: #( 'Core' 'Recorder' 'Tests' ) ]
]

{ #category : 'baselines' }
BaselineOfArgSense >> methodProxies: spec [

	spec baseline: 'MethodProxies' with: [
		spec
			repository: 'github://pharo-contributions/MethodProxies:b598d5ebd1617fb196d6b1edc6a190fde5c2bb95/src';
			loads: #( 'Core' ) ]
]
