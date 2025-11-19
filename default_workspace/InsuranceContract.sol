// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract InsuranceContract {
    address public insurer;

    struct Policy {
        address policyholder;
        uint256 premium;
        uint256 coverage;
        uint256 duration;
        uint256 startTime;
        bool active;
    }

    struct Claim {
        uint256 amount;
        string reason;
        bool approved;
        bool paid;
    }

    mapping(address => Policy) public policies;
    mapping(address => Claim) public claims;

    event PolicyIssued(address indexed policyholder, uint256 premium, uint256 coverage, uint256 duration);
    event PremiumPaid(address indexed policyholder, uint256 amount);
    event ClaimSubmitted(address indexed policyholder, uint256 amount, string reason);
    event ClaimApproved(address indexed policyholder);
    event ClaimPaid(address indexed policyholder, uint256 amount);

    modifier onlyInsurer() {
        require(msg.sender == insurer, "Not authorized");
        _;
    }

    constructor() {
        insurer = msg.sender;
    }

    function issuePolicy(address _policyholder, uint256 _premium, uint256 _coverage, uint256 _duration) external onlyInsurer {
        policies[_policyholder] = Policy(_policyholder, _premium, _coverage, _duration, block.timestamp, true);
        emit PolicyIssued(_policyholder, _premium, _coverage, _duration);
    }

    function payPremium() external payable {
        require(policies[msg.sender].active, "Policy inactive");
        require(msg.value == policies[msg.sender].premium, "Incorrect premium");
        emit PremiumPaid(msg.sender, msg.value);
    }

    function submitClaim(uint256 _amount, string calldata _reason) external {
        require(policies[msg.sender].active, "Policy inactive");
        claims[msg.sender] = Claim(_amount, _reason, false, false);
        emit ClaimSubmitted(msg.sender, _amount, _reason);
    }

    function approveClaim(address _policyholder) external onlyInsurer {
        claims[_policyholder].approved = true;
        emit ClaimApproved(_policyholder);
    }

    function payClaim(address payable _policyholder) external onlyInsurer {
        require(claims[_policyholder].approved, "Not approved");
        require(!claims[_policyholder].paid, "Already paid");

        claims[_policyholder].paid = true;
        _policyholder.transfer(claims[_policyholder].amount);

        emit ClaimPaid(_policyholder, claims[_policyholder].amount);
    }
}
