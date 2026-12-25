// One ALU operation: the request, plus the response filled in by the monitor.
class alu_item extends uvm_sequence_item;
  `uvm_object_utils(alu_item)

  rand bit [3:0]    op;
  rand bit [7:0]    a;
  rand bit [7:0]    b;
  rand int unsigned gap;  // idle cycles before the request

  bit [7:0] result;
  flags_t   flags;
  bit       illegal;

  constraint c_legal { soft op <= LAST_OP; }
  constraint c_gap   { soft gap <= 3; }

  function new(string name = "alu_item");
    super.new(name);
  endfunction

  function string op_name();
    op_e e;
    if (op > LAST_OP) return $sformatf("illegal(%0h)", op);
    e = op_e'(op);
    return e.name();
  endfunction

  virtual function string convert2string();
    return $sformatf("%s a=%02h b=%02h -> result=%02h zero=%0b neg=%0b carry=%0b ovf=%0b illegal=%0b",
                     op_name(), a, b, result, flags.zero, flags.negative,
                     flags.carry, flags.overflow, illegal);
  endfunction
endclass
