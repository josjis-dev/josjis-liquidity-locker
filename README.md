JosJis Liquidity Locker

A decentralized liquidity locking protocol for the JosJis ecosystem on Polygon.

JosJis Liquidity Locker is designed to provide transparent, time-based locking of Uniswap V4 liquidity positions through smart contracts.

Our goal is to strengthen community trust through transparent on-chain liquidity locking.

Overview

- Project: JosJis Liquidity Locker
- Blockchain: Polygon
- DEX: Uniswap V4
- Asset: Uniswap V4 Position NFT
- Default Lock Duration: 7 days
- Upgradeable: No
- Open Source: Yes

Key Features

- Time-based liquidity position locking.
- On-chain lock records.
- Fixed lock duration.
- Original depositor receives the position NFT after expiration.
- No administrator withdrawal function.
- Non-upgradeable smart contract architecture.
- Transparent transactions verifiable on PolygonScan.

How It Works

1. Connect a wallet holding a supported Uniswap V4 liquidity position.
2. Approve the Position NFT for the locker contract.
3. Deposit the NFT into JosJis Liquidity Locker.
4. The smart contract records the depositor and unlock timestamp.
5. The position remains locked for the specified duration.
6. After expiration, the NFT can be returned to its original depositor.

Network

Polygon Mainnet

Chain ID: "137"

Technology Stack

- Solidity
- OpenZeppelin Contracts
- Uniswap V4
- Polygon Network

Security

Security is a priority in the development of JosJis Liquidity Locker.

The intended architecture includes:

- No proxy or upgrade mechanism.
- No administrator withdrawal function.
- Restricted NFT acceptance.
- Reentrancy protection.
- On-chain lock duration enforcement.

Important: This project is under development. The smart contract has not yet completed independent security auditing. Do not deposit valuable liquidity positions until testing and security reviews are complete.

Transparency

All deployed contracts, transactions, and lock records will be publicly verifiable through PolygonScan.

Official Links

- Website: https://josjis-dev.github.io/josjis-liquidity-locker/
- GitHub: https://github.com/josjis-dev/josjis-liquidity-locker
- Main Website: https://josjis-dev.github.io/josjis/

License

MIT License.

---

JosJis Liquidity Locker

One token. One community. Many possibilities.
