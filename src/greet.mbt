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
/// Resolve a base `Config` against flat overrides using `@moonknob` precedence.
#callsite(autofill(loc))
pub fn Config::resolve(
  config~ : Config = config,
  prefix? : String,
  wins~ : @moonknob.Wins = Extra,
  clash~ : @moonknob.OnClash[Config] = Ignore,
  loc~ : SourceLoc,
) -> Config {
  let names : Array[String] = []
  let next_prefix = match prefix {
    Some(v) => {
      names.push("prefix")
      match wins {
        Extra => v
        Base => config.prefix
      }
    }
    None => config.prefix
  }
  let merged : Config = { prefix: next_prefix, }
  clash.settle(
    config,
    merged,
    names,
    "Config::resolve: config and prefix",
    loc~,
  )
}

///|
/// Read a config field by key (`cfg["prefix"]`).
#alias("_[_]")
pub fn Config::get(self : Config, key : String) -> String? {
  if key == "prefix" {
    Some(self.prefix)
  } else {
    None
  }
}

///|
/// Scoped resource demonstrating `defer`-backed deterministic teardown.
pub struct GreetSession {
  config : Config
  mut closed : Bool
}

///|
pub fn GreetSession::open(config~ : Config = config) -> GreetSession {
  { config, closed: false, }
}

///|
pub fn GreetSession::close(self : GreetSession) -> Unit {
  self.closed = true
}

///|
#callsite(autofill(loc))
pub fn[R] with_session(
  config~ : Config = config,
  f : (GreetSession) -> R raise,
  loc~ : SourceLoc,
) -> R raise {
  ignore(loc)
  let session = GreetSession::open(config~)
  defer session.close()
  f(session)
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
#callsite(autofill(loc))
pub fn greet(
  name : StringView,
  config~ : Config = config,
  prefix? : String,
  formatter? : &Formatter,
  loc~ : SourceLoc,
) -> String {
  ignore(loc)
  let effective_prefix = match prefix {
    Some(p) => p
    None => config.prefix
  }
  match formatter {
    Some(f) => f.format(effective_prefix, name)
    None => Formatter::format(DefaultFormatter::{ }, effective_prefix, name)
  }
}
