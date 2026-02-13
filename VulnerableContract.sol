// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title VulnerableContract
 * @notice WARNING: This contract contains INTENTIONAL vulnerabilities for educational purposes
 * @dev DO NOT deploy this contract to mainnet or use in production
 * 
 * This contract demonstrates common smart contract vulnerabilities:
 * 1. Reentrancy vulnerability
 * 2. Integer overflow/underflow (in older Solidity versions)
 * 3. Unchecked external call return values
 * 4. Access control issues
 * 5. Timestamp dependence
 */

contract VulnerableContract {
    mapping(address => uint256) public balances;
    address public owner;
    uint256 public lastWithdrawalTime;
    
    event Deposit(address indexed user, uint256 amount);
    event Withdrawal(address indexed user, uint256 amount);
    
    constructor() {
        owner = msg.sender;
    }
    
    /**
     * VULNERABILITY 1: Reentrancy
     * The balance is updated AFTER the external call, allowing reentrancy attacks
     */
    function withdraw(uint256 _amount) public {
        require(balances[msg.sender] >= _amount, "Insufficient balance");
        
        // VULNERABLE: External call before state update
        (bool success, ) = msg.sender.call{value: _amount}("");
        require(success, "Transfer failed");
        
        // State update happens after external call - TOO LATE!
        balances[msg.sender] -= _amount;
        
        emit Withdrawal(msg.sender, _amount);
    }
    
    /**
     * VULNERABILITY 2: Unchecked external call
     * Return value is ignored, failures go unnoticed
     */
    function unsafeTransfer(address payable _to, uint256 _amount) public {
        require(balances[msg.sender] >= _amount, "Insufficient balance");
        
        balances[msg.sender] -= _amount;
        
        // VULNERABLE: Call return value is not checked
        _to.call{value: _amount}("");
        
        // If the call fails, the user loses their balance anyway!
    }
    
    /**
     * VULNERABILITY 3: Missing access control
     * Anyone can call this function, not just the owner
     */
    function emergencyWithdraw() public {
        // VULNERABLE: No access control check
        // Should have: require(msg.sender == owner, "Not owner");
        
        payable(msg.sender).transfer(address(this).balance);
    }
    
    /**
     * VULNERABILITY 4: Timestamp dependence
     * Miners can manipulate block.timestamp within limits
     */
    function timeLockWithdraw() public {
        // VULNERABLE: Using block.timestamp for critical logic
        require(block.timestamp >= lastWithdrawalTime + 1 days, "Time lock active");
        
        uint256 amount = balances[msg.sender];
        balances[msg.sender] = 0;
        
        payable(msg.sender).transfer(amount);
        lastWithdrawalTime = block.timestamp;
    }
    
    /**
     * VULNERABILITY 5: Integer overflow (in Solidity < 0.8.0)
     * In versions before 0.8.0, this would overflow without reverting
     */
    function unsafeAdd(uint256 a, uint256 b) public pure returns (uint256) {
        // In Solidity >= 0.8.0, this is safe due to built-in checks
        // But demonstrates the concept for older versions
        return a + b;
    }
    
    /**
     * Deposit function to add funds
     */
    function deposit() public payable {
        balances[msg.sender] += msg.value;
        emit Deposit(msg.sender, msg.value);
    }
    
    /**
     * Get contract balance
     */
    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
    
    // Allow contract to receive ETH
    receive() external payable {
        balances[msg.sender] += msg.value;
    }
}

/**
 * SECURE ALTERNATIVES - How to fix these vulnerabilities:
 * 
 * 1. REENTRANCY FIX: Use Checks-Effects-Interactions pattern
 *    - Update state BEFORE external calls
 *    - Or use ReentrancyGuard from OpenZeppelin
 * 
 * 2. EXTERNAL CALL FIX: Always check return values
 *    - require(success, "Call failed");
 *    - Or use transfer() which reverts on failure
 * 
 * 3. ACCESS CONTROL FIX: Use modifiers
 *    - modifier onlyOwner() { require(msg.sender == owner); _; }
 *    - Or use Ownable from OpenZeppelin
 * 
 * 4. TIMESTAMP FIX: Use block.number for time-based logic
 *    - Or accept that miners have small manipulation window
 * 
 * 5. OVERFLOW FIX: Use Solidity >= 0.8.0
 *    - Or use SafeMath library for older versions
 */
