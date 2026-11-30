Extension { #name : 'Collection' }

{ #category : '*HOP-Core' }
Collection >> addToHOPNode: aNode [
	self do: [ :each | 
		aNode addNode: each asHOPSegment root merging: true ].
	^ aNode
]

{ #category : '*HOP-Core' }
Collection >> cheapAt: aKey [
	"The same as at:. Dictionary answers it without the block at: makes on every call;
	every other collection that is asked answers as before, without a gain"

	^ self at: aKey
]
