// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/AaveFlashLoan.sol";

// =====================================================================
//  Deploy Script — Sepolia Testnet
//
//  Aave V3 Pool address (Sepolia):
//  0x6Ae43d3271ff6888e7Fc43Fd7321a503ff738951
//
//  Run karne ka tareeqa:
//  forge script script/Deploy.s.sol --rpc-url $SEPOLIA_RPC_URL --broadcast --verify --etherscan-api-key $ETHERSCAN_API_KEY
// =====================================================================
contract DeployAaveFlashLoan is Script {
    // Aave V3 Pool — Sepolia testnet
    address constant AAVE_POOL_SEPOLIA = 0x6Ae43d3271ff6888e7Fc43Fd7321a503ff738951;

    function run() external returns (AaveFlashLoan) {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerKey);

        console.log("Deploying AaveFlashLoan...");
        console.log("Deployer:", deployer);
        console.log("Aave Pool:", AAVE_POOL_SEPOLIA);

        vm.startBroadcast(deployerKey);

        AaveFlashLoan flashLoan = new AaveFlashLoan(AAVE_POOL_SEPOLIA);

        vm.stopBroadcast();

        console.log("AaveFlashLoan deployed at:", address(flashLoan));

        return flashLoan;
    }
}
