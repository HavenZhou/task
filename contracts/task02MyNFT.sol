// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title Task02MyNFT
 * @dev 一个符合ERC721标准的NFT合约
 * @author Your Name
 */
contract TaskForMyNFTest is ERC721, Ownable {
    // 用于生成唯一token ID的计数器
    uint256 private _tokenIds;
    
    // 存储每个token的URI
    mapping(uint256 => string) private _tokenURIs;
    
    // 存储每个地址拥有的token ID列表
    mapping(address => uint256[]) private _ownedTokens;
    
    // 事件：当NFT被铸造时触发
    event NFTMinted(address indexed to, uint256 indexed tokenId, string tokenURI);
    
    /**
     * @dev 构造函数，设置NFT的名称和符号
     * @param name NFT集合的名称
     * @param symbol NFT集合的符号
     */
    constructor(
        string memory name,
        string memory symbol
    ) ERC721(name, symbol) Ownable(msg.sender) {}
    
    /**
     * @dev 铸造NFT函数
     * @param recipient NFT接收者的地址
     * @param tokenURI 元数据的IPFS链接
     * @return 新铸造的token ID
     */
    function mintNFT(address recipient, string memory tokenURI) 
        public 
        returns (uint256) 
    {
        require(recipient != address(0), "Invalid recipient address");
        require(bytes(tokenURI).length > 0, "Token URI cannot be empty");
        
        // 生成新的token ID
        _tokenIds++;
        uint256 newTokenId = _tokenIds;
        
        // 铸造NFT给接收者
        _mint(recipient, newTokenId);
        
        // 设置token URI
        _tokenURIs[newTokenId] = tokenURI;
        
        // 记录拥有的token
        _ownedTokens[recipient].push(newTokenId);
        
        // 触发事件
        emit NFTMinted(recipient, newTokenId, tokenURI);
        
        return newTokenId;
    }
    
    /**
     * @dev 批量铸造NFT
     * @param recipient NFT接收者的地址
     * @param tokenURIs 元数据IPFS链接数组
     * @return 新铸造的token ID数组
     */
    function batchMintNFT(address recipient, string[] memory tokenURIs) 
        public 
        returns (uint256[] memory) 
    {
        require(recipient != address(0), "Invalid recipient address");
        require(tokenURIs.length > 0, "Token URIs array cannot be empty");
        
        uint256[] memory newTokenIds = new uint256[](tokenURIs.length);
        
        for (uint256 i = 0; i < tokenURIs.length; i++) {
            newTokenIds[i] = mintNFT(recipient, tokenURIs[i]);
        }
        
        return newTokenIds;
    }
    
    /**
     * @dev 获取指定地址拥有的所有token ID
     * @param owner 要查询的地址
     * @return 该地址拥有的token ID数组
     */
    function getTokensOfOwner(address owner) 
        public 
        view 
        returns (uint256[] memory) 
    {
        return _ownedTokens[owner];
    }
    
    /**
     * @dev 获取指定token的URI
     * @param tokenId token ID
     * @return token的URI
     */
    function tokenURI(uint256 tokenId) 
        public 
        view 
        virtual 
        override 
        returns (string memory) 
    {
        require(ownerOf(tokenId) != address(0), "Token does not exist");
        return _tokenURIs[tokenId];
    }
    
    /**
     * @dev 获取当前已铸造的NFT总数
     * @return 已铸造的NFT总数
     */
    function totalSupply() public view returns (uint256) {
        return _tokenIds;
    }
    
    /**
     * @dev 获取下一个要铸造的token ID
     * @return 下一个token ID
     */
    function getNextTokenId() public view returns (uint256) {
        return _tokenIds + 1;
    }
}
