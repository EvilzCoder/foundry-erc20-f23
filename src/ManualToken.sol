//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

contract ManualToken {
    mapping(address => uint256) private s_balances;

    string public constant name = "Manual Token";

    function totalSupply() public pure returns (uint256) {
        return 100 ether;
    }

    function decimals() public pure returns (uint8) {
        return 18;
    }

    function balanceOf(address account) public view returns (uint256) {
        return s_balances[account];
    }

    function transfer(address to, uint256 amount) public returns (bool) {
        uint256 previousBalance = balanceOf(msg.sender) + balanceOf(to);
        s_balances[msg.sender] -= amount;
        s_balances[to] += amount;
        require(
            balanceOf(msg.sender) + balanceOf(to) == previousBalance,
            "ManualToken: invalid transfer"
        );
        return true;
    }
}
