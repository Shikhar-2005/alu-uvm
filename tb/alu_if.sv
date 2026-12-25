// Signals between the testbench and the ALU, plus the handshake rules.
interface alu_if (input logic clk);
  import alu_pkg::*;

  logic       rst_n;

  logic       in_valid;
  logic       in_ready;
  logic [3:0] op;
  logic [7:0] a;
  logic [7:0] b;

  logic       out_valid;
  logic       out_ready;
  logic [7:0] result;
  flags_t     flags;
  logic       illegal;

  // A result that has not been taken must stay valid and must not change.
  property p_result_held;
    @(posedge clk) disable iff (!rst_n)
      out_valid && !out_ready |=>
      out_valid && $stable(result) && $stable(flags) && $stable(illegal);
  endproperty
  a_result_held : assert property (p_result_held)
    else $error("result changed or disappeared before it was taken");

  // An accepted request gives a result on the next cycle.
  property p_latency;
    @(posedge clk) disable iff (!rst_n) in_valid && in_ready |=> out_valid;
  endproperty
  a_latency : assert property (p_latency)
    else $error("no result one cycle after an accepted request");

endinterface
