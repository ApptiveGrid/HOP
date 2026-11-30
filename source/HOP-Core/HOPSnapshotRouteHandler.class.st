Class {
	#name : 'HOPSnapshotRouteHandler',
	#superclass : 'HOPRouteHandlerWrapper',
	#category : 'HOP-Core',
	#package : 'HOP-Core'
}

{ #category : 'accessing' }
HOPSnapshotRouteHandler >> applicationFor: aRoute [
	"Der Name der Anwendung, deren Aufruf mitgeschnitten wird, und damit das
	Verzeichnis unter path. nil: dieser Aufruf wird nicht mitgeschnitten."
	| segments |
	segments := aRoute request uri pathSegments.
	segments isEmpty ifTrue: [ ^ nil ].
	segments first = 'scim' ifTrue: [ ^ 'scim' ].
	(segments beginsWith: #('account' 'hooks' 'stripe')) ifTrue: [ ^ 'stripe' ].
	^ nil
]

{ #category : 'accessing' }
HOPSnapshotRouteHandler >> filenameFor: anApplication [ 
	^ (self path / anApplication) ensureCreateDirectory / DateAndTime now printString
]

{ #category : 'as yet unclassified' }
HOPSnapshotRouteHandler >> handleRoute: aRoute [ 
	| response |
	(self loggingEnabled: aRoute) ifFalse: [ ^ super handleRoute: aRoute ].

	self withStreamFor: (self applicationFor: aRoute) do: [ :stream |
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

{ #category : 'as yet unclassified' }
HOPSnapshotRouteHandler >> loggingEnabled: aRoute [ 
	^ self path exists and: [ 
		(self applicationFor: aRoute) notNil ]
]

{ #category : 'as yet unclassified' }
HOPSnapshotRouteHandler >> path [
	^ '/data/logs' asFileReference
]

{ #category : 'as yet unclassified' }
HOPSnapshotRouteHandler >> withStreamFor: anApplication do: aBlock [ 
	"Ein Byte-Strom, denn ZnMessage>>writeOn: schreibt Bytes. Auf einem
	Zeichen-Strom kodiert der UTF-8-Encoder jedes Byte ueber 127 ein zweites
	Mal: aus C3 9F wird C3 83 C2 9F, aus 'Faassen' wird 'FaaAYen'. Der
	Mitschnitt wuerde dann laenger als sein eigenes Content-Length."
	| stream |
	stream := (self filenameFor: anApplication) binaryWriteStream.
	[ aBlock value: stream ]
		ensure: [ 
			stream 
				flush;
				close ]
]
