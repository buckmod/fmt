#include <fmt/format.h>
#include <fmt/os.h>

#ifdef FMT_HEADER_ONLY
#error "The compiled library should provide the implementation"
#endif

int main() {
    fmt::buffered_file file;
    return fmt::format("{:04x}", 42) != "002a";
}
