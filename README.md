# StackPay — STX Payroll Contract

A simple Clarity smart contract for managing payroll on the Stacks blockchain.  
Provides basic employer/admin controls to add/remove employees, fund payroll, and pay employees on a block-interval schedule.

## Features
- Add / remove employees (principal, salary, interval)
- Pay individual employees or batch-pay a list
- Read-only helpers: get-admin, get-balance, get-employee, is-admin, employee-count
- Safety checks for admin-only actions, payment intervals, and contract balance

## Project layout
- contracts/stackpay.clar — main Clarity contract
- tests/ — Clarinet tests (if present)
- README.md — this file

## Prerequisites
- Node.js (for project tooling)
- Clarinet (recommended for local testing) — see https://github.com/hirosystems/clarinet
- A Stacks wallet / testnet account to interact with deployed contract (for testnet/mainnet use)

## Quick start (local testing)
1. Install Clarinet (follow official docs).
2. From repository root:
   - Run tests:
     ```
     clarinet test
     ```
   - Open an interactive console to call/read contract functions:
     ```
     clarinet console
     ```

## Contract API (public functions)
- add-employee (employee: principal, salary: uint, interval: uint) — admin only
- remove-employee (employee: principal) — admin only
- transfer-admin (new-admin: principal) — admin only
- fund-payroll () — deposit STX (handled by transaction value)
- pay-employee (employee: principal) — pay a single employee if interval passed
- pay-all (list-of-employees: (list N principal)) — admin only
Read-only:
- get-admin () => principal
- get-balance () => uint (contract STX balance)
- get-employee (employee: principal) => optional employee tuple
- is-admin () => bool
- employee-count () => uint

## Example Clarity calls (conceptual)
- Add employee
  ```
  (contract-call? .stackpay add-employee 'SZ2... 1000000u 120u)
  ```
- Pay employee
  ```
  (contract-call? .stackpay pay-employee 'SZ2...)
  ```
Note: actual invocation via Clarinet/SDK requires proper CLI/SDK syntax and signing.

## Deployment
- For local dev use Clarinet localnet.
- For testnet/mainnet, use your preferred CI or deployment tool (Stacks CLI / third-party tooling). Ensure the deploying principal funds the contract and that the `admin` data-var is set appropriately.

## Security & Notes
- All admin-restricted functions assert tx-sender equals the stored admin principal.
- Contract assumes transfers are performed from the contract's balance (use as-contract when transferring STX).
- Do not attempt complex string manipulation with principals inside Clarity; format/display principals in the frontend.
- Keep salary values in micro-STX (uint).

## Contributing
- Open issues and PRs are welcome. Provide tests for behavior changes.
- Run `clarinet test` before submitting changes.
