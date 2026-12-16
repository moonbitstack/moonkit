// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
pub fn greeting_length_monotone(
  prefix_len : Int32,
  name_len : Int32,
) -> Int32 where {
  proof_require: prefix_len >= 0 &&
  name_len >= 0 &&
  prefix_len <= 100000 &&
  name_len <= 100000,
  proof_ensure: res => {
    res >= prefix_len + name_len && res == prefix_len + 2 + name_len
  },
} {
  prefix_len + 2 + name_len
}

///|
test "laws smoke" {
  assert_eq(greeting_length_monotone(5, 7), 14)
}
