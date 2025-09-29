// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Bank{

    mapping(address => uint) public balances;
    mapping(address => bool) public isUserExist;
    address public admin;
    address[] public users;
 

    constructor() {
        admin = msg.sender;
    }

    //可通过MetaMask等钱包直接转账到合约地址
    receive() external payable {
        require(msg.value > 0, "Deposit amount must be greater than zero");
        balances[msg.sender] += msg.value;
        if (!isUserExist[msg.sender]) {
            users.push(msg.sender);
            isUserExist[msg.sender] = true;
        }
        

    }

    //查询存款金额前三名
    function getTopBalances() external view returns (address[] memory) {
        address[] memory topUsers = new address[](3);
        uint[] memory topAmounts = new uint[](3);

        for (uint i = 0; i < users.length; i++) {
            uint userBalance = balances[users[i]];
            for (uint j = 0; j < 3; j++) {
                if (userBalance > topAmounts[j]) {
                    for (uint k = 2; k > j; k--) {
                        topAmounts[k] = topAmounts[k - 1];
                        topUsers[k] = topUsers[k - 1];
                    }
                    topAmounts[j] = userBalance;
                    topUsers[j] = users[i];
                    break;
                }
            }
        }
        return topUsers;
    }

    function withdraw(uint amount) external {
        require(msg.sender == admin, "Only admin can withdraw");
        require(address(this).balance >= amount, "Insufficient balance");
        payable(msg.sender).transfer(amount);
    }

}
