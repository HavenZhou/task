// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
作业 1：ERC20 代币
任务：参考 openzeppelin-contracts/contracts/token/ERC20/IERC20.sol实现一个简单的 ERC20 代币合约。
要求：
1. 合约包含以下标准 ERC20 功能：
    - balanceOf：查询账户余额。
    - transfer：转账。
    - approve 和 transferFrom：授权和代扣转账。
2. 使用 event 记录转账和授权操作。
3. 提供 mint 函数，允许合约所有者增发代币。
   提示：
    - 使用 mapping 存储账户余额和授权信息。
    - 使用 event 定义 Transfer 和 Approval 事件。
4. 部署到sepolia 测试网，导入到自己的钱包
*/
contract SimpleToken {
    // 状态变量
    mapping(address => uint256) private _balances; // 存储账户余额
    mapping(address => mapping(address => uint256)) private _allowances; // 存储授权信息
    address public owner; // 合约所有者
    
    string public name = "My Simple TOken"; // 代币名称
    string public symbol = "STK"; // 代币符号
    uint8 public decimals = 18; // 小数位数
    uint256 private _totalSupply; // 总供应量

    // 事件
    event Transfer(address indexed from, address indexed to, uint256 value); // 转账事件
    event Approval(address indexed owner, address indexed spender, uint256 value); // 授权事件

    // 修饰器
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }

    /**
     * 构造函数，初始化合约所有者和初始供应量 
     * @param initialSupply (单位：wei,即包含18位小数)初始供应量 
     * 
     */
    constructor(uint256 initialSupply) {    
        owner = msg.sender; // 设置合约所有者为部署者
        _mint(msg.sender, initialSupply); // 初始增发代币给合约所有者
   }

    // 获取代币总供应量
    function totalSupply() public view returns (uint256) {  
        return _totalSupply; // 返回总供应量
    }

    // 查询账户余额
    function balanceOf(address account) public view returns (uint256) {
        require(account != address(0), "Balance query for the zero address");
        return _balances[account]; // 返回指定账户的余额
    }

    // 向指定地址转账代币
    function transfer(address to, uint256 value) public returns (bool) {
        require(to != address(0), "Cannot transfer to the zero address");
        require(_balances[msg.sender] >= value, "Insufficient balance");

        _balances[msg.sender] -= value; // 减少发送者余额
        _balances[to] += value; // 增加接收者余额
        emit Transfer(msg.sender, to, value); // 触发转账事件
        return true; // 返回成功状态
    }

    // 授权指定地址可以代扣转账
    function approve(address spender, uint256 value) public returns (bool) {
        require(spender != address(0), "Cannot approve the zero address");
        _allowances[msg.sender][spender] = value; // 设置授权金额
        emit Approval(msg.sender, spender, value); // 触发授权事件
        return true; // 返回成功状态
    }

    // 查询授权金额
    function allowance(address tokenOwner, address spender) public view returns (uint256) {
        require(tokenOwner != address(0), "Allowance query for the zero address");
        require(spender != address(0), "Allowance query for the zero address");
        return _allowances[tokenOwner][spender]; // 返回授权金额
    }

    // 代扣转账
    function transferFrom(address from, address to, uint256 value) public returns (bool) {
        require(from != address(0), "Cannot transfer from the zero address");
        require(to != address(0), "Cannot transfer to the zero address");
        require(_balances[from] >= value, "Insufficient balance");
        require(_allowances[from][msg.sender] >= value, "Allowance exceeded");

        _balances[from] -= value; // 减少发送者余额
        _balances[to] += value; // 增加接收者余额
        _allowances[from][msg.sender] -= value; // 减少授权金额
        emit Transfer(from, to, value); // 触发转账事件
        return true; // 返回成功状态
    }

    // 合约所有者增发代币
    function mint(uint256 value) public onlyOwner returns (bool) {  
        require(value > 0, "Mint value must be greater than zero");
        _mint(msg.sender, value); // 调用内部增发函数
        return true; // 返回成功状态
    }

    // 内部增发逻辑，增加总供应量和目标账户余额，同时触发 Transfer 事件
    function _mint(address to, uint256 value) internal {
        require(to != address(0), "Cannot mint to the zero address");
        _totalSupply += value; // 增加总供应量
        _balances[to] += value; // 增加目标账户余额
        emit Transfer(address(0), to, value); // 来自零地址的转账代表增发
    }
}