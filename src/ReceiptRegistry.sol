// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.24;

/// @title ReceiptRegistry
/// @notice Public, permissionless timestamping of Agent Capsule event roots.
/// @dev Stores nothing and has no owner, upgrade path, fees or token logic. An anchor
///      only proves that `submitter` published `root` for (capsuleId, checkpointId) no
///      later than this block. It says nothing about whether the agent's work is correct.
///      Anyone can anchor anything, so verifiers must check the submitter they trust.
///
///      Encoding (Agent Capsule spec §10):
///        capsuleId    = the 16-byte capsule id, left-aligned, zero-padded to 32 bytes
///        checkpointId = the ASCII checkpoint id (e.g. "cp-0005"), left-aligned, zero-padded
///        root         = the RFC 6962 Merkle root of the checkpoint's event range
contract ReceiptRegistry {
    event Anchored(bytes32 indexed capsuleId, bytes32 indexed checkpointId, bytes32 root, address indexed submitter);

    error EmptyRoot();
    error LengthMismatch();

    function anchor(bytes32 capsuleId, bytes32 checkpointId, bytes32 root) external {
        if (root == bytes32(0)) revert EmptyRoot();
        emit Anchored(capsuleId, checkpointId, root, msg.sender);
    }

    /// @notice Anchor several checkpoints in one transaction.
    function anchorBatch(bytes32[] calldata capsuleIds, bytes32[] calldata checkpointIds, bytes32[] calldata roots)
        external
    {
        uint256 n = roots.length;
        if (capsuleIds.length != n || checkpointIds.length != n) revert LengthMismatch();
        for (uint256 i; i < n; ++i) {
            if (roots[i] == bytes32(0)) revert EmptyRoot();
            emit Anchored(capsuleIds[i], checkpointIds[i], roots[i], msg.sender);
        }
    }
}
