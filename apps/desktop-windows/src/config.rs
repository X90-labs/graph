//! Runtime configuration read from the process environment.
//!
//! Nothing here opens a connection. The desktop shell must start when Docker,
//! the database, the network, and every backend service are unavailable.

const DEFAULT_API_BASE_URL: &str = "http://127.0.0.1:8080";

/// Settings reserved for later features. Clients talk only to the public API
/// (`services/api`); they never call the engine or the AI service.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Config {
    pub api_base_url: String,
}

impl Config {
    pub fn from_env() -> Self {
        Self::from_lookup(|name| std::env::var(name).ok())
    }

    /// Builds a configuration from any variable source, which keeps the logic
    /// testable without mutating the process environment.
    pub fn from_lookup(lookup: impl Fn(&str) -> Option<String>) -> Self {
        let api_base_url = lookup("API_BASE_URL")
            .map(|value| value.trim().to_owned())
            .filter(|value| !value.is_empty())
            .unwrap_or_else(|| DEFAULT_API_BASE_URL.to_owned());
        Self { api_base_url }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn default_points_at_the_native_loopback_api() {
        assert_eq!(
            Config::from_lookup(|_| None).api_base_url,
            "http://127.0.0.1:8080"
        );
    }

    #[test]
    fn environment_value_overrides_the_default() {
        let config = Config::from_lookup(|name| match name {
            "API_BASE_URL" => Some("http://127.0.0.1:8088".to_owned()),
            _ => None,
        });
        assert_eq!(config.api_base_url, "http://127.0.0.1:8088");
    }

    #[test]
    fn blank_value_falls_back_to_the_default() {
        assert_eq!(
            Config::from_lookup(|_| Some("   ".to_owned())).api_base_url,
            "http://127.0.0.1:8080"
        );
    }
}
