#if __cplusplus >= 202302L
import std;
#else
#include <string>
#endif

import fmt;

int main() {
    fmt::buffered_file file;
    return fmt::format("{:.2f}", 1.25) != "1.25";
}
