// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
import "hardhat/console.sol";

/**
    1、 创建一个名为Voting的合约，包含以下功能：
    一个mapping来存储候选人的得票数
    一个vote函数，允许用户投票给某个候选人
    一个getVotes函数，返回某个候选人的得票数
    一个resetVotes函数，重置所有候选人的得票数
*/
contract Voting{
    // 存储候选人的得票数
    mapping(string => uint) private votes;
    // 存储候选人列表
    string[] private candidates;
    mapping(string => bool) private candidateExist; // 记录每个地址是否已经投票

    // 事件1，当有人投票时触发
    event Voted(address indexed Voter,string candidate, uint newVoteCount);

    // 事件2，当投票被重置时触发
    event VotesReset(address indexed admin, uint timestamp);

    // 事件3，当添加候选人时触发
    event CandidateAdded(address indexed Admin, string candidate);

    // 构造函数，初始化候选人列表
    constructor(string[] memory initialCandidates) {
        for(uint i = 0; i < initialCandidates.length; i++) {
            candidates.push(initialCandidates[i]);
            votes[initialCandidates[i]] = 0; // 初始化每个候选人的票数为0
            candidateExist[initialCandidates[i]] = true; // 标记候选人已存在
        }
    }

    // 添加候选人函数
    function addCandidate(string memory candidate) public { 
        require(bytes(candidate).length>0 && candidateExist[candidate], "Candidate already exists");      // 确保候选人不存在
        candidates.push(candidate);                                      // 添加候选人到列表
        votes[candidate] = 0;                                            // 初始化候选人的票数为0
        emit CandidateAdded(msg.sender, candidate);                      // 触发添加候选人事件
    }

    // 投票函数
    function vote(string memory candidate) public {
        require(candidateExist[candidate], "Candidate does not exist"); // 确保候选人存在
        votes[candidate] += 1; // 增加候选人的票数
        emit Voted(msg.sender, candidate, votes[candidate]); // 触发投票事件
    }

    // 获取候选人得票数函数
    function getVotes(string memory candidate) public view returns (uint) {     
        require(candidateExist[candidate], "Candidate does not exist"); // 确保候选人存在
        return votes[candidate]; // 返回候选人的得票数
    }

    // 重置所有候选人得票数函数
    function resetVotes() public {
        for (uint i = 0; i < candidates.length; i++) {
            votes[candidates[i]] = 0; // 重置每个候选人的得票数为0
        }
        emit VotesReset(msg.sender, block.timestamp); // 触发重置事件
    }

    // 获取所有候选人列表及其票数信息函数
    function getCandidatesAndVote() public view  {
        for (uint i = 0; i < candidates.length; i++) {
            string memory candidate = candidates[i];
            uint voteCount = votes[candidate];
            console.log("Candidate: %s, Votes: %d", candidate, voteCount);
        }
    }
}

/**
    2、反转字符串 (Reverse String)
    题目描述：反转一个字符串。输入 "abcde"，输出 "edcba"
*/    
contract q2{

    function reverseString(string memory str) public pure returns(string memory){ 
        // 将字符串转换为字节数组便于操作
        bytes memory str = bytes(str); // 使用bytes类型存储字符串
        uint length = str.length; // 获取字符串长度
        // 使用双指针法反转字符串
        for (uint i = 0; i < length / 2; i++) {
            // 交换字符
            (str[i], str[length - 1 - i]) = (str[length - 1 - i], str[i]);
            console.log(string(str)); // 打印每次交换后的字符串
        }
        return string(str); // 将字节数组转换为字符串并返回
    }    
}

/**
    3、用 solidity 实现整数转罗马数字，题目描述在 https://leetcode.cn/problems/roman-to-integer/description/3
  
    4、用 solidity 实现罗马数字转数整数，题目描述在 https://leetcode.cn/problems/integer-to-roman/description/
*/
contract q3 {
        // 整数转罗马数字的映射
    struct RomanMapping {
        uint256 value;
        string symbol;
    }
    
    RomanMapping[] private romanMappings;
    
    // 罗马字符到数值的映射
    mapping(bytes1 => uint256) private romanCharValues;
    
    /**
     * @dev 构造函数，初始化映射关系
     */
    constructor() {
        // 初始化整数转罗马数字的映射（按值从大到小排序）
        romanMappings.push(RomanMapping(1000, "M"));
        romanMappings.push(RomanMapping(900, "CM"));
        romanMappings.push(RomanMapping(500, "D"));
        romanMappings.push(RomanMapping(400, "CD"));
        romanMappings.push(RomanMapping(100, "C"));
        romanMappings.push(RomanMapping(90, "XC"));
        romanMappings.push(RomanMapping(50, "L"));
        romanMappings.push(RomanMapping(40, "XL"));
        romanMappings.push(RomanMapping(10, "X"));
        romanMappings.push(RomanMapping(9, "IX"));
        romanMappings.push(RomanMapping(5, "V"));
        romanMappings.push(RomanMapping(4, "IV"));
        romanMappings.push(RomanMapping(1, "I"));
        
        // 初始化罗马字符到数值的映射
        romanCharValues['I'] = 1;
        romanCharValues['V'] = 5;
        romanCharValues['X'] = 10;
        romanCharValues['L'] = 50;
        romanCharValues['C'] = 100;
        romanCharValues['D'] = 500;
        romanCharValues['M'] = 1000;
    }
    
    /**
     * @dev 整数转罗马数字
     * @param num 输入的整数 (1-3999)
     * @return 罗马数字字符串
     */
    function intToRoman(uint256 num) public pure returns (string memory) {
        require(num >= 1 && num <= 3999, "Number must be between 1 and 3999");
        
        // 定义罗马数字符号和对应的值
        uint256[] memory values = new uint256[](13);
        string[] memory symbols = new string[](13);
        
        values[0] = 1000; symbols[0] = "M";
        values[1] = 900;  symbols[1] = "CM";
        values[2] = 500;  symbols[2] = "D";
        values[3] = 400;  symbols[3] = "CD";
        values[4] = 100;  symbols[4] = "C";
        values[5] = 90;   symbols[5] = "XC";
        values[6] = 50;   symbols[6] = "L";
        values[7] = 40;   symbols[7] = "XL";
        values[8] = 10;   symbols[8] = "X";
        values[9] = 9;    symbols[9] = "IX";
        values[10] = 5;   symbols[10] = "V";
        values[11] = 4;   symbols[11] = "IV";
        values[12] = 1;   symbols[12] = "I";
        
        bytes memory result = new bytes(0);
        uint256 temp = num;
        
        // 贪心算法：从大到小遍历所有符号
        for (uint256 i = 0; i < values.length; i++) {
            while (temp >= values[i]) {
                result = abi.encodePacked(result, symbols[i]);
                temp -= values[i];
            }
        }
        
        return string(result);
    }
    
    /**
     * @dev 罗马数字转整数
     * @param s 罗马数字字符串
     * @return 转换后的整数值
     */
    function romanToInt(string memory s) public view returns (uint256) {
        bytes memory romanBytes = bytes(s);
        uint256 length = romanBytes.length;
        require(length >= 1 && length <= 15, "String length must be between 1 and 15");
        
        uint256 result = 0;
        
        for (uint256 i = 0; i < length; i++) {
            // 验证字符有效性
            require(_isValidRomanChar(romanBytes[i]), "Invalid Roman character");
            
            uint256 currentValue = romanCharValues[romanBytes[i]];
            
            // 检查下一个字符是否存在，并比较当前字符和下一个字符的值
            if (i + 1 < length) {
                require(_isValidRomanChar(romanBytes[i + 1]), "Invalid Roman character");
                uint256 nextValue = romanCharValues[romanBytes[i + 1]];
                
                // 如果当前字符值小于下一个字符值，使用减法规则
                if (currentValue < nextValue) {
                    result += (nextValue - currentValue);
                    i++; // 跳过下一个字符，因为已经处理了
                    continue;
                }
            }
            
            result += currentValue;
        }
        
        // 验证结果在有效范围内
        require(result >= 1 && result <= 3999, "Result must be between 1 and 3999");
        return result;
    }
    
    /**
     * @dev 验证罗马字符是否有效
     * @param c 字符
     * @return 是否有效
     */
    function _isValidRomanChar(bytes1 c) private view returns (bool) {
        return romanCharValues[c] > 0;
    }
    
    /**
     * @dev 验证罗马数字字符串是否有效
     * @param s 罗马数字字符串
     * @return 是否有效
     */
    function isValidRoman(string memory s) public view returns (bool) {
        bytes memory romanBytes = bytes(s);
        if (romanBytes.length == 0 || romanBytes.length > 15) {
            return false;
        }
        
        for (uint256 i = 0; i < romanBytes.length; i++) {
            if (!_isValidRomanChar(romanBytes[i])) {
                return false;
            }
        }
        
        return true;
    }
    
    /**
     * @dev 双向转换测试：整数 → 罗马数字 → 整数
     * @param num 测试的整数
     * @return original 原整数
     * @return roman 转换后的罗马数字
     * @return converted 再转换回的整数
     * @return success 是否成功（应该总是true）
     */
    function roundTripTest(uint256 num) public view returns (
        uint256 original,
        string memory roman,
        uint256 converted,
        bool success
    ) {
        if (num < 1 || num > 3999) {
            return (num, "", 0, false);
        }
        
        try this.intToRoman(num) returns (string memory romanNumeral) {
            try this.romanToInt(romanNumeral) returns (uint256 result) {
                return (num, romanNumeral, result, result == num);
            } catch {
                return (num, romanNumeral, 0, false);
            }
        } catch {
            return (num, "", 0, false);
        }
    }

    /**
     * @dev 获取支持的数值范围
     * @return min 最小值
     * @return max 最大值
     */
    function getSupportedRange() public pure returns (uint256 min, uint256 max) {
        return (1, 3999);
    }
    
    /**
     * @dev 获取支持的罗马字符
     * @return 支持的字符字符串
     */
    function getSupportedCharacters() public pure returns (string memory) {
        return "IVXLCDM";
    }
    
    /**
     * @dev 获取字符对应的数值
     * @param c 罗马字符
     * @return 对应的数值
     */
    function getCharValue(string memory c) public view returns (uint256) {
        bytes memory charBytes = bytes(c);
        require(charBytes.length == 1, "Input must be a single character");
        require(_isValidRomanChar(charBytes[0]), "Invalid Roman character");
        return romanCharValues[charBytes[0]];
    }
}


/**
    5、合并两个有序数组 (Merge Sorted Array)
    题目描述：将两个有序数组合并为一个有序数组。
*/
contract MergeSortedArrays{
    /**
     * @dev 合并两个有序数组
     * @param arr1 第一个有序数组
     * @param arr2 第二个有序数组
     * @return 合并后的有序数组
     */
    function mergeSortedArrays(uint256[] memory arr1, uint256[] memory arr2) 
        public 
        pure 
        returns (uint256[] memory) 
    {
        require(isSorted(arr1), "First array is not sorted");
        require(isSorted(arr2), "Second array is not sorted");

        uint256 n1 = arr1.length;
        uint256 n2 = arr2.length;
        uint256[] memory merged = new uint256[](n1 + n2);
        
        uint256 i = 0; // arr1的指针
        uint256 j = 0; // arr2的指针
        uint256 k = 0; // merged的指针
        
        // 合并两个数组，选择较小的元素
        while (i < n1 && j < n2) {
            if (arr1[i] <= arr2[j]) {
                merged[k] = arr1[i];
                i++;
            } else {
                merged[k] = arr2[j];
                j++;
            }
            k++;
        }
        
        // 复制arr1剩余的元素
        while (i < n1) {
            merged[k] = arr1[i];
            i++;
            k++;
        }
        
        // 复制arr2剩余的元素
        while (j < n2) {
            merged[k] = arr2[j];
            j++;
            k++;
        }

        return merged;
    }
    
    /**
     * @dev 验证数组是否有序
     * @param arr 要验证的数组
     * @return 是否有序
     */
    function isSorted(uint256[] memory arr) public pure returns (bool) {
        for (uint256 i = 1; i < arr.length; i++) {
            if (arr[i] < arr[i - 1]) {
                return false;
            }
        }
        return true;
    }
}

/**
    6、二分查找 (Binary Search)
    题目描述：在一个有序数组中查找目标值。
*/
contract BinarySearch {
    /**
     * @dev 在有序数组中执行二分查找
     * @param arr 已排序的升序数组
     * @param target 要查找的目标值
     * @return 如果找到目标值，返回其索引；否则返回 type(uint256).max
     */
    function binarySearch(uint256[] memory arr, uint256 target) 
        public 
        pure 
        returns (uint256) 
    {
        uint256 left = 0;
        uint256 right = arr.length;
        
        while (left < right) {
            // 防止溢出：使用 left + (right - left) / 2
            uint256 mid = left + (right - left) / 2;
            
            if (arr[mid] == target) {
                return mid; // 找到目标，返回索引
            } else if (arr[mid] < target) {
                left = mid + 1; // 目标在右侧
            } else {
                right = mid; // 目标在左侧
            }
        }
        
        // 未找到目标值
        return type(uint256).max;
    }
}