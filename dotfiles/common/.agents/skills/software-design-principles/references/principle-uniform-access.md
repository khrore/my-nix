<!-- markdownlint-disable MD013 -->

# Uniform Access

## Problem

Callers must care whether a value is stored, computed, fetched, generated, or cached.

## Forces

- Stable calling patterns reduce churn as implementations evolve.
- Similar capabilities should be accessed similarly.
- Expensive or side-effectful access still needs clear naming.

## When to Use

- Some settings are fields while related settings require service calls.
- A cached value and computed value have incompatible APIs.
- Callers branch on storage details.
- Implementation changes force broad call-site rewrites.

## When Not to Use

- Hiding expensive remote calls behind property-like access.
- Pretending mutating operations are reads.
- Flattening genuinely different capabilities into one vague method.

## Implementation Shape

- Expose a consistent method or command shape for similar capabilities.
- Hide incidental storage and computation details.
- Keep cost and side effects visible in names when relevant.

## Pressure Example

```rust
async fn connect(config: &Config, store: &ConfigStore) -> Result<Client, ConfigError> {
    let timeout = config.timeout;
    let retries = config.retry_policy().max_retries;
    let region = store.fetch_region().await?;
    Ok(Client::new(timeout, retries, region))
}
```

## Possible Refactoring

```rust
trait RuntimeConfig {
    fn timeout(&self) -> Duration;
    fn max_retries(&self) -> u32;
    async fn fetch_region(&self) -> Result<String, ConfigError>;
}

async fn connect(config: &impl RuntimeConfig) -> Result<Client, ConfigError> {
    let region = config.fetch_region().await?;
    Ok(Client::new(config.timeout(), config.max_retries(), region))
}
```

## Tests

- Callers do not branch on where config values come from.
- Stored and computed values follow the same access contract.
- Remote or async access remains explicit.

## Misuse Signals

- Masking remote calls as cheap fields.
- One generic accessor that erases types.
- Uniformity that hides important failure modes.
