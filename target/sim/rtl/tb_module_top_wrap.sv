// Copyright [yyyy] [name of copyright owner]
// SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
//
// Your Name <your.email@example.com>

// Wrap-around of a 3-bit counter
module tb_module_top_wrap;

  logic       clk   = 1'b0;
  logic       rst_n = 1'b0;
  logic       en    = 1'b0;
  logic [2:0] count;
  logic       overflow;

  always #5 clk = ~clk;

  module_top #(
    .Width ( 3 )
  ) i_dut (
    .clk_i      ( clk      ),
    .rst_ni     ( rst_n    ),
    .clr_i      ( 1'b0     ),
    .en_i       ( en       ),
    .count_o    ( count    ),
    .overflow_o ( overflow )
  );

  initial begin
`ifdef TRACE
    $dumpfile("tb_module_top_wrap.fst");
    $dumpvars;
`endif
    @(negedge clk);
    rst_n = 1'b1;
    en    = 1'b1;

    // 1, 2, ..., 7, 0, 1 with overflow only next to the 0
    repeat (9) begin
      @(negedge clk);
      if (overflow != (count == 3'd0)) $fatal(1, "count %0d overflow %0b", count, overflow);
    end
    if (count != 3'd1) $fatal(1, "count %0d after one wrap", count);

    $display("PASS");
    $finish;
  end

endmodule
