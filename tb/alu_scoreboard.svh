// Recomputes every operation and compares. The model works on plain integers,
// bit by bit for shifts and rotates, so it does not repeat the design's logic.
class alu_scoreboard extends uvm_subscriber #(alu_item);
  `uvm_component_utils(alu_scoreboard)

  int unsigned checked;
  int unsigned mismatches;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  static function int to_signed(int v);
    return (v > 127) ? v - 256 : v;
  endfunction

  static function void predict(input alu_item it, output bit [7:0] result,
                               output flags_t flags, output bit illegal);
    int a = int'(it.a);
    int b = int'(it.b);
    int n = b % 8;
    int r = 0;
    int s;
    flags   = '0;
    illegal = 1'b0;

    case (it.op)
      OP_ADD: begin
        r = a + b;
        s = to_signed(a) + to_signed(b);
        flags.carry    = (r > 255);
        flags.overflow = (s > 127) || (s < -128);
      end
      OP_SUB: begin
        r = a - b;
        s = to_signed(a) - to_signed(b);
        flags.carry    = (r < 0);
        flags.overflow = (s > 127) || (s < -128);
        if (r < 0) r += 256;
      end
      OP_AND: for (int i = 0; i < 8; i++) r += (it.a[i] && it.b[i]) ? (1 << i) : 0;
      OP_OR:  for (int i = 0; i < 8; i++) r += (it.a[i] || it.b[i]) ? (1 << i) : 0;
      OP_XOR: for (int i = 0; i < 8; i++) r += (it.a[i] != it.b[i]) ? (1 << i) : 0;
      OP_NOT: r = 255 - a;
      OP_SLL: r = a * (2 ** n);
      OP_SRL: r = a / (2 ** n);
      OP_ROL: begin
        r = a;
        repeat (n) r = (r * 2) % 256 + (r / 128);
      end
      OP_ROR: begin
        r = a;
        repeat (n) r = (r / 2) + (r % 2) * 128;
      end
      OP_EQ:  r = (a == b) ? 1 : 0;
      OP_LT:  r = (a < b) ? 1 : 0;
      OP_GT:  r = (a > b) ? 1 : 0;
      default: illegal = 1'b1;
    endcase

    result         = 8'(r % 256);
    flags.zero     = (result == 0) && !illegal;
    flags.negative = (result >= 128);
  endfunction

  virtual function void write(alu_item t);
    bit [7:0] result;
    flags_t   flags;
    bit       illegal;

    predict(t, result, flags, illegal);
    checked++;
    if (t.result !== result || t.flags !== flags || t.illegal !== illegal) begin
      mismatches++;
      `uvm_error("SCB", $sformatf("%s, expected result=%02h flags=%04b illegal=%0b",
                                  t.convert2string(), result, flags, illegal))
    end
  endfunction

  virtual function void check_phase(uvm_phase phase);
    if (checked == 0) `uvm_error("SCB", "nothing was checked")
  endfunction

  virtual function void report_phase(uvm_phase phase);
    `uvm_info("SCB", $sformatf("%0d operations checked, %0d mismatches", checked, mismatches), UVM_LOW)
  endfunction
endclass
