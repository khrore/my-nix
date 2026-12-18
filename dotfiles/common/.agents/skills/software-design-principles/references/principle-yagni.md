<!-- markdownlint-disable MD013 -->

# YAGNI

## Problem

A proposed change adds behavior for a hypothetical future need. YAGNI (You Aren't Gonna Need It) asks whether to
build that capability at all. KISS asks how simply to build what remains.

## Forces

- Every option adds behavior to explain, test, and maintain.
- Once callers depend on an option, removing it can require a migration.
- A second real use case often reveals different needs than the ones anticipated.

## When to Use

- A new parameter has only one intended value.
- A proposed configuration flag, plugin hook, or data field has no current consumer.
- The only reason for an abstraction is that another implementation might appear later.

## When Not to Use

- An existing contract requires the behavior, even if its callers are outside the repository.
- A safeguard addresses a concrete failure, security risk, or data loss scenario.
- A refactoring makes the current code easier to understand, test, or change.

## Implementation Shape

- Ask what would break or remain unsolved if the proposed capability were omitted.
- Implement the required behavior directly. Use existing extension points without inventing new ones.
- Revisit the decision when a real caller or requirement introduces variation.

## Pressure Example

A new internal report must download as CSV. The draft adds JSON and a format selector in case another team wants them.

```rust
enum Format {
    Csv,
    Json,
}

fn download_report(rows: &[Row], format: Format) -> Result<(), ReportError> {
    let (name, body) = match format {
        Format::Csv => ("report.csv", encode_csv(rows)?),
        Format::Json => ("report.json", encode_json(rows)?),
    };
    download(name, body)
}
```

## Possible Refactoring

```rust
fn download_report(rows: &[Row]) -> Result<(), ReportError> {
    download("report.csv", encode_csv(rows)?)
}
```

If a published API already promises JSON, keep that support. Removing it would be a contract change.

## Tests

- Verify the filename and CSV content, including fields that need quoting.
- Verify that an encoding failure does not start a download.

## Misuse Signals

- Treating a missing local caller as proof that a public feature is unused.
- Deferring necessary validation or tests because the failure has not happened yet.
- Implementing a speculative feature behind a disabled flag and calling it deferred.
