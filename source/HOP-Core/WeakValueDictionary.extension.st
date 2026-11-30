Extension { #name : 'WeakValueDictionary' }

{ #category : '*HOP-Core' }
WeakValueDictionary >> cheapAt: aKey [
	"WeakValueDictionary holds its values weakly and overrides at:ifAbsent: to
	unwrap them, so it has no cheaper way than at:"

	^ self at: aKey
]
