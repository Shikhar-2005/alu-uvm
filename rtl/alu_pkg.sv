// Types shared by the design and the testbench.
package alu_pkg;

  typedef enum logic [3:0] {
    OP_ADD = 4'h0,
    OP_SUB = 4'h1,
    OP_AND = 4'h2,
    OP_OR  = 4'h3,
    OP_XOR = 4'h4,
    OP_NOT = 4'h5,
    OP_SLL = 4'h6,
    OP_SRL = 4'h7,
    OP_ROL = 4'h8,
    OP_ROR = 4'h9,
    OP_EQ  = 4'hA,
    OP_LT  = 4'hB,  // unsigned
    OP_GT  = 4'hC   // unsigned
  } op_e;

  localparam logic [3:0] LAST_OP = OP_GT;  // 4'hD to 4'hF are illegal

  typedef struct packed {
    logic zero;      // result is 0
    logic negative;  // top bit of the result
    logic carry;     // ADD: carry out, SUB: borrow
    logic overflow;  // ADD/SUB: signed overflow
  } flags_t;

endpackage
