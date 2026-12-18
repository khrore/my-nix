<!-- markdownlint-disable MD013 -->

# Principle of Least Astonishment

## Problem

Names, defaults, flags, config keys, syntax, or side effects violate local expectations.

## Forces

- Predictable interfaces reduce documentation burden.
- Similar shapes should mean similar things.
- Risky behavior should be explicit.

## When to Use

- A `--check` flag writes files.
- A default depends silently on cwd or env vars.
- Similar config keys have different semantics.
- An operation name understates blast radius.

## When Not to Use

- A stable public API needs a migration path before renaming.
- Unusual behavior is required by an external standard.
- A local convention intentionally differs and is documented.

## Implementation Shape

- Align names with actual behavior.
- Make risky behavior opt in.
- Surface hidden context.
- Keep CLI help, schemas, docs, and generated outputs synchronized.

## Pressure Example

```rust
fn run_format(flag: &str, path: &Path) -> io::Result<ExitCode> {
    match flag {
        "--check" | "--write" => {
            format_in_place(path)?;
            Ok(ExitCode::SUCCESS)
        }
        _ => Err(io::ErrorKind::InvalidInput.into()),
    }
}
```

## Possible Refactoring

```rust
fn run_format(flag: &str, path: &Path) -> io::Result<ExitCode> {
    match flag {
        "--check" if !is_formatted(path)? => Ok(ExitCode::FAILURE),
        "--check" => Ok(ExitCode::SUCCESS),
        "--write" => {
            format_in_place(path)?;
            Ok(ExitCode::SUCCESS)
        }
        _ => Err(io::ErrorKind::InvalidInput.into()),
    }
}
```

## Tests

- `--check` leaves files unchanged and returns a nonzero exit code on differences.
- `--write` changes files when formatting is needed.
- Help text documents the distinction.

## Misuse Signals

- Renaming public APIs without compatibility.
- Hiding required unusual behavior.
- Changing defaults without migration notes.
