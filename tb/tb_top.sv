`timescale 1ns / 1ps

module tb_top;
  import uvm_pkg::*;
  import alu_test_pkg::*;

  logic clk = 1'b0;
  always #5 clk = ~clk;

  alu_if vif (.clk(clk));

  alu #(.WIDTH(8)) dut (
    .clk      (clk),
    .rst_n    (vif.rst_n),
    .in_valid (vif.in_valid),
    .in_ready (vif.in_ready),
    .op       (vif.op),
    .a        (vif.a),
    .b        (vif.b),
    .out_valid(vif.out_valid),
    .out_ready(vif.out_ready),
    .result   (vif.result),
    .flags    (vif.flags),
    .illegal  (vif.illegal)
  );

  initial begin
    vif.rst_n = 1'b0;
    repeat (3) @(negedge clk);
    vif.rst_n = 1'b1;
  end

  initial begin
    uvm_config_db#(virtual alu_if)::set(null, "*", "vif", vif);
    run_test();
  end
endmodule
