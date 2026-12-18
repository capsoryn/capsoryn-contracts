# capsoryn-contracts

`ReceiptRegistry`: publishes the event-log root of an [Agent Capsule](https://github.com/capsoryn/capsule-spec) checkpoint on-chain, so anyone can later check that the capsule's record hasn't been changed since.

The contract stores nothing and has no owner. Each call emits one event:

```solidity
event Anchored(bytes32 indexed capsuleId, bytes32 indexed checkpointId, bytes32 root, address indexed submitter);
function anchor(bytes32 capsuleId, bytes32 checkpointId, bytes32 root) external;
function anchorBatch(bytes32[] calldata capsuleIds, bytes32[] calldata checkpointIds, bytes32[] calldata roots) external;
```

The encoding of the ids is in the capsule spec, §10. Anyone can anchor anything, so a verifier must check **who** submitted a receipt (`capsoryn verify --onchain` does).

A receipt proves the record wasn't changed after it was published. It doesn't prove the agent's work is correct.

## Deployments

| Network | Chain id | Address |
|---|---|---|
| Robinhood Chain testnet | 46630 | [`0x07b3205dC7f1aC7C7fa8492445d9544B6553c2Cb`](https://explorer.testnet.chain.robinhood.com/address/0x07b3205dC7f1aC7C7fa8492445d9544B6553c2Cb) (source verified) |
| Robinhood Chain mainnet | 4663 | [`0x2a125dD8bE1FCA55ba5cfAf2BFAc815Afe1D9430`](https://robinhoodchain.blockscout.com/address/0x2a125dD8bE1FCA55ba5cfAf2BFAc815Afe1D9430) (block 140707864, source verified) |

## Build, test, deploy

```bash
forge build
forge test
# key in an encrypted keystore: cast wallet new ~/.foundry/keystores capsoryn-deployer
forge script script/Deploy.s.sol --rpc-url rh_testnet --account capsoryn-deployer --broadcast
```

Mainnet uses its own keystore (`capsoryn-mainnet-deployer`) and `--rpc-url rh_mainnet`. The deploy transactions are in `broadcast/`.

### Checking a deployment

The deployed code must equal the local build (with `bytecode_hash = "none"`, so builds are reproducible):

```bash
[ "$(cast code <address> -r <rpc>)" = "$(forge inspect ReceiptRegistry deployedBytecode)" ] && echo match
```

Blockscout lists both deployments as *partially* verified. That is expected: the build leaves out the metadata hash (`bytecode_hash = "none"`) so that anyone can reproduce the exact bytecode, and Blockscout only calls a match *full* when the hash is there. The mainnet deployment was matched automatically from the verified testnet one, since the bytecode is identical.

To verify a new deployment, use `forge verify-contract … --verifier blockscout`. The mainnet explorer's API sits behind a bot check that blocks scripts, so for mainnet use the explorer page instead: **Verify & publish**, method *Solidity (Standard JSON input)*, compiler `v0.8.24+commit.e11b9ed9`, file `verify/ReceiptRegistry.standard-input.json`.

License: Apache-2.0
