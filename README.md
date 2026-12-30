# fmt for Buck2

Use [fmt 12.2.1](https://github.com/fmtlib/fmt/tree/12.2.1) in a Buckmod workspace.
The first three version components identify the upstream release. The fourth
identifies the revision of these Buck2 rules.

```sh
./buckmod add buckmod/fmt@12.2.1.1 --yes
```

Choose a target from the [upstream library targets](https://github.com/fmtlib/fmt/blob/12.2.1/CMakeLists.txt#L287-L426).

| Buck2 label | Upstream target | Consumer |
| --- | --- | --- |
| `fmt//:fmt` | `fmt::fmt` | Include `<fmt/format.h>` and link the compiled library. |
| `fmt//:fmt-header-only` | `fmt::fmt-header-only` | Include headers with `FMT_HEADER_ONLY=1` supplied by the target. |
| `fmt//:fmt-module` | `fmt::fmt-module` | Write `import fmt;` with C++20 or later. |
| `fmt//:fmt-c` | `fmt::fmt-c` | Include `<fmt/fmt-c.h>` from C11. The static wrapper links the compiled C++ library. |

For example, use the module with the [Buckmod fork of Buck2](https://github.com/buckmod/buck2).

```python
cxx_module_binary(
    name = "app",
    srcs = ["main.cc"],
    deps = ["fmt//:fmt-module"],
)
```

```cpp
import fmt;

int main() {
    fmt::print("The answer is {}.\n", 42);
}
```

## Build behavior

The Registry distributes the adapter. Buck2 fetches the upstream source archive
on demand, verifies its SHA-256 digest and builds the selected targets with the
consumer's toolchain. The adapter uses the upstream default OS support. On Linux
with default symbol visibility, the executable's `link_style` selects static or
shared linking for `fmt//:fmt`. The adapter does not implement Windows DLL
exports or CMake cache options.

The module includes `format.cc` and `os.cc` itself. Use one C++ interface per
program to avoid mixing declarations attached to different modules.
In fmt 12.2.1, `fmt/std.h` uses `std::atomic_flag` but the module skips the
header's own includes. A Buck2 action inserts `<atomic>` in the global module
fragment so the interface works with libc++ in C++20.

## Verification

On Linux, install DotSlash, Copier, awk and the Clang/libc++ and GCC/libstdc++
toolchains described in [the test workflow](.github/workflows/test.yml).
Run `tests/check.sh` to test local edits in a fresh Starter workspace or
`tests/check.sh 12.2.1.1` to fetch that version from the official Registry.
The tests cover the four interfaces, shared linking, and module consumers in
C++20 and C++23.
