http_archive(
    name = "source",
    urls = ["https://codeload.github.com/fmtlib/fmt/tar.gz/12.2.1"],
    sha256 = "449374d74f31b67796dece454d59b93e6f1538efcce0e9ac78000c98142c139e",
    strip_prefix = "fmt-12.2.1",
    sub_targets = {
        "include": ["include"],
        "library": ["src/format.cc", "src/os.cc"],
        "module": ["src/fmt.cc"],
        "implementation": ["src"],
        "c": ["src/fmt-c.cc"],
    },
)

prebuilt_cxx_library(
    name = "headers",
    header_only = True,
    header_dirs = [":source[include]"],
)

cxx_library(
    name = "fmt",
    srcs = [":source[library]"],
    exported_deps = [":headers"],
    visibility = ["PUBLIC"],
)

cxx_library(
    name = "fmt-header-only",
    exported_preprocessor_flags = ["-DFMT_HEADER_ONLY=1"],
    exported_deps = [":headers"],
    visibility = ["PUBLIC"],
)

cxx_library(
    name = "fmt-c",
    srcs = [":source[c]"],
    preferred_linkage = "static",
    exported_deps = [":fmt"],
    visibility = ["PUBLIC"],
)

# fmt.cc includes format.cc and os.cc by name. Declare both as module inputs.
prebuilt_cxx_library(
    name = "implementation",
    header_only = True,
    header_dirs = [":source[implementation]"],
)

# fmt/std.h uses std::atomic_flag. With libc++ the global module fragment
# needs to include <atomic> directly when compiling the C++20 interface.
genrule(
    name = "interface",
    out = "fmt.cc",
    cmd = """awk '{print} /^module;$/ {print "#include <atomic>"}' "$(location :source[module])" > "$OUT" """,
)

cxx_module(
    name = "fmt-module",
    module = "fmt",
    srcs = [":interface"],
    deps = [":implementation"],
    exported_deps = [":headers"],
    visibility = ["PUBLIC"],
)
