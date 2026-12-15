---
name: safety
description: Write code that fails safely and loudly. Use when writing or reviewing server code, especially jobs and system tasks.
---

# safety

Code that meets bad data fails in a way someone can see and act on.

- No `!!` in production Kotlin. A failed `!!` shows admin users a null pointer error that tells them nothing. Throw `InvalidState` with what is missing and the id that lets someone find it: `tuitionYear ?: throw InvalidState("Plan has no tuition year", "accountPlanId" to id)`.
- A job fails as a whole when any part of it fails. The failed status is what gets noticed, in the FailedJobs report, so a job never finishes as a success while logging the part that broke. Rethrow with the record's id.
- A reaction that must happen, whose failure someone should look at, is a `Job`. A best-effort one that does nothing where it doesn't apply, such as telling a teammate their email bounced, is a `Signal`.
- Bound every query to the records in hand or a date. Never load a table's whole history, such as every failed job ever written.
- A timeout, limit or batch size states why it differs from the default, or uses the default.
- Bad config throws; it never quietly does nothing.
- A function takes the values it reads, not the whole `AccountWrapper` they come from: the plan status, the current plan's tailored plan type, the enrolments for a year. Its signature then says what it depends on, it can't quietly read anything else, and its test passes those values instead of simulating an account. Keep the wrapper only when the values would make too many parameters to read well.
