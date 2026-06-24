// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./interfaces/IAaveV3.sol";

// =====================================================================
//  AaveFlashLoan
//
//  Kaam kya karta hai:
//  1. Aave Pool se USDC udhaar lo (flashLoanSimple)
//  2. Aave automatically executeOperation() callback karta hai
//  3. Callback ke andar — jo bhi karna hai karo (yahan simple: kuch nahi)
//  4. Loan + premium (0.05% fee) wapas karo
//  5. Agar wapas na karo to POORA transaction revert ho jaata hai
// =====================================================================

contract AaveFlashLoan is IFlashLoanSimpleReceiver {
    address public owner;
    IPool public pool;

    event FlashLoanExecuted(
        address asset,
        uint256 amount,
        uint256 premium
    );

    modifier onlyOwner() {
        require(msg.sender == owner, "AaveFlashLoan: sirf owner");
        _;
    }

    /// @param _poolAddress  Aave V3 Pool ka address (Sepolia testnet)
    constructor(address _poolAddress) {
        owner = msg.sender;
        pool = IPool(_poolAddress);
    }

    // ------------------------------------------------------------------
    // STEP 1 — Flash loan shuru karo
    // ------------------------------------------------------------------

    /// @notice Flash loan request karo
    /// @param _asset   Konsa token udhaar lena hai (jaise USDC address)
    /// @param _amount  Kitni quantity udhaar leni hai
    function requestFlashLoan(address _asset, uint256 _amount) external onlyOwner {
        // params mein extra data pass kar sakte ho — abhi empty rakhte hain
        bytes memory params = "";

        // Yahi line flash loan shuru karti hai
        // Aave humein "_asset" ka "_amount" bhej dega, phir hamara
        // executeOperation() callback automatically trigger hoga
        pool.flashLoanSimple(
            address(this),  // receiver — hamara hi contract
            _asset,
            _amount,
            params,
            0  // referralCode — 0 use karo
        );
    }

    // ------------------------------------------------------------------
    // STEP 2 — Aave yahan callback karta hai (tokens milne ke baad)
    // ------------------------------------------------------------------

    /// @notice Aave automatically yeh function call karta hai loan dene ke baad
    /// @dev Function signature EXACTLY yahi hona chahiye — Aave V3 standard
    /// @param asset      Konsa token mila (jo humne request kiya tha)
    /// @param amount     Kitna mila
    /// @param premium    Fee jo wapas karte waqt extra deni hai (Aave ka 0.05%)
    /// @param initiator  Kisne yeh flash loan start kiya tha
    /// @param params     Hamara custom data jo requestFlashLoan mein pass kiya
    function executeOperation(
        address asset,
        uint256 amount,
        uint256 premium,
        address initiator,
        bytes calldata params
    ) external override returns (bool) {
        // Security: sirf Aave Pool hi yeh function call kar sake
        require(msg.sender == address(pool), "AaveFlashLoan: sirf Aave Pool call kar sakta hai");

        // Security: sirf hum (ya humne authorize kiya hua koi) initiate kar sake
        require(initiator == address(this), "AaveFlashLoan: invalid initiator");

        // ============================================================
        // YAHAN TUMHARI ACTUAL LOGIC AATI HAI
        // Arbitrage, liquidation, collateral swap — jo bhi karna ho
        // Abhi ke liye hum sirf confirm karte hain ke tokens mil gaye
        // ============================================================

        uint256 balanceAfterReceiving = IERC20(asset).balanceOf(address(this));
        require(balanceAfterReceiving >= amount, "AaveFlashLoan: tokens nahi mile");

        // (Yahan real logic hoti — jaise dusre protocol mein swap karna,
        //  ya koi DeFi strategy execute karna jo profit banaye)

        // ============================================================
        // STEP 3 — Loan + premium wapas karne ke liye approve karo
        // ============================================================

        uint256 amountToRepay = amount + premium;

        // Aave khud hi tumhare contract se amount nikal lega
        // (transferFrom ke through) — isliye approve karna zaroori hai
        IERC20(asset).approve(address(pool), amountToRepay);

        emit FlashLoanExecuted(asset, amount, premium);

        // true return karna zaroori hai — warna Aave samjhega operation fail hui
        return true;
    }

    // ------------------------------------------------------------------
    // Emergency withdraw — agar koi tokens stuck reh jaayein
    // ------------------------------------------------------------------
    function withdrawToken(address _token) external onlyOwner {
        uint256 balance = IERC20(_token).balanceOf(address(this));
        IERC20(_token).transfer(owner, balance);
    }

    // Contract ko ETH receive karne dena (gas refunds wagera ke liye)
    receive() external payable {}
}
