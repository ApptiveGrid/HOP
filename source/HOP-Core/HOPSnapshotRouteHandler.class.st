Class {
	#name : 'HOPSnapshotRouteHandler',
	#superclass : 'HOPRouteHandlerWrapper',
	#instVars : [
		'path',
		'rules'
	],
	#category : 'HOP-Core',
	#package : 'HOP-Core'
}

{ #category : 'accessing' }
HOPSnapshotRouteHandler >> directoryNameFor: aRoute [
	"Das Verzeichnis unter path, in das dieser Aufruf mitgeschnitten wird: das der
	ersten Regel, deren Segmente der Anfang des Pfads sind. nil: nicht mitschneiden."
	| segments |
	segments := aRoute request uri pathSegments.
	^ rules
		detect: [ :each | segments beginsWith: each key ]
		ifFound: [ :each | each value ]
		ifNone: [ nil ]
]

{ #category : 'accessing' }
HOPSnapshotRouteHandler >> filenameFor: aDirectoryName [
	^ (path / aDirectoryName) ensureCreateDirectory / DateAndTime now printString
]

{ #category : 'as yet unclassified' }
HOPSnapshotRouteHandler >> handleRoute: aRoute [
	| response |
	(self loggingEnabled: aRoute) ifFalse: [ ^ super handleRoute: aRoute ].

	self withStreamFor: (self directoryNameFor: aRoute) do: [ :stream |
		aRoute request writeOn: stream.
		stream
			nextPutAll: String crlf utf8Encoded;
			flush.
		[
			[
				[ response := super handleRoute: aRoute ]
					on: ZnRespond
					do: [ :err |
						response := err response.
						err pass ]
			]
			on: Error
			do: [ :error |
				stream nextPutAll: (String streamContents: [ :out |
					error signalerContext printDebugStackOn: out ]) utf8Encoded.
				stream flush.
				error pass  ]
		]
		ensure: [
			response ifNotNil: [
				response writeOn: stream.
				stream flush ] ] ].
	^ response
]

{ #category : 'initialization' }
HOPSnapshotRouteHandler >> initialize [
	super initialize.
	rules := OrderedCollection new
]

{ #category : 'as yet unclassified' }
HOPSnapshotRouteHandler >> loggingEnabled: aRoute [
	^ path notNil and: [
		path exists and: [
			(self directoryNameFor: aRoute) notNil ] ]
]

{ #category : 'accessing' }
HOPSnapshotRouteHandler >> path [
	^ path
]

{ #category : 'accessing' }
HOPSnapshotRouteHandler >> path: aFileReference [
	"Das Verzeichnis, unter dem die Mitschnitte liegen. Gibt es es nicht, wird nichts
	mitgeschnitten; es wird auch nicht angelegt."
	path := aFileReference
]

{ #category : 'accessing' }
HOPSnapshotRouteHandler >> snapshotPath: segments into: aDirectoryName [
	"Ein Aufruf, dessen Pfad mit diesen Segmenten beginnt, wird in das Verzeichnis
	aDirectoryName unter path mitgeschnitten, eine Datei je Aufruf. Die erste passende
	Regel gilt. Die Segmente duerfen Symbole sein, verglichen wird als String."
	rules add: (segments asArray collect: [ :each | each asString ]) -> aDirectoryName
]

{ #category : 'as yet unclassified' }
HOPSnapshotRouteHandler >> withStreamFor: aDirectoryName do: aBlock [
	"Ein Byte-Strom, denn ZnMessage>>writeOn: schreibt Bytes. Auf einem
	Zeichen-Strom kodiert der UTF-8-Encoder jedes Byte ueber 127 ein zweites
	Mal: aus C3 9F wird C3 83 C2 9F, aus 'Faassen' wird 'FaaAYen'. Der
	Mitschnitt wuerde dann laenger als sein eigenes Content-Length."
	| stream |
	stream := (self filenameFor: aDirectoryName) binaryWriteStream.
	[ aBlock value: stream ]
		ensure: [
			stream
				flush;
				close ]
]
