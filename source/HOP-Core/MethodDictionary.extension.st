Extension { #name : 'MethodDictionary' }

{ #category : '*HOP-Core' }
MethodDictionary >> cheapAt: aKey [
	"MethodDictionary keeps its values apart from its keys and overrides
	at:ifAbsent:, so it has no cheaper way than at:"

	^ self at: aKey
]
