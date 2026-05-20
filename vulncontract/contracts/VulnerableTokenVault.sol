// VULNERABLE CONTRACT - DO NOT USE IN PRODUCTION
pragma solidity ^0.8.20;

contract VulnerableTokenVault {
    address public owner;
    mapping(address => uint256) public balances;
    bool public paused;

    // VULNERABILITY 1: No initializer protection
    // Anyone can call this again to hijack ownership
    function initialize(address _owner) external {
        owner = _owner;
    }

    // VULNERABILITY 2: Uses tx.origin for authentication
    // Attacker can phish the owner through a malicious contract
    modifier onlyOwner() {
        require(tx.origin == owner, "Not owner");
        _;
    }

    // VULNERABILITY 3: No access control - anyone can mint
    function mint(address to, uint256 amount) external {
        balances[to] += amount;
    }

    // VULNERABILITY 4: No access control on pause
    function setPaused(bool _paused) external {
        paused = _paused;
    }

    function deposit() external payable {
        require(!paused, "Paused");
        balances[msg.sender] += msg.value;
    }

    function withdraw(uint256 amount) external {
        require(!paused, "Paused");
        require(balances[msg.sender] >= amount, "Insufficient");
        balances[msg.sender] -= amount;
        payable(msg.sender).transfer(amount);
    }

    // VULNERABILITY 5: Unprotected selfdestruct
    function emergencyShutdown(address payable recipient) external {
        selfdestruct(recipient);
    }

    // VULNERABILITY 6: One-step ownership transfer, irreversible
    function transferOwnership(address newOwner) external onlyOwner {
        owner = newOwner;
    }
}