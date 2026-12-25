// ALU with one output register and valid/ready handshakes on both sides.
//
// A request is accepted when in_valid and in_ready are both high. Its result
// appears on the next cycle and is held until out_ready takes it. A new request
// can be accepted in the same cycle that the old result leaves, so the ALU runs
// at one operation per cycle.
module alu
  import alu_pkg::*;
#(
  parameter int WIDTH = 8  // power of two, so that rotates wrap correctly
) (
  input  logic             clk,
  input  logic             rst_n,

  input  logic             in_valid,
  output logic             in_ready,
  input  logic [3:0]       op,
  input  logic [WIDTH-1:0] a,
  input  logic [WIDTH-1:0] b,

  output logic             out_valid,
  input  logic             out_ready,
  output logic [WIDTH-1:0] result,
  output flags_t           flags,
  output logic             illegal
);

  localparam int SHW = $clog2(WIDTH);

  logic [SHW-1:0]     amount;
  logic [2*WIDTH-1:0] rol_wide, ror_wide;
  logic [WIDTH-1:0]   y;
  logic               carry, overflow, bad_op;

  assign amount   = b[SHW-1:0];
  assign rol_wide = {a, a} << amount;
  assign ror_wide = {a, a} >> amount;

  always_comb begin
    y        = '0;
    carry    = 1'b0;
    overflow = 1'b0;
    bad_op   = 1'b0;

    case (op)
      OP_ADD: begin
        {carry, y} = {1'b0, a} + {1'b0, b};
        overflow   = (a[WIDTH-1] == b[WIDTH-1]) && (y[WIDTH-1] != a[WIDTH-1]);
      end
      OP_SUB: begin
        {carry, y} = {1'b0, a} - {1'b0, b};
        overflow   = (a[WIDTH-1] != b[WIDTH-1]) && (y[WIDTH-1] != a[WIDTH-1]);
      end
      OP_AND: y = a & b;
      OP_OR:  y = a | b;
      OP_XOR: y = a ^ b;
      OP_NOT: y = ~a;
      OP_SLL: y = a << amount;
      OP_SRL: y = a >> amount;
      OP_ROL: y = rol_wide[2*WIDTH-1:WIDTH];
      OP_ROR: y = ror_wide[WIDTH-1:0];
      OP_EQ:  y = WIDTH'(a == b);
      OP_LT:  y = WIDTH'(a < b);
      OP_GT:  y = WIDTH'(a > b);
      default: bad_op = 1'b1;
    endcase
  end

  assign in_ready = !out_valid || out_ready;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      out_valid <= 1'b0;
      result    <= '0;
      flags     <= '0;
      illegal   <= 1'b0;
    end else if (in_ready) begin
      out_valid <= in_valid;
      if (in_valid) begin
        result         <= y;
        flags.zero     <= (y == '0) && !bad_op;
        flags.negative <= y[WIDTH-1];
        flags.carry    <= carry;
        flags.overflow <= overflow;
        illegal        <= bad_op;
      end
    end
  end

endmodule
