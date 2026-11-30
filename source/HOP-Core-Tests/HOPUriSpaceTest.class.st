Class {
	#name : 'HOPUriSpaceTest',
	#superclass : 'TestCase',
	#instVars : [
		'uriSpace'
	],
	#category : 'HOP-Core-Tests-Tests',
	#package : 'HOP-Core-Tests',
	#tag : 'Tests'
}

{ #category : 'instance creation' }
HOPUriSpaceTest >> newRouteMatcher [
	^ HOPRouteMatcher new 
		uriSpace: self uriSpace;
		yourself 
]

{ #category : 'tests' }
HOPUriSpaceTest >> testBuildKnowsTheWayBackToItsOperations [
	"a subclass only grows the tree; build itself registers what hangs in it"
	| space items |
	space := HOPTestUriSpaceOperations new build.
	items := space / #api / #items.
	self 
		assert: (space segmentForResourceRoot: items nearestResourceNode andOperation: HOPTestOperationMapping)
		identicalTo: items
]

{ #category : 'tests' }
HOPUriSpaceTest >> testBuildUriSpace [ 
	self 
		shouldnt: [self uriSpace ]
		raise: Error
]

{ #category : 'tests' }
HOPUriSpaceTest >> testComposeUriSpace [ 
	| toMerge |
	uriSpace := self uriSpace.
	toMerge := (#api asHOPSegment /+ (HOPVariableSegment named:  #firstVariable) /+ #items /+ #foobar) asHOPUriSpace.
	uriSpace mergeNode: toMerge.
	self assert: ((uriSpace / #api / #firstVariable / #items) includesNodeNamed: #foobar)
	
]

{ #category : 'tests' }
HOPUriSpaceTest >> testRegisterSegmentAllowsDistinctOperationRegistrations [
    | space segment |
    space := HOPUriSpace new.
    segment := #testOp asHOPSegment
        atMethod: #get put: HOPTestOperationMapping;
        atMethod: #delete put: HOPTestOperationMapping new;
        yourself.
    space /+ segment.
    self shouldnt: [ space buildOperationSegments ] raise: Error
]

{ #category : 'tests' }
HOPUriSpaceTest >> testRegisterSegmentForAnOperationMapping [
	"an entry is registered by the operation it answers to hopOperation; an entry without
	one is left out"
	| space segment |
	space := HOPUriSpace new.
	segment := #testOp asHOPSegment
		atMethod: #get put: (HOPOperationMapping operation: HOPTestCall);
		atMethod: #post put: HOPTestMapping new;
		yourself.
	space /+ segment.
	space buildOperationSegments.
	self 
		assert: (space segmentForResourceRoot: segment nearestResourceNode andOperation: HOPTestCall)
		identicalTo: segment.
	self 
		should: [ space segmentForResourceRoot: segment nearestResourceNode andOperation: HOPTestMapping ]
		raise: KeyNotFound
]

{ #category : 'tests' }
HOPUriSpaceTest >> testRegisterSegmentSignalsOnDuplicateOperationRegistration [
    "registerSegment:forResourceRoot:andOperation: used to silently overwrite a collision in
    operations (last-registered node wins, order-dependent) - it should signal instead,
    analogous to the existing behaviorSegments collision check in buildInstanceMap."
    | space segment |
    space := HOPUriSpace new.
    segment := #testOp asHOPSegment
        atMethod: #get put: HOPTestOperationMapping;
        atMethod: #post put: HOPTestOperationMapping;
        yourself.
    space /+ segment.
    self should: [ space buildOperationSegments ] raise: Error
]

{ #category : 'tests' }
HOPUriSpaceTest >> testSegmentAndMethodForResourceAndOperationAnswersTheSegmentAndTheHttpMethod [
	| space answer |
	space := self uriSpaceWithObjects.
	answer := space
		segmentAndMethodForResource: HOPUriBuildObject new
		andOperation: HOPTestOperationMapping.
	self assert: answer first identicalTo: (space / #api / #objects / #objectId / #entries).
	self assert: answer second equals: #post
]

{ #category : 'tests' }
HOPUriSpaceTest >> testSegmentAndMethodForResourceAndOperationSignalsKeyNotFoundForAnOperationThatIsNotThere [
	"the key is the segment of the resource together with the operation"
	| space key |
	space := self uriSpaceWithObjects.
	key := [
		space
			segmentAndMethodForResource: HOPUriBuildObject new
			andOperation: HOPTestMapping.
		nil ]
			on: KeyNotFound
			do: [ :error | error key ].
	self assert: key size equals: 2.
	self assert: key first identicalTo: (space segmentForResource: HOPUriBuildObject new).
	self assert: key second identicalTo: HOPTestMapping
]

{ #category : 'tests' }
HOPUriSpaceTest >> testSegmentsForResourceTypeAnswersTheSegmentsAClassIsCanonicalAt [
	| space segments |
	space := self uriSpaceWithObjects.
	segments := space segmentsForResourceType: HOPUriBuildObject.
	self assert: segments size equals: 1.
	self assert: segments first identicalTo: (space / #api / #objects / #objectId)
]

{ #category : 'tests' }
HOPUriSpaceTest >> testSegmentsForResourceTypeSignalsKeyNotFoundForAClassThatIsNotThere [
	| space key |
	space := self uriSpaceWithObjects.
	key := [
		space segmentsForResourceType: HOPUriBuildItem.
		nil ]
			on: KeyNotFound
			do: [ :error | error key ].
	self assert: key identicalTo: HOPUriBuildItem
]

{ #category : 'tests' }
HOPUriSpaceTest >> testVariableAtSignalsKeyNotFoundForANameThatIsNotThere [
	| match key |
	match := self newRouteMatcher matchUri: '/api/first123/items/4321' asZnUrl.
	key := [
		match variableAt: #notThere.
		nil ]
			on: KeyNotFound
			do: [ :error | error key ].
	self assert: key equals: #notThere
]

{ #category : 'tests' }
HOPUriSpaceTest >> testVariableSegment [
	| matcher value uri match |
	matcher := self newRouteMatcher.
	uri := '/api/first123/items/4321' asZnUrl.
	match := matcher matchUri: uri.
	value := match variableAt: #firstVariable.
	self assert: value equals: 'first123'.
	value := match variableAt: #secondVariable.
	self assert: value equals: '4321'
]

{ #category : 'tests' }
HOPUriSpaceTest >> uriSpace [
	^ uriSpace ifNil: [
		uriSpace := HOPTestUriSpace new build ]
]

{ #category : 'tests' }
HOPUriSpaceTest >> uriSpaceWithObjects [
	"objects have their canonical place at /api/objects/{objectId}, an operation hangs below"
	| api space |
	api := #api asHOPSegment.
	space := (HOPUriSpace /+ api) root.
	api /+ #objects
		/+ (HOPVariableSegment new
			name: #objectId;
			segmentNameSelector: #id;
			resolveClass: HOPUriBuildObject;
			beCanonical;
			yourself)
			/+ #entries @@ (#POST -> HOPTestOperationMapping).
	space
		buildInstanceMap;
		buildOperationSegments.
	^ space
]
