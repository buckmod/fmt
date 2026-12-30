#include <fmt/fmt-c.h>
#include <string.h>

int main(void) {
    char buf[16] = {0};
    int n = fmt_format(buf, sizeof(buf), "value={}", 42);
    return n != 8 || memcmp(buf, "value=42", 8) != 0;
}
