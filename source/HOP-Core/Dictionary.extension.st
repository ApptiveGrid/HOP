Extension { #name : 'Dictionary' }

{ #category : '*HOP-Core' }
Dictionary >> cheapAt: key [
	"The same as at:, without the block at: makes on every call. at: is
	^ self at: key ifAbsent: [ self errorKeyNotFound: key ], and the block costs
	232 bytes each time, also when the key is there. A key that is not there is
	reported as at: reports it. Use it where the key must be there and a missing key
	is a mistake that stays loud.
	Reads the array of associations the way Dictionary>>#at:ifAbsent: does. Classes
	that keep their values elsewhere override at:ifAbsent: and have their own
	cheapAt: (MethodDictionary, WeakValueDictionary)."

	^ ((array at: (self findElementOrNil: key))
		ifNil: [ ^ self errorKeyNotFound: key ]) value
]
