Class {
	#name : 'HOPSnapshotRouteHandlerTest',
	#superclass : 'TestCase',
	#instVars : [
		'uriSpace',
		'directory'
	],
	#category : 'HOP-Core-Tests-Tests',
	#package : 'HOP-Core-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
HOPSnapshotRouteHandlerTest >> setUp [
	| ok |
	super setUp.
	directory := (FileLocator temp / ('hop-snapshot-', UUID new asString36)) ensureCreateDirectory.
	ok := HOPPluggableHandler new block: [ :req | #ok ].
	uriSpace := (HOPUriSpace /+ #orders) root.
	uriSpace / #orders @@ (#POST -> ok).
	(uriSpace /+ #hooks /+ #payments /+ #events) @@ (#POST -> ok).
	(uriSpace /+ #other) @@ (#POST -> ok).
	uriSpace addHandler: (HOPSnapshotRouteHandler new
		path: directory;
		snapshotPath: #(orders) into: 'orders';
		snapshotPath: #(hooks payments) into: 'payments';
		yourself)
]

{ #category : 'running' }
HOPSnapshotRouteHandlerTest >> tearDown [
	directory ifNotNil: [ directory ensureDeleteAll ].
	super tearDown
]

{ #category : 'tests' }
HOPSnapshotRouteHandlerTest >> testNothingIsSnapshottedWithoutDirectory [
	"Gibt es path nicht, wird nichts mitgeschnitten und path auch nicht angelegt."
	| request |
	directory ensureDeleteAll.
	request := (ZnRequest post: #orders)
		entity: (ZnEntity with: '{}' type: ZnMimeType applicationJson);
		yourself.
	uriSpace asZincDelegate handleRequest: request.
	self deny: directory exists
]

{ #category : 'tests' }
HOPSnapshotRouteHandlerTest >> testPathWithoutRuleIsNotSnapshotted [
	| request |
	request := (ZnRequest post: #other)
		entity: (ZnEntity with: '{}' type: ZnMimeType applicationJson);
		yourself.
	uriSpace asZincDelegate handleRequest: request.
	self assert: directory children isEmpty
]

{ #category : 'tests' }
HOPSnapshotRouteHandlerTest >> testRuleWithSeveralSegmentsHasItsOwnDirectory [
	"Eine Regel gilt fuer den Anfang des Pfads und schreibt in ihr eigenes
	Verzeichnis, nicht in das einer anderen Regel."
	| body request snapshot |
	body := '{"type":"created"}'.
	request := (ZnRequest post: 'hooks/payments/events')
		entity: (ZnEntity with: body type: ZnMimeType applicationJson);
		yourself.
	uriSpace asZincDelegate handleRequest: request.
	snapshot := ZnCharacterEncoder utf8 decodeBytes:
		(directory / 'payments') files first binaryReadStream upToEnd.
	self assert: (snapshot includesSubstring: body).
	self deny: (directory / 'orders') exists
]

{ #category : 'tests' }
HOPSnapshotRouteHandlerTest >> testSnapshotKeepsTheBytesOnTheWire [
	"Der Mitschnitt gibt die Bytes des Requests unveraendert wieder. Auf einem
	Zeichen-Strom kodiert der UTF-8-Encoder jedes Byte ueber 127 ein zweites
	Mal - aus C3 9F wird C3 83 C2 9F, und der Rumpf enthaelt dann nicht mehr,
	was der Client geschickt hat."
	| body request snapshot |
	body := '{"familyName":"Faaßen"}'.
	request := (ZnRequest post: #orders)
		entity: (ZnEntity with: body type: ZnMimeType applicationJson);
		yourself.
	uriSpace asZincDelegate handleRequest: request.
	snapshot := ZnCharacterEncoder utf8 decodeBytes:
		(directory / 'orders') files first binaryReadStream upToEnd.
	self
		assert: (snapshot includesSubstring: body)
		description: 'Der Mitschnitt gibt den Rumpf nicht Byte fuer Byte wieder'
]
