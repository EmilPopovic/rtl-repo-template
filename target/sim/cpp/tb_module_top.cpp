// Copyright [yyyy] [name of copyright owner]
// SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
//
// Your Name <your.email@example.com>

#include <verilated.h>

#include <cstdio>
#include <memory>

#include "Vmodule_top.h"

#if VM_TRACE
#include <verilated_fst_c.h>
#endif

int main(int argc, char** argv) {
    auto ctx = std::make_unique<VerilatedContext>();
    ctx->commandArgs(argc, argv);
    auto dut = std::make_unique<Vmodule_top>(ctx.get());

#if VM_TRACE
    ctx->traceEverOn(true);
    VerilatedFstC trace;
    dut->trace(&trace, 99);
    trace.open("tb_module_top.fst");
#endif

    auto tick = [&] {
        for (int clk : {1, 0}) {
            dut->clk_i = clk;
            dut->eval();
#if VM_TRACE
            trace.dump(ctx->time());
#endif
            ctx->timeInc(5);
        }
    };

    dut->rst_ni = 0;
    tick();
    dut->rst_ni = 1;

    // Count through one full wrap of the 8-bit counter
    int errors = 0;
    dut->en_i = 1;
    for (unsigned i = 1; i <= 260; ++i) {
        tick();
        if (dut->count_o != (i & 0xff) || dut->overflow_o != (i == 256)) {
            std::printf("cycle %u: count %u overflow %u\n", i, dut->count_o, dut->overflow_o);
            ++errors;
        }
    }

    dut->final();
    std::printf(errors ? "FAIL\n" : "PASS\n");
    return errors ? 1 : 0;
}
