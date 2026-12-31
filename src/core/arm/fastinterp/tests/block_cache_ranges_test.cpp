// Many ranges invalidated in one walk (InvalidateRanges) must leave the same blocks as one
// InvalidateRange per range; prints how long both take for a module's worth of patched words.
// Host build, from the repository root: clang++ -std=c++20 -O3 -DFMT_HEADER_ONLY -I src
// -I externals/fmt/include -I externals/boost block_cache_ranges_test.cpp
#include <algorithm>
#include <chrono>
#include <cstdio>
#include <memory>
#include <random>
#include <vector>
#include "core/arm/fastinterp/fastinterp_cache.h"
using namespace Core::FastInterp;
struct Range {
    u32 start;
    u64 end;
};
int main() {
    long uneven = 0, bad = 0, dropped = 0, kept = 0;
    double one_by_one = 0, together = 0;
    std::mt19937 rng(7);
    auto scratch = std::make_unique<BasicBlock>();
    for (int round = 0; round < 12; ++round) {
        auto a = std::make_unique<BlockCache>();
        auto b = std::make_unique<BlockCache>();
        std::vector<u32> pcs;
        for (int i = 0; i < 60000; ++i) {
            const u32 pc = 0x100000 + (rng() % 0x100000) * 4;
            // Looked up in both, so both evict the same blocks from a full set.
            const bool known = a->Lookup(pc) != nullptr;
            if ((b->Lookup(pc) != nullptr) != known) {
                ++uneven;
            }
            if (known) {
                continue;
            }
            *scratch = {};
            scratch->start_pc = pc;
            scratch->inst_count = 1 + rng() % 30;
            scratch->end_pc = pc + scratch->inst_count * 4;
            a->Insert(*scratch);
            b->Insert(*scratch);
            pcs.push_back(pc);
        }
        for (const u32 pc : pcs) {
            uneven += (a->Lookup(pc) == nullptr) != (b->Lookup(pc) == nullptr);
        }
        // Words patched in a few modules, some whole ranges, and the ends of the address space.
        std::vector<Range> ranges;
        for (int m = 0; m < 3; ++m) {
            const u32 base = 0x100000 + (rng() % 0x3C0) * 0x1000;
            for (int w = 0; w < 1500; ++w) {
                const u32 s = base + (rng() % 0x8000) * 4;
                ranges.push_back({s, u64{s} + 4});
            }
            ranges.push_back({base, u64{base} + rng() % 0x3000});
        }
        ranges.push_back({0, 16});
        ranges.push_back({0xFFFFFFF0, 0x100000000ull});
        std::shuffle(ranges.begin(), ranges.end(), rng);
        const auto t0 = std::chrono::steady_clock::now();
        for (const Range& r : ranges) {
            a->InvalidateRange(r.start, static_cast<u32>(r.end - r.start));
        }
        const auto t1 = std::chrono::steady_clock::now();
        std::sort(ranges.begin(), ranges.end(),
                  [](const Range& x, const Range& y) { return x.start < y.start; });
        std::vector<Range> merged;
        for (const Range& r : ranges) {
            if (!merged.empty() && r.start <= merged.back().end) {
                merged.back().end = std::max(merged.back().end, r.end);
            } else {
                merged.push_back(r);
            }
        }
        b->InvalidateRanges(merged);
        const auto t2 = std::chrono::steady_clock::now();
        one_by_one += std::chrono::duration<double, std::milli>(t1 - t0).count();
        together += std::chrono::duration<double, std::milli>(t2 - t1).count();
        for (const u32 pc : pcs) {
            const BasicBlock* x = a->Lookup(pc);
            const BasicBlock* y = b->Lookup(pc);
            if ((x == nullptr) != (y == nullptr) || (y && y->inst_count == 0)) {
                ++bad;
            }
            (y ? kept : dropped)++;
        }
    }
    printf("uneven before=%ld bad=%ld kept=%ld dropped=%ld; per module: one by one %.2f ms, together %.3f ms\n", uneven, bad,
           kept, dropped, one_by_one / 12, together / 12);
    return bad != 0 || uneven != 0;
}
