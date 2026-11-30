// Copyright [yyyy] [name of copyright owner]
// SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
//
// Licensed under the Solderpad Hardware License v 2.1 (the "License");
// you may not use this file except in compliance with the License, or,
// at your option, the Apache License version 2.0.
// You may obtain a copy of the License at https://solderpad.org/licenses/SHL-2.1/
//
// Your Name <your.email@example.com>

// Example block: a free-running counter with enable and synchronous clear.
// Replace it with your own design; it only exists so lint, simulation and CI
// have something to exercise from the first commit.
module module_top #(
  parameter int unsigned Width = 8
) (
  input  logic             clk_i,
  input  logic             rst_ni,
  input  logic             clr_i,
  input  logic             en_i,
  output logic [Width-1:0] count_o,
  output logic             overflow_o
);

  logic [Width-1:0] count_d, count_q;
  logic             overflow_d, overflow_q;

  always_comb begin
    count_d    = count_q;
    overflow_d = 1'b0;
    if (clr_i) begin
      count_d = '0;
    end else if (en_i) begin
      count_d    = count_q + Width'(1'b1);
      overflow_d = &count_q;
    end
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      count_q    <= '0;
      overflow_q <= 1'b0;
    end else begin
      count_q    <= count_d;
      overflow_q <= overflow_d;
    end
  end

  assign count_o    = count_q;
  assign overflow_o = overflow_q;

endmodule
