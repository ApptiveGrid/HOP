Class {
	#name : 'HOPCheapAtTest',
	#superclass : 'TestCase',
	#category : 'HOP-Core-Tests-Tests',
	#package : 'HOP-Core-Tests',
	#tag : 'Tests'
}

{ #category : 'asserting' }
HOPCheapAtTest >> assertCheapAtOn: aCollection key: aKey value: aValue missing: aMissingKey [
	"cheapAt: answers what at: answers, and for a key that is not there it signals what
	at: signals"
	| cheap plain |
	self assert: (aCollection cheapAt: aKey) equals: aValue.
	self assert: (aCollection cheapAt: aKey) equals: (aCollection at: aKey).
	cheap := self errorOf: [ aCollection cheapAt: aMissingKey ].
	plain := self errorOf: [ aCollection at: aMissingKey ].
	self assert: cheap notNil.
	self assert: cheap class equals: plain class.
	self assert: cheap messageText equals: plain messageText
]

{ #category : 'asserting' }
HOPCheapAtTest >> errorOf: aBlock [
	^ [ aBlock value. nil ] on: Error do: [ :error | error ]
]

{ #category : 'tests' }
HOPCheapAtTest >> testArray [
	self
		assertCheapAtOn: #(10 20 30)
		key: 2
		value: 20
		missing: 4
]

{ #category : 'tests' }
HOPCheapAtTest >> testDictionary [
	| dictionary |
	dictionary := Dictionary new.
	dictionary at: #found put: 1.
	self
		assertCheapAtOn: dictionary
		key: #found
		value: 1
		missing: #missing.
	self
		assert: ([ dictionary cheapAt: #missing. nil ] on: KeyNotFound do: [ :error | error key ])
		equals: #missing
]

{ #category : 'tests' }
HOPCheapAtTest >> testDictionaryAnswersAValueThatIsNil [
	"the key is there, so nothing is missing"
	| dictionary |
	dictionary := Dictionary new.
	dictionary at: #nothing put: nil.
	self assert: (dictionary cheapAt: #nothing) isNil
]

{ #category : 'tests' }
HOPCheapAtTest >> testDictionaryFindsAKeyThatIsEqualButNotIdentical [
	| dictionary |
	dictionary := Dictionary new.
	dictionary at: 'key' copy put: 1.
	self assert: (dictionary cheapAt: 'key' copy) equals: 1
]

{ #category : 'tests' }
HOPCheapAtTest >> testIdentityDictionary [
	| dictionary |
	dictionary := IdentityDictionary new.
	dictionary at: #found put: 1.
	self
		assertCheapAtOn: dictionary
		key: #found
		value: 1
		missing: #missing
]

{ #category : 'tests' }
HOPCheapAtTest >> testIdentityDictionaryDoesNotFindAKeyThatIsOnlyEqual [
	"the dictionary says what a key is, cheapAt: asks it"
	| dictionary key |
	dictionary := IdentityDictionary new.
	key := 'key' copy.
	dictionary at: key put: 1.
	self assert: (dictionary cheapAt: key) equals: 1.
	self should: [ dictionary cheapAt: 'key' copy ] raise: KeyNotFound
]

{ #category : 'tests' }
HOPCheapAtTest >> testMethodDictionary [
	| dictionary method |
	method := Object >> #yourself.
	dictionary := MethodDictionary new.
	dictionary at: #yourself put: method.
	self
		assertCheapAtOn: dictionary
		key: #yourself
		value: method
		missing: #missing
]

{ #category : 'tests' }
HOPCheapAtTest >> testOrderedDictionary [
	| dictionary |
	dictionary := OrderedDictionary new.
	dictionary at: #found put: 1.
	self
		assertCheapAtOn: dictionary
		key: #found
		value: 1
		missing: #missing
]

{ #category : 'tests' }
HOPCheapAtTest >> testSmallDictionary [
	| dictionary |
	dictionary := SmallDictionary new.
	dictionary at: #found put: 1.
	self
		assertCheapAtOn: dictionary
		key: #found
		value: 1
		missing: #missing
]

{ #category : 'tests' }
HOPCheapAtTest >> testWeakKeyDictionary [
	| dictionary key |
	key := Object new.
	dictionary := WeakKeyDictionary new.
	dictionary at: key put: 1.
	self
		assertCheapAtOn: dictionary
		key: key
		value: 1
		missing: Object new
]

{ #category : 'tests' }
HOPCheapAtTest >> testWeakValueDictionary [
	"the dictionary holds the value weakly, so the test holds it"
	| dictionary value |
	value := Object new.
	dictionary := WeakValueDictionary new.
	dictionary at: #found put: value.
	self
		assertCheapAtOn: dictionary
		key: #found
		value: value
		missing: #missing
]
