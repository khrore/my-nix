<!-- markdownlint-disable MD013 -->

# SOLID

## Problem

A unit changes for unrelated reasons, new variants require central edits, or callers depend on broad concrete details.

## Forces

- Cohesion keeps code testable.
- Contracts should be stable where variants exist.
- Interfaces should expose only what callers need.
- Policy should not import volatile infrastructure details.

## When to Use

- A module mixes policy, orchestration, validation, and I/O.
- A switch grows for every provider or mode.
- Adapters or implementations cannot be substituted cleanly.
- A high-level workflow constructs SDK clients or reads host paths directly.

## When Not to Use

- There is one simple concrete implementation and no test or volatility boundary.
- Splitting the code would scatter a cohesive concept.
- A registry would hide direct, readable control flow.

## Implementation Shape

- Identify the actor or reason-to-change for each unit.
- Define the smallest contract at the policy boundary.
- Move concrete tooling to outer assembly code.
- Add variants by adding implementations, not editing unrelated policy.

## Pressure Example

```rust
fn run_report(job: &ReportJob) -> Result<(), ReportError> {
    let rows = load_rows()?;
    match job.format {
        Format::Csv => {
            let store = LocalStore::new("/var/reports");
            store.save(&job.path, &render_csv(&rows)?)
        }
        Format::Pdf => {
            let pdf = PdfSdk::from_env()?;
            pdf.render_and_upload(&job.path, &rows)
        }
    }
}
```

## Possible Refactoring

```rust
trait ReportRenderer {
    fn render(&self, rows: &[Row]) -> Result<Vec<u8>, ReportError>;
}

trait ReportStore {
    fn save(&self, path: &Path, bytes: &[u8]) -> Result<(), ReportError>;
}

fn run_report(
    path: &Path,
    rows: &[Row],
    renderer: &impl ReportRenderer,
    store: &impl ReportStore,
) -> Result<(), ReportError> {
    let bytes = renderer.render(rows)?;
    store.save(path, &bytes)
}
```

## Tests

- Contract test each renderer with the same rows and expected report metadata.
- Verify `run_report` does not construct filesystem or SDK dependencies.
- Add one selection test where outer assembly chooses the renderer.

## Misuse Signals

- Interfaces with one implementation and no boundary.
- A plugin system for two stable cases.
- Tiny cohesive functions split only to satisfy labels.
