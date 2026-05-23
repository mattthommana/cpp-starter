#include <benchmark/benchmark.h>
#include <myproject/sample_library.hpp>

static void BM_Factorial(benchmark::State &state)
{
  for (auto _ : state) { benchmark::DoNotOptimize(factorial(static_cast<int>(state.range(0)))); }
}
BENCHMARK(BM_Factorial)->Range(1, 12);

static void BM_FactorialConstexpr(benchmark::State &state)
{
  for (auto _ : state) { benchmark::DoNotOptimize(factorial_constexpr(static_cast<int>(state.range(0)))); }
}
BENCHMARK(BM_FactorialConstexpr)->Range(1, 12);

BENCHMARK_MAIN();
