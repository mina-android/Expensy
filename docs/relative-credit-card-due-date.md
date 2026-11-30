# Proposal: relative credit card payment deadlines

Status: design and calculation prototype; not yet integrated into the application.

## Motivation

Some banks calculate the payment deadline as a number of calendar days after the statement closes. For example, a card closing on day 13 may have 25 days to pay, while another closing on day 28 may have 27 days. The existing fixed monthly due day cannot represent this across months of different lengths.

## Proposed behavior

- Keep the existing fixed due day mode and its behavior for existing accounts.
- Offer an optional "Days after statement closing" mode, requiring a statement closing day and a positive number of calendar days. Validate the supported range with the maintainer.
- Clamp the configured closing day to the last day of the statement month, then add calendar days, without using elapsed 24-hour intervals.
- Calculate each statement's deadline independently, including cases where two statement deadlines fall within the same calendar month.
- Use the same due date in statements, reminders, calendar and account summaries. Early reminders should be calculated relative to that statement's due date.
- Consider an explicit statement-level due date override for bank holidays or a different deadline printed on the statement. Do not infer bank-specific business-day rules.
- Retain the existing stored fixed due day for existing cards. A nullable relative-days field in the account model and database is a candidate design; confirm migration and backup compatibility before integrating.
- Update localized labels, validation, Drift generated code, migration, account serialization, backup/restore, statement logic and all reminder consumers together.

## Acceptance criteria

- Existing accounts continue to work without configuration changes.
- Closing 2026-11-13 plus 25 days gives 2026-12-08.
- Closing 2026-11-28 plus 27 days gives 2026-12-25.
- Closing 2027-01-28 plus 27 days gives 2027-02-24.
- Closing on day 31 in February uses the actual last day in leap and non-leap years.
- Date arithmetic works across December/January and daylight-saving changes.
- Reminders use the actual deadline; tests include short months, year changes and existing fixed-mode accounts.

## Current scope

This branch proposes the design and includes an isolated calendar calculation helper with unit tests. It does not modify production UI, persistence, reminders, or statements. Flutter tests have not been run here. Discuss the schema and behavior with the maintainer before implementing the remaining changes.
