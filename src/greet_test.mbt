// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
struct BracketFormatter {}

///|
impl @CHANGE-ME.Formatter for BracketFormatter with fn format(
  _self,
  prefix,
  name,
) {
  "[\{prefix}] \{name.to_owned()}"
}

///|
test "it greets with preset, record, and flat override" {
  assert_eq(@CHANGE-ME.greet("moonbit"), "hello, moonbit")
  let cfg = @CHANGE-ME.Config::new(prefix="hi")
  assert_eq(@CHANGE-ME.greet("moonbit", config=cfg), "hi, moonbit")
  assert_eq(
    @CHANGE-ME.greet("moonbit", config=cfg, prefix="hey"),
    "hey, moonbit",
  )
}

///|
test "custom formatter replaces built-in formatter" {
  let custom = BracketFormatter::{ }
  assert_eq(@CHANGE-ME.greet("moonbit", formatter=custom), "[hello] moonbit")
}
