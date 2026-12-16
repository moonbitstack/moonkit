// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
priv suberror SessionBoom

///|
test "Config::resolve, bracket lookup, and with_session defer cleanup" {
  let cfg = Config::resolve(prefix="hi")
  assert_eq(cfg["prefix"], Some("hi"))
  assert_eq(cfg["missing"], None)
  let base_cfg = Config::resolve(config=cfg, prefix="yo", wins=Base)
  assert_eq(base_cfg["prefix"], Some("hi"))

  let mut seen : GreetSession? = None
  let thrown = try {
    let _ : Unit = with_session(config=cfg, fn(s) raise {
      seen = Some(s)
      raise SessionBoom
    })
    false
  } catch {
    SessionBoom => true
    _ => false
  }
  assert_true(thrown)
  assert_true(seen.unwrap().closed)
}
