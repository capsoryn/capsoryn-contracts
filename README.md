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
| Robinhood Chain mainnet | 4663 | not yet deployed |

## Build, test, deploy

```bash
forge build
forge test
# key in an encrypted keystore: cast wallet new ~/.foundry/keystores capsoryn-deployer
forge script script/Deploy.s.sol --rpc-url rh_testnet --account capsoryn-deployer --broadcast
```

License: Apache-2.0
