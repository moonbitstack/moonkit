// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
/// Open formatting seam so callers can replace the built-in greeting format
/// without touching this package.
pub(open) trait Formatter {
  fn format(Self, prefix : String, name : StringView) -> String
}

///|
/// Built-in default formatter implementing `Formatter`.
#derive(Debug, Eq, Default)
pub(all) struct DefaultFormatter {}

///|
pub impl Formatter for DefaultFormatter with fn format(_self, prefix, name) {
  "\{prefix}, \{name.to_owned()}"
}

///|
/// Configuration record for greeting behavior.
///
/// Precedence: `config` preset < `config=` record < flat optional override (`prefix?`).
#derive(Debug, Eq, Compare, Hash, Default, ToJson, FromJson)
pub(all) struct Config {
  prefix : String
}

///|
/// Default configuration preset.
pub let config : Config = { prefix: "hello", }

///|
/// Construct a `Config` with optional field overrides.
pub fn Config::new(prefix~ : String = config.prefix) -> Config {
  { prefix, }
}

///|
/// Pure greeting helper suitable for `#proof_pure` formal invariants.
#proof_pure
pub fn greeting_length(prefix_len : Int32, name_len : Int32) -> Int32 {
  prefix_len + 2 + name_len
}

///|
/// Format a greeting using `config` preset < `config=` record < flat `prefix?`,
/// rendered through the open `formatter` seam.
pub fn greet(
  name : StringView,
  config~ : Config = config,
  prefix? : String,
  formatter? : &Formatter,
) -> String {
  let effective_prefix = match prefix {
    Some(p) => p
    None => config.prefix
  }
  match formatter {
    Some(f) => f.format(effective_prefix, name)
    None => Formatter::format(DefaultFormatter::{ }, effective_prefix, name)
  }
}
