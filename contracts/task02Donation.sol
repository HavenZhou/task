// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8;

/**
    任务目标
        使用 Solidity 编写一个合约，允许用户向合约地址发送以太币。
        记录每个捐赠者的地址和捐赠金额。
        允许合约所有者提取所有捐赠的资金。
        捐赠排行榜：实现一个功能，显示捐赠金额最多的前 3 个地址。
        时间限制：添加一个时间限制，只有在特定时间段内才能捐赠。

    任务要求
        使用 mapping 记录捐赠者的地址和金额。
        使用 payable 修饰符实现 donate 和 withdraw 函数。
        使用 onlyOwner 修饰符限制 withdraw 函数只能由合约所有者调用。
        捐赠事件：添加 Donation 事件，记录每次捐赠的地址和金额。

 */

contract task02Donation {

    address payable public owner;

    event Donation(address indexed donor, uint256 amount);      // 捐赠事件
    event Withdrawal(address indexed owner, uint256 amount);    // 提现事件

    // 捐赠开始和结束时间
    uint256 public donationStartTime;
    uint256 public donationEndTime;

    mapping (address => uint256) public donations;  // 记录捐赠者地址和金额
    address[] public donors;                        // 记录所有捐赠者地址

    // 修饰器：仅允许合约所有者调用
    modifier onlyOwner() { 
        require(msg.sender == owner, "Only owner can call this function");
        _; 
    }

    // 修饰器：仅允许在捐赠时间内调用
    modifier onlyDuringDonationPeriod() {   
        require(block.timestamp >= donationStartTime && block.timestamp <= donationEndTime, "Donations are not accepted at this time");
        _;
    }

    constructor(uint256 _donationDuration) {
        owner = payable(msg.sender);
        donationStartTime = block.timestamp;                     // 捐赠开始时间为合约部署时间
        donationEndTime = donationStartTime + _donationDuration; // 捐赠结束时间
    }

    // 捐赠函数
    function donate() external payable onlyDuringDonationPeriod {
        require(msg.value > 0, "Donation amount must be greater than zero");

        // 如果是新捐赠者，添加到捐赠者列表
        if (donations[msg.sender] == 0) {
            donors.push(msg.sender);
        }

        donations[msg.sender] += msg.value;     // 更新捐赠金额
        emit Donation(msg.sender, msg.value);   // 触发捐赠事件
    }

    // 提现函数
    function withdraw() external onlyOwner {    
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");

        owner.transfer(balance);                 // 提现所有资金
        emit Withdrawal(owner, balance);         // 触发提现事件
    }

    // 获取捐赠排行榜（前3名）
    function getTopDonors() external view returns (address[3] memory topDonors, uint256[3] memory amounts) {
        // 初始化数组
        topDonors = [address(0), address(0), address(0)];
        amounts = [uint256(0), uint256(0), uint256(0)];
        
        // 遍历所有捐赠者，找出前3名
        for (uint256 i = 0; i < donors.length; i++) {
            address donor = donors[i];
            uint256 amount = donations[donor];
            
            // 检查是否应该进入排行榜
            if (amount > amounts[0]) {
                // 更新排行榜
                amounts[2] = amounts[1];
                amounts[1] = amounts[0];
                amounts[0] = amount;
                
                topDonors[2] = topDonors[1];
                topDonors[1] = topDonors[0];
                topDonors[0] = donor;
            } else if (amount > amounts[1]) {
                amounts[2] = amounts[1];
                amounts[1] = amount;
                
                topDonors[2] = topDonors[1];
                topDonors[1] = donor;
            } else if (amount > amounts[2]) {
                amounts[2] = amount;
                topDonors[2] = donor;
            }
        }
        
        return (topDonors, amounts);
    }

    // 获取合约当前余额
    function getContractBalance() external view returns (uint256) { 
        return address(this).balance;
    }

    // 获取捐赠者总数
    function getDonorCount() external view returns (uint256) { 
        return donors.length;
    }

    // 获取捐赠时间段
    function getDonationPeriod() external view returns (uint256 startTime, uint256 endTime) {
        return (donationStartTime, donationEndTime);
    }

    // 销毁合约并转移剩余资金给所有者
    function destroyContract() external onlyOwner {
        selfdestruct(owner);
    }    

    // 接收以太币的回退函数
    // 用户可以直接发送ETH到合约地址，而不需要调用donate()函数。用户不需要知道具体的函数接口，
    // 类似于传统的银行转账，直接向地址发送资金即可
    // 降低使用门槛，特别是对非技术用户
    receive() external payable onlyDuringDonationPeriod {
         require(msg.value > 0, "Donation amount must be greater than 0");
    
        // 如果是第一次捐赠，添加到捐赠者列表
        if (donations[msg.sender] == 0) {
            donors.push(msg.sender);
        }
        
        // 更新捐赠金额
        donations[msg.sender] += msg.value;
        
        // 触发捐赠事件
        emit Donation(msg.sender, msg.value);
    }

}
 