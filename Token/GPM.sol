// SPDX-License-Identifier: MIT
pragma solidity 0.8.34;

contract GPM {
    mapping(address=> uint) public balances;
    mapping(address => mapping(address => uint)) public allowance;
    mapping(address => bool) public isTransferDisable;
    uint public totalSupply = 10000000000 * 10 ** 18;
    string public name = "GREEN PGM ECOSYSTEM";
    string public symbol = "GPM";
    uint public decimals = 18;
    address private admin;
 
    modifier onlyAdmin() {
        require(admin == msg.sender, "Insufficient Access");
        _;
    }

    event Transfer(address indexed from, address indexed to, uint value);
    event Approval(address indexed owner, address indexed spender, uint value);
    event EnableTransfer(address indexed owner, uint timestamp);
    event DisableTransfer(address indexed owner, uint timestamp);
    event Burn(address indexed burner, uint value);
    event AdminChanged(address indexed previousAdmin, address indexed newAdmin);

    constructor() {
        admin = msg.sender;
        balances[msg.sender] = totalSupply;
    }
 
    function balanceOf(address owner) public view returns(uint) {
        return balances[owner];
    }

    function transfer(address to, uint256 value) public returns(bool) {
        require(to != address(0), "Invalid recipient");
        require(!isTransferDisable[msg.sender], "Transfer is disabled");
        require(balances[msg.sender] >= value, "Balance too low");

        balances[msg.sender] -= value;
        balances[to] += value;

        emit Transfer(msg.sender, to, value);
        return true;
    }

    function transferFrom(
        address from,
        address to,
        uint256 value
    ) public returns(bool) {

        require(to != address(0), "Invalid recipient");
        require(!isTransferDisable[from], "Transfer is disabled");
        require(balances[from] >= value, "Balance too low");
        require(allowance[from][msg.sender] >= value, "Allowance too low");

        allowance[from][msg.sender] -= value;
        balances[from] -= value;
        balances[to] += value;

        emit Transfer(from, to, value);
        return true;
    }

    function approve(address spender, uint256 value) public returns(bool) {
        require(spender != address(0), "Invalid spender");

        allowance[msg.sender][spender] = value;

        emit Approval(msg.sender, spender, value);
        return true;
    }

    function enableTransfer(address _address) external onlyAdmin() {
        require(_address != address(0), "Invalid address");
        require(isTransferDisable[_address], "Transfer is already enabled for the user");

        isTransferDisable[_address] = false;
        emit EnableTransfer(_address, block.timestamp);
    }

    function disableTransfer(address _address) external onlyAdmin() {
        require(_address != address(0), "Invalid address");
        require(!isTransferDisable[_address], "Transfer is already disabled for the user");

        isTransferDisable[_address] = true;
        emit DisableTransfer(_address, block.timestamp);
    }

    function getAdmin() external view returns(address) {
        return admin;
    }

    function setAdmin(address _owner) external onlyAdmin() {
        require(_owner != address(0), "Invalid admin address");

        address oldAdmin = admin;
        admin = _owner;

        emit AdminChanged(oldAdmin, _owner);
    }

    function burn(uint value) external onlyAdmin() returns (bool) {
        require(balanceOf(msg.sender) >= value, "Balance too low for burn");
        balances[msg.sender] -= value;
        totalSupply -= value;
        emit Burn(msg.sender, value);
        return true;
    }
}
