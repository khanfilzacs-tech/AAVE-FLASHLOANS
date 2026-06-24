// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// =====================================================================
//  Aave V3 Interfaces — minimal versions jo hamein chahiye
// =====================================================================

/// @notice Aave Pool — flash loan yahin se lena hai
interface IPool {
    /// @notice Single asset flash loan
    /// @param receiverAddress  Konsa contract callback receive karega (hamara contract)
    /// @param asset            Konsa token udhaar lena hai (jaise USDC)
    /// @param amount           Kitni quantity
    /// @param params           Extra data jo callback mein pass karna ho
    /// @param referralCode     0 daalo, koi referral nahi
    function flashLoanSimple(
        address receiverAddress,
        address asset,
        uint256 amount,
        bytes calldata params,
        uint16 referralCode
    ) external;
}

/// @notice Hamara contract isko implement karega — Aave isi interface se callback karta hai
interface IFlashLoanSimpleReceiver {
    function executeOperation(
        address asset,
        uint256 amount,
        uint256 premium,
        address initiator,
        bytes calldata params
    ) external returns (bool);
}

/// @notice Minimal ERC20 interface
interface IERC20 {
    function balanceOf(address account) external view returns (uint256);
    function transfer(address to, uint256 amount) external returns (bool);
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}
