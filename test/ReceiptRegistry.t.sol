// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.24;

import {Test, Vm} from "forge-std/Test.sol";
import {ReceiptRegistry} from "../src/ReceiptRegistry.sol";

contract ReceiptRegistryTest is Test {
    event Anchored(bytes32 indexed capsuleId, bytes32 indexed checkpointId, bytes32 root, address indexed submitter);

    ReceiptRegistry reg;
    bytes32 constant CAP = bytes32(bytes16(0x0123456789abcdef0123456789abcdef));
    bytes32 constant CP = bytes32("cp-0005");
    bytes32 constant ROOT = keccak256("root");

    function setUp() public {
        reg = new ReceiptRegistry();
    }

    function test_anchorEmits() public {
        address who = makeAddr("operator");
        vm.expectEmit(true, true, true, true, address(reg));
        emit Anchored(CAP, CP, ROOT, who);
        vm.prank(who);
        reg.anchor(CAP, CP, ROOT);
    }

    function test_emptyRootReverts() public {
        vm.expectRevert(ReceiptRegistry.EmptyRoot.selector);
        reg.anchor(CAP, CP, bytes32(0));
    }

    function test_noStorageWritten() public {
        vm.record();
        reg.anchor(CAP, CP, ROOT);
        (, bytes32[] memory writes) = vm.accesses(address(reg));
        assertEq(writes.length, 0);
    }

    function test_batch() public {
        bytes32[] memory caps = new bytes32[](3);
        bytes32[] memory cps = new bytes32[](3);
        bytes32[] memory roots = new bytes32[](3);
        for (uint256 i; i < 3; ++i) {
            caps[i] = CAP;
            cps[i] = bytes32(abi.encodePacked("cp-000", bytes1(uint8(49 + i))));
            roots[i] = keccak256(abi.encode(i));
        }
        vm.recordLogs();
        reg.anchorBatch(caps, cps, roots);
        Vm.Log[] memory logs = vm.getRecordedLogs();
        assertEq(logs.length, 3);
        assertEq(logs[2].topics[2], cps[2]);
        assertEq(abi.decode(logs[2].data, (bytes32)), roots[2]);
    }

    function test_batchLengthMismatch() public {
        vm.expectRevert(ReceiptRegistry.LengthMismatch.selector);
        reg.anchorBatch(new bytes32[](2), new bytes32[](1), new bytes32[](2));
    }

    function testFuzz_anyNonZeroRoot(bytes32 cap, bytes32 cp, bytes32 root) public {
        vm.assume(root != bytes32(0));
        vm.recordLogs();
        reg.anchor(cap, cp, root);
        assertEq(vm.getRecordedLogs()[0].topics[1], cap);
    }
}
