#include <fmt/ranges.h>
#include <array>

#if FMT_HEADER_ONLY != 1
#error "Expected the header-only implementation"
#endif

int main() {
    return fmt::format("{}", std::array{1, 2}) != "[1, 2]";
}
