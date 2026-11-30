# Proposal: dual-currency credit cards

Status: design proposal only; no change to production balances or database.

## Motivation

In the Dominican Republic and other markets, one physical credit card may have separately billed balances in a local currency and USD. Modeling them as two unrelated cards duplicates metadata, reminders and potentially the credit limit.

## Proposed user experience

- Add multiple currencies to one logical credit card, for example DOP and USD.
- Display each currency's outstanding balance, statement balance, payments and available credit.
- Preserve a single card identity and shared closing/payment settings where the bank uses the same cycle; support per-currency settings only if needed.
- Allow independent limits or a shared limit denominated in an explicit base currency.
- Require the user to choose the transaction or payment currency. For cross-currency payments record both amounts, the actual exchange rate, and any fees; never assume parity or silently use the latest exchange rate for historical transactions.

## Candidate data model (subject to maintainer approval)

The existing Account has a single currency, balance and credit limit. Prefer preserving account-level currency-specific ledgers initially and adding an optional logical card grouping rather than changing the meaning of historical transaction amounts. A group can own shared metadata and a shared limit policy. Each currency ledger maintains its own balances and statements. Existing accounts remain ungrouped unless a user explicitly links them.

A shared limit is not the sum of independent limits. If conversion rates are unavailable, show the shared available limit as unavailable rather than guessing. Use an explicit, documented valuation rate policy and keep the original currency amounts intact. Group presentation must not create a second liability in totals.

## Financial invariants and acceptance criteria

- A purchase in USD increases only the USD liability; a purchase in DOP increases only the DOP liability.
- Refunds and payments affect the selected ledger, with the original amount preserved.
- Paying a card is a transfer, not an extra expense. Cross-currency settlement preserves both sides and any fees.
- Net worth and reports count each underlying liability once.
- Shared limits are counted once; independent limits remain independent.
- Existing single-currency accounts, transaction history, backups and exports remain compatible.
- Statements, reminders, deletion, grouping/ungrouping, backup/restore and migrations receive regression tests.
- No dependency on adding DOP in this PR: tests may use two currencies already supported by upstream.

## Current scope

Design only. The maintainer should agree on grouping, limit policies, statements and migration strategy before implementation. This proposal intentionally does not modify financial calculations or the database schema.
