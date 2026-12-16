// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
test "bench greet" (b : @bench.T) {
  b.bench(fn() { b.keep(@CHANGE-ME.greet("world")) })
}
