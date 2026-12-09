
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * JosJis Liquidity Locker
 *
 * A non-upgradeable, fixed-duration locker for the
 * JosJis JJS/USDT0 Uniswap V4 position NFT on Polygon.
 *
 * Features:
 * - Fixed seven-day locking period.
 * - Accepts only the configured Uniswap V4 PositionManager.
 * - Accepts only the configured JJS/USDT0 pool.
 * - Returns the NFT to its original depositor after expiry.
 * - No owner, administrator, or emergency withdrawal.
 *
 * IMPORTANT:
 * This contract has not been audited.
 */

interface IERC721 {
    function ownerOf(uint256 tokenId) external view returns (address);

    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) external;

    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) external;
}

interface IERC721Receiver {
    function onERC721Received(
        address operator,
        address from,
        uint256 tokenId,
        bytes calldata data
    ) external returns (bytes4);
}

interface IUniswapV4PositionManager is IERC721 {
    struct PoolKey {
        address currency0;
        address currency1;
        uint24 fee;
        int24 tickSpacing;
        address hooks;
    }

    function getPoolAndPositionInfo(
        uint256 tokenId
    ) external view returns (
        PoolKey memory poolKey,
        uint256 positionInfo
    );

    function getPositionLiquidity(
        uint256 tokenId
    ) external view returns (uint128 liquidity);
}

contract JosJisLiquidityLocker is IERC721Receiver {

    // --------------------------------------------------
    // Configuration
    // --------------------------------------------------

    uint256 public constant LOCK_DURATION = 7 days;

    address public constant POSITION_MANAGER =
        0x1Ec2EbF4F37E7363FdFE3551602425aF0B3cEEF9;

    bytes32 public constant JJS_USDT0_POOL_ID =
        0x7bbe48850b54f72c3356f62ef1f2f9edde13d317649c46d6aa94a45c4b89a6aa;

    bytes4 private constant ERC721_RECEIVED =
        IERC721Receiver.onERC721Received.selector;


    // --------------------------------------------------
    // Data Structures
    // --------------------------------------------------

    struct LockInfo {
        address depositor;
        uint64 unlockTime;
        bool locked;
    }

    mapping(uint256 => LockInfo) public locks;

    uint256 private pendingTokenId;
    address private pendingDepositor;

    bool private entered;


    // --------------------------------------------------
    // Events
    // --------------------------------------------------

    event PositionLocked(
        uint256 indexed tokenId,
        address indexed depositor,
        uint256 unlockTime
    );

    event PositionUnlocked(
        uint256 indexed tokenId,
        address indexed depositor
    );


    // --------------------------------------------------
    // Errors
    // --------------------------------------------------

    error InvalidPositionManager();
    error InvalidDepositor();
    error InvalidTokenId();
    error PositionAlreadyLocked();
    error PositionNotLocked();
    error PositionNotExpired();
    error NotOriginalDepositor();
    error InvalidNFTTransfer();
    error InvalidPool();
    error NoLiquidity();
    error ReentrantCall();


    // --------------------------------------------------
    // Reentrancy Protection
    // --------------------------------------------------

    modifier nonReentrant() {
        if (entered) revert ReentrantCall();

        entered = true;
        _;

        entered = false;
    }


    // --------------------------------------------------
    // Lock Position
    // --------------------------------------------------

    function lockPosition(
        uint256 tokenId
    ) external nonReentrant {

        if (tokenId == 0) revert InvalidTokenId();

        if (msg.sender == address(0)) {
            revert InvalidDepositor();
        }

        if (locks[tokenId].locked) {
            revert PositionAlreadyLocked();
        }

        if (pendingDepositor != address(0)) {
            revert InvalidNFTTransfer();
        }

        pendingTokenId = tokenId;
        pendingDepositor = msg.sender;

        IERC721(POSITION_MANAGER).safeTransferFrom(
            msg.sender,
            address(this),
            tokenId
        );

        if (pendingDepositor != address(0)) {
            revert InvalidNFTTransfer();
        }

        if (!locks[tokenId].locked) {
            revert InvalidNFTTransfer();
        }
    }


    // --------------------------------------------------
    // NFT Receiver
    // --------------------------------------------------

    function onERC721Received(
        address operator,
        address from,
        uint256 tokenId,
        bytes calldata
    ) external override returns (bytes4) {

        if (msg.sender != POSITION_MANAGER) {
            revert InvalidPositionManager();
        }

        if (operator != address(this)) {
            revert InvalidNFTTransfer();
        }

        if (
            pendingDepositor == address(0) ||
            from != pendingDepositor ||
            tokenId != pendingTokenId
        ) {
            revert InvalidNFTTransfer();
        }

        if (locks[tokenId].locked) {
            revert PositionAlreadyLocked();
        }

        _validatePosition(tokenId);

        uint64 unlockTime = uint64(
            block.timestamp + LOCK_DURATION
        );

        locks[tokenId] = LockInfo({
            depositor: from,
            unlockTime: unlockTime,
            locked: true
        });

        pendingTokenId = 0;
        pendingDepositor = address(0);

        emit PositionLocked(
            tokenId,
            from,
            unlockTime
        );

        return ERC721_RECEIVED;
    }


    // --------------------------------------------------
    // Validate Uniswap V4 Position
    // --------------------------------------------------

    function _validatePosition(
        uint256 tokenId
    ) internal view {

        (
            IUniswapV4PositionManager.PoolKey memory poolKey,
        ) = IUniswapV4PositionManager(POSITION_MANAGER)
            .getPoolAndPositionInfo(tokenId);

        bytes32 actualPoolId = keccak256(
            abi.encode(poolKey)
        );

        if (actualPoolId != JJS_USDT0_POOL_ID) {
            revert InvalidPool();
        }

        uint128 liquidity =
            IUniswapV4PositionManager(POSITION_MANAGER)
                .getPositionLiquidity(tokenId);

        if (liquidity == 0) {
            revert NoLiquidity();
        }
    }


    // --------------------------------------------------
    // Unlock Position
    // --------------------------------------------------

    function unlockPosition(
        uint256 tokenId
    ) external nonReentrant {

        LockInfo memory lockInfo = locks[tokenId];

        if (!lockInfo.locked) {
            revert PositionNotLocked();
        }

        if (msg.sender != lockInfo.depositor) {
            revert NotOriginalDepositor();
        }

        if (block.timestamp < lockInfo.unlockTime) {
            revert PositionNotExpired();
        }

        delete locks[tokenId];

        IERC721(POSITION_MANAGER).transferFrom(
            address(this),
            lockInfo.depositor,
            tokenId
        );

        emit PositionUnlocked(
            tokenId,
            lockInfo.depositor
        );
    }


    // --------------------------------------------------
    // Read Lock Information
    // --------------------------------------------------

    function getLockInfo(
        uint256 tokenId
    ) external view returns (
        address depositor,
        uint256 unlockTime,
        bool locked,
        uint256 remainingTime
    ) {

        LockInfo memory lockInfo = locks[tokenId];

        depositor = lockInfo.depositor;
        unlockTime = lockInfo.unlockTime;
        locked = lockInfo.locked;

        if (
            locked &&
            block.timestamp < unlockTime
        ) {
            remainingTime = unlockTime - block.timestamp;
        } else {
            remainingTime = 0;
        }
    }
}
