**THIS CHECKLIST IS NOT COMPLETE**. Use `--show-ignored-findings` to show all the results.
Summary
 - [arbitrary-send-eth](#arbitrary-send-eth) (1 results) (High)
 - [incorrect-return](#incorrect-return) (3 results) (High)
 - [uninitialized-local](#uninitialized-local) (1 results) (Medium)
 - [calls-loop](#calls-loop) (3 results) (Low)
 - [assembly](#assembly) (14 results) (Informational)
 - [pragma](#pragma) (1 results) (Informational)
 - [solc-version](#solc-version) (2 results) (Informational)
 - [low-level-calls](#low-level-calls) (1 results) (Informational)
 - [missing-inheritance](#missing-inheritance) (1 results) (Informational)
 - [naming-convention](#naming-convention) (53 results) (Informational)
 - [immutable-states](#immutable-states) (3 results) (Optimization)
## arbitrary-send-eth
Impact: High
Confidence: Medium
 - [ ] ID-0
[Mixer.withdraw(bytes,bytes32,bytes32,address,address,uint256)](src/Mixer.sol#L78-L109) sends eth to arbitrary user
	Dangerous calls:
	- [(successRelayer,None) = _relayer.call{value: _fee}()](src/Mixer.sol#L102-L103)
	- [(successRecipient,None) = _recipient.call{value: recipientAmount}()](src/Mixer.sol#L105-L108)

src/Mixer.sol#L78-L109


## incorrect-return
Impact: High
Confidence: Medium
 - [ ] ID-1
[Groth16Verifier.verifyProof(uint256[2],uint256[2][2],uint256[2],uint256[2])](src/Groth16Verifier.sol#L62-L174) calls [Groth16Verifier.verifyProof.asm_0.checkField()](src/Groth16Verifier.sol#L64-L69) which halt the execution [return(uint256,uint256)(0,0x20)](src/Groth16Verifier.sol#L67)

src/Groth16Verifier.sol#L62-L174


 - [ ] ID-2
[Groth16Verifier.verifyProof.asm_0.checkPairing()](src/Groth16Verifier.sol#L97-L156) calls [Groth16Verifier.verifyProof.asm_0.g1_mulAccC()](src/Groth16Verifier.sol#L72-L95) which halt the execution [return(uint256,uint256)(0,0x20)](src/Groth16Verifier.sol#L93)

src/Groth16Verifier.sol#L97-L156


 - [ ] ID-3
[Groth16Verifier.verifyProof(uint256[2],uint256[2][2],uint256[2],uint256[2])](src/Groth16Verifier.sol#L62-L174) calls [Groth16Verifier.verifyProof.asm_0.checkPairing()](src/Groth16Verifier.sol#L97-L156) which halt the execution [return(uint256,uint256)(0,0x20)](src/Groth16Verifier.sol#L83)

src/Groth16Verifier.sol#L62-L174


## uninitialized-local
Impact: Medium
Confidence: Medium
 - [ ] ID-4
[PoseidonT3.getConstants(uint256).c](src/libs/PoseidonT3.sol#L174) is a local variable never initialized

src/libs/PoseidonT3.sol#L174


## calls-loop
Impact: Low
Confidence: Medium
 - [ ] ID-5
[MerkleTreeWithHistory.hashLeftRight(uint256,uint256)](src/MerkleTreeWithHistory.sol#L60-L65) has external calls inside a loop: [poseidon.poseidon(inputs)](src/MerkleTreeWithHistory.sol#L63-L65)
	Calls stack containing the loop:
		Mixer.deposit(bytes32)
		MerkleTreeWithHistory._insert(bytes32)

src/MerkleTreeWithHistory.sol#L60-L65


 - [ ] ID-6
[MerkleTreeWithHistory.hashLeftRight(uint256,uint256)](src/MerkleTreeWithHistory.sol#L60-L65) has external calls inside a loop: [poseidon.poseidon(inputs)](src/MerkleTreeWithHistory.sol#L63-L65)
	Calls stack containing the loop:
		MerkleTreeWithHistory.constructor(uint32,address)

src/MerkleTreeWithHistory.sol#L60-L65


 - [ ] ID-7
[MerkleTreeWithHistory.hashLeftRight(uint256,uint256)](src/MerkleTreeWithHistory.sol#L60-L65) has external calls inside a loop: [poseidon.poseidon(inputs)](src/MerkleTreeWithHistory.sol#L63-L65)
	Calls stack containing the loop:
		Mixer.constructor(address,uint256,uint32,address)
		MerkleTreeWithHistory.constructor(uint32,address)

src/MerkleTreeWithHistory.sol#L60-L65


## assembly
Impact: Informational
Confidence: High
 - [ ] ID-8
[Verifier.verifyProof(bytes,bytes32,bytes32,address,address,uint256)](src/Verifier.sol#L26-L67) uses assembly
	- [INLINE ASM](src/Verifier.sol#L44-L48)
	- [INLINE ASM](src/Verifier.sol#L49-L53)
	- [INLINE ASM](src/Verifier.sol#L54-L58)

src/Verifier.sol#L26-L67


 - [ ] ID-9
[StorageSlot.getAddressSlot(bytes32)](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L66-L70) uses assembly
	- [INLINE ASM](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L67-L69)

lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L66-L70


 - [ ] ID-10
[StorageSlot.getInt256Slot(bytes32)](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L102-L106) uses assembly
	- [INLINE ASM](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L103-L105)

lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L102-L106


 - [ ] ID-11
[Groth16Verifier.verifyProof.asm_0.checkPairing()](src/Groth16Verifier.sol#L97-L156) uses assembly
	- [INLINE ASM](src/Groth16Verifier.sol#L97-L156)

src/Groth16Verifier.sol#L97-L156


 - [ ] ID-12
[StorageSlot.getBytesSlot(bytes32)](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L129-L133) uses assembly
	- [INLINE ASM](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L130-L132)

lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L129-L133


 - [ ] ID-13
[Groth16Verifier.verifyProof(uint256[2],uint256[2][2],uint256[2],uint256[2])](src/Groth16Verifier.sol#L62-L174) uses assembly
	- [INLINE ASM](src/Groth16Verifier.sol#L63-L173)

src/Groth16Verifier.sol#L62-L174


 - [ ] ID-14
[StorageSlot.getStringSlot(string)](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L120-L124) uses assembly
	- [INLINE ASM](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L121-L123)

lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L120-L124


 - [ ] ID-15
[StorageSlot.getBytes32Slot(bytes32)](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L84-L88) uses assembly
	- [INLINE ASM](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L85-L87)

lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L84-L88


 - [ ] ID-16
[StorageSlot.getBytesSlot(bytes)](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L138-L142) uses assembly
	- [INLINE ASM](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L139-L141)

lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L138-L142


 - [ ] ID-17
[Groth16Verifier.verifyProof.asm_0.g1_mulAccC()](src/Groth16Verifier.sol#L72-L95) uses assembly
	- [INLINE ASM](src/Groth16Verifier.sol#L72-L95)

src/Groth16Verifier.sol#L72-L95


 - [ ] ID-18
[StorageSlot.getBooleanSlot(bytes32)](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L75-L79) uses assembly
	- [INLINE ASM](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L76-L78)

lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L75-L79


 - [ ] ID-19
[StorageSlot.getStringSlot(bytes32)](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L111-L115) uses assembly
	- [INLINE ASM](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L112-L114)

lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L111-L115


 - [ ] ID-20
[Groth16Verifier.verifyProof.asm_0.checkField()](src/Groth16Verifier.sol#L64-L69) uses assembly
	- [INLINE ASM](src/Groth16Verifier.sol#L64-L69)

src/Groth16Verifier.sol#L64-L69


 - [ ] ID-21
[StorageSlot.getUint256Slot(bytes32)](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L93-L97) uses assembly
	- [INLINE ASM](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L94-L96)

lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L93-L97


## pragma
Impact: Informational
Confidence: High
 - [ ] ID-22
2 different versions of Solidity are used:
	- Version constraint ^0.8.20 is used by:
		-[^0.8.20](lib/openzeppelin-contracts/contracts/access/Ownable.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/Context.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/Pausable.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/ReentrancyGuard.sol#L4)
		-[^0.8.20](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L5)
		-[^0.8.20](src/MerkleTreeWithHistory.sol#L1-L2)
		-[^0.8.20](src/Mixer.sol#L1-L2)
		-[^0.8.20](src/Verifier.sol#L1-L2)
		-[^0.8.20](src/interfaces/IGroth16Verifier.sol#L2)
		-[^0.8.20](src/libs/IPoseidon.sol#L1-L2)
		-[^0.8.20](src/libs/PoseidonT3.sol#L1-L2)
	- Version constraint >=0.7.0<0.9.0 is used by:
		-[>=0.7.0<0.9.0](src/Groth16Verifier.sol#L21)

lib/openzeppelin-contracts/contracts/access/Ownable.sol#L4


## solc-version
Impact: Informational
Confidence: High
 - [ ] ID-23
Version constraint ^0.8.20 contains known severe issues (https://solidity.readthedocs.io/en/latest/bugs.html)
	- VerbatimInvalidDeduplication
	- FullInlinerNonExpressionSplitArgumentEvaluationOrder
	- MissingSideEffectsOnSelectorAccess.
It is used by:
	- [^0.8.20](lib/openzeppelin-contracts/contracts/access/Ownable.sol#L4)
	- [^0.8.20](lib/openzeppelin-contracts/contracts/utils/Context.sol#L4)
	- [^0.8.20](lib/openzeppelin-contracts/contracts/utils/Pausable.sol#L4)
	- [^0.8.20](lib/openzeppelin-contracts/contracts/utils/ReentrancyGuard.sol#L4)
	- [^0.8.20](lib/openzeppelin-contracts/contracts/utils/StorageSlot.sol#L5)
	- [^0.8.20](src/MerkleTreeWithHistory.sol#L1-L2)
	- [^0.8.20](src/Mixer.sol#L1-L2)
	- [^0.8.20](src/Verifier.sol#L1-L2)
	- [^0.8.20](src/interfaces/IGroth16Verifier.sol#L2)
	- [^0.8.20](src/libs/IPoseidon.sol#L1-L2)
	- [^0.8.20](src/libs/PoseidonT3.sol#L1-L2)

lib/openzeppelin-contracts/contracts/access/Ownable.sol#L4


 - [ ] ID-24
Version constraint >=0.7.0<0.9.0 is too complex.
It is used by:
	- [>=0.7.0<0.9.0](src/Groth16Verifier.sol#L21)

src/Groth16Verifier.sol#L21


## low-level-calls
Impact: Informational
Confidence: High
 - [ ] ID-25
Low level call in [Mixer.withdraw(bytes,bytes32,bytes32,address,address,uint256)](src/Mixer.sol#L78-L109):
	- [(successRelayer,None) = _relayer.call{value: _fee}()](src/Mixer.sol#L102-L103)
	- [(successRecipient,None) = _recipient.call{value: recipientAmount}()](src/Mixer.sol#L105-L108)

src/Mixer.sol#L78-L109


## missing-inheritance
Impact: Informational
Confidence: High
 - [ ] ID-26
[Groth16Verifier](src/Groth16Verifier.sol#L23-L175) should inherit from [IGroth16Verifier](src/interfaces/IGroth16Verifier.sol#L4-L11)

src/Groth16Verifier.sol#L23-L175


## naming-convention
Impact: Informational
Confidence: High
 - [ ] ID-27
Parameter [Groth16Verifier.verifyProof.asm_0.checkPairing().pB_verifyProof_asm_0_checkPairing](src/Groth16Verifier.sol#L97) is not in mixedCase

src/Groth16Verifier.sol#L97


 - [ ] ID-28
Parameter [MerkleTreeWithHistory.isKnownRoot(bytes32)._root](src/MerkleTreeWithHistory.sol#L108) is not in mixedCase

src/MerkleTreeWithHistory.sol#L108


 - [ ] ID-29
Parameter [Mixer.withdraw(bytes,bytes32,bytes32,address,address,uint256)._proof](src/Mixer.sol#L78-L79) is not in mixedCase

src/Mixer.sol#L78-L79


 - [ ] ID-30
Constant [Groth16Verifier.alphay](src/Groth16Verifier.sol#L31) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L31


 - [ ] ID-31
Constant [Groth16Verifier.IC0x](src/Groth16Verifier.sol#L46) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L46


 - [ ] ID-32
Parameter [Mixer.withdraw(bytes,bytes32,bytes32,address,address,uint256)._fee](src/Mixer.sol#L84-L85) is not in mixedCase

src/Mixer.sol#L84-L85


 - [ ] ID-33
Parameter [Groth16Verifier.verifyProof(uint256[2],uint256[2][2],uint256[2],uint256[2])._pB](src/Groth16Verifier.sol#L62) is not in mixedCase

src/Groth16Verifier.sol#L62


 - [ ] ID-34
Constant [Groth16Verifier.betax1](src/Groth16Verifier.sol#L32) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L32


 - [ ] ID-35
Constant [Groth16Verifier.gammay1](src/Groth16Verifier.sol#L38) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L38


 - [ ] ID-36
Constant [Groth16Verifier.deltay1](src/Groth16Verifier.sol#L42) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L42


 - [ ] ID-37
Constant [Groth16Verifier.gammay2](src/Groth16Verifier.sol#L39) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L39


 - [ ] ID-38
Constant [Groth16Verifier.IC2y](src/Groth16Verifier.sol#L53) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L53


 - [ ] ID-39
Constant [Groth16Verifier.pLastMem](src/Groth16Verifier.sol#L60) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L60


 - [ ] ID-40
Constant [Groth16Verifier.pPairing](src/Groth16Verifier.sol#L58) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L58


 - [ ] ID-41
Parameter [Mixer.withdraw(bytes,bytes32,bytes32,address,address,uint256)._root](src/Mixer.sol#L79-L80) is not in mixedCase

src/Mixer.sol#L79-L80


 - [ ] ID-42
Constant [Groth16Verifier.IC0y](src/Groth16Verifier.sol#L47) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L47


 - [ ] ID-43
Parameter [Groth16Verifier.verifyProof.asm_0.checkPairing().pA_verifyProof_asm_0_checkPairing](src/Groth16Verifier.sol#L97) is not in mixedCase

src/Groth16Verifier.sol#L97


 - [ ] ID-44
Parameter [Groth16Verifier.verifyProof(uint256[2],uint256[2][2],uint256[2],uint256[2])._pA](src/Groth16Verifier.sol#L62) is not in mixedCase

src/Groth16Verifier.sol#L62


 - [ ] ID-45
Parameter [Groth16Verifier.verifyProof.asm_0.checkField().v_verifyProof_asm_0_checkField](src/Groth16Verifier.sol#L64) is not in mixedCase

src/Groth16Verifier.sol#L64


 - [ ] ID-46
Parameter [Groth16Verifier.verifyProof.asm_0.checkPairing().pubSignals_verifyProof_asm_0_checkPairing](src/Groth16Verifier.sol#L97) is not in mixedCase

src/Groth16Verifier.sol#L97


 - [ ] ID-47
Constant [Groth16Verifier.deltax2](src/Groth16Verifier.sol#L41) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L41


 - [ ] ID-48
Parameter [Groth16Verifier.verifyProof(uint256[2],uint256[2][2],uint256[2],uint256[2])._pubSignals](src/Groth16Verifier.sol#L62) is not in mixedCase

src/Groth16Verifier.sol#L62


 - [ ] ID-49
Constant [Groth16Verifier.IC1x](src/Groth16Verifier.sol#L49) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L49


 - [ ] ID-50
Constant [Groth16Verifier.IC2x](src/Groth16Verifier.sol#L52) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L52


 - [ ] ID-51
Constant [Groth16Verifier.deltay2](src/Groth16Verifier.sol#L43) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L43


 - [ ] ID-52
Constant [Groth16Verifier.r](src/Groth16Verifier.sol#L25) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L25


 - [ ] ID-53
Parameter [Mixer.withdraw(bytes,bytes32,bytes32,address,address,uint256)._recipient](src/Mixer.sol#L82-L83) is not in mixedCase

src/Mixer.sol#L82-L83


 - [ ] ID-54
Parameter [Groth16Verifier.verifyProof.asm_0.checkPairing().pMem_verifyProof_asm_0_checkPairing](src/Groth16Verifier.sol#L97) is not in mixedCase

src/Groth16Verifier.sol#L97


 - [ ] ID-55
Constant [Groth16Verifier.betax2](src/Groth16Verifier.sol#L33) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L33


 - [ ] ID-56
Constant [Groth16Verifier.gammax1](src/Groth16Verifier.sol#L36) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L36


 - [ ] ID-57
Parameter [Mixer.withdraw(bytes,bytes32,bytes32,address,address,uint256)._nullifierHash](src/Mixer.sol#L81-L82) is not in mixedCase

src/Mixer.sol#L81-L82


 - [ ] ID-58
Constant [Groth16Verifier.pVk](src/Groth16Verifier.sol#L57) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L57


 - [ ] ID-59
Function [Groth16Verifier.verifyProof.asm_0.g1_mulAccC()](src/Groth16Verifier.sol#L72-L95) is not in mixedCase

src/Groth16Verifier.sol#L72-L95


 - [ ] ID-60
Parameter [Mixer.withdraw(bytes,bytes32,bytes32,address,address,uint256)._relayer](src/Mixer.sol#L83-L84) is not in mixedCase

src/Mixer.sol#L83-L84


 - [ ] ID-61
Parameter [Mixer.isNullifierSpent(bytes32)._nullifierHash](src/Mixer.sol#L114-L117) is not in mixedCase

src/Mixer.sol#L114-L117


 - [ ] ID-62
Parameter [Mixer.deposit(bytes32)._commitment](src/Mixer.sol#L64) is not in mixedCase

src/Mixer.sol#L64


 - [ ] ID-63
Parameter [Verifier.verifyProof(bytes,bytes32,bytes32,address,address,uint256)._proof](src/Verifier.sol#L28-L29) is not in mixedCase

src/Verifier.sol#L28-L29


 - [ ] ID-64
Parameter [Groth16Verifier.verifyProof.asm_0.g1_mulAccC().x_verifyProof_asm_0_g1_mulAccC](src/Groth16Verifier.sol#L72) is not in mixedCase

src/Groth16Verifier.sol#L72


 - [ ] ID-65
Parameter [Groth16Verifier.verifyProof.asm_0.g1_mulAccC().y_verifyProof_asm_0_g1_mulAccC](src/Groth16Verifier.sol#L72) is not in mixedCase

src/Groth16Verifier.sol#L72


 - [ ] ID-66
Constant [Groth16Verifier.deltax1](src/Groth16Verifier.sol#L40) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L40


 - [ ] ID-67
Parameter [Groth16Verifier.verifyProof.asm_0.g1_mulAccC().pR_verifyProof_asm_0_g1_mulAccC](src/Groth16Verifier.sol#L72) is not in mixedCase

src/Groth16Verifier.sol#L72


 - [ ] ID-68
Parameter [Verifier.verifyProof(bytes,bytes32,bytes32,address,address,uint256)._nullifierHash](src/Verifier.sol#L30-L31) is not in mixedCase

src/Verifier.sol#L30-L31


 - [ ] ID-69
Parameter [Groth16Verifier.verifyProof.asm_0.g1_mulAccC().s_verifyProof_asm_0_g1_mulAccC](src/Groth16Verifier.sol#L72) is not in mixedCase

src/Groth16Verifier.sol#L72


 - [ ] ID-70
Constant [Groth16Verifier.gammax2](src/Groth16Verifier.sol#L37) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L37


 - [ ] ID-71
Variable [MerkleTreeWithHistory._nextIndex](src/MerkleTreeWithHistory.sol#L21-L22) is not in mixedCase

src/MerkleTreeWithHistory.sol#L21-L22


 - [ ] ID-72
Parameter [Verifier.verifyProof(bytes,bytes32,bytes32,address,address,uint256)._root](src/Verifier.sol#L29) is not in mixedCase

src/Verifier.sol#L29


 - [ ] ID-73
Constant [Groth16Verifier.betay2](src/Groth16Verifier.sol#L35) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L35


 - [ ] ID-74
Constant [Groth16Verifier.IC1y](src/Groth16Verifier.sol#L50) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L50


 - [ ] ID-75
Constant [Groth16Verifier.q](src/Groth16Verifier.sol#L27) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L27


 - [ ] ID-76
Parameter [Groth16Verifier.verifyProof.asm_0.checkPairing().pC_verifyProof_asm_0_checkPairing](src/Groth16Verifier.sol#L97) is not in mixedCase

src/Groth16Verifier.sol#L97


 - [ ] ID-77
Constant [Groth16Verifier.alphax](src/Groth16Verifier.sol#L30) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L30


 - [ ] ID-78
Constant [Groth16Verifier.betay1](src/Groth16Verifier.sol#L34) is not in UPPER_CASE_WITH_UNDERSCORES

src/Groth16Verifier.sol#L34


 - [ ] ID-79
Parameter [Groth16Verifier.verifyProof(uint256[2],uint256[2][2],uint256[2],uint256[2])._pC](src/Groth16Verifier.sol#L62) is not in mixedCase

src/Groth16Verifier.sol#L62


## immutable-states
Impact: Optimization
Confidence: High
 - [ ] ID-80
[MerkleTreeWithHistory.treeDepth](src/MerkleTreeWithHistory.sol#L19-L21) should be immutable 

src/MerkleTreeWithHistory.sol#L19-L21


 - [ ] ID-81
[MerkleTreeWithHistory.zeroValue](src/MerkleTreeWithHistory.sol#L24-L25) should be immutable 

src/MerkleTreeWithHistory.sol#L24-L25


 - [ ] ID-82
[Verifier.groth16Verifier](src/Verifier.sol#L11-L12) should be immutable 

src/Verifier.sol#L11-L12


