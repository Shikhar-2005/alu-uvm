// Random legal operations with random gaps.
class random_seq extends uvm_sequence #(alu_item);
  `uvm_object_utils(random_seq)
  int unsigned count = 2000;

  function new(string name = "random_seq");
    super.new(name);
  endfunction

  virtual task body();
    repeat (count) begin
      req = alu_item::type_id::create("req");
      start_item(req);
      if (!req.randomize()) `uvm_fatal("RAND", "randomize failed")
      finish_item(req);
    end
  endtask
endclass

// Every operation with every pair of values where arithmetic tends to break.
class corner_seq extends uvm_sequence #(alu_item);
  `uvm_object_utils(corner_seq)

  function new(string name = "corner_seq");
    super.new(name);
  endfunction

  virtual task body();
    bit [7:0] corners[7] = '{8'h00, 8'h01, 8'h07, 8'h7F, 8'h80, 8'hFE, 8'hFF};
    for (int o = 0; o <= int'(LAST_OP); o++)
      foreach (corners[i])
        foreach (corners[j]) begin
          req = alu_item::type_id::create("req");
          start_item(req);
          req.op  = 4'(o);
          req.a   = corners[i];
          req.b   = corners[j];
          req.gap = 0;
          finish_item(req);
        end
  endtask
endclass

// Unused opcodes mixed with legal ones, to show the ALU recovers.
class illegal_seq extends uvm_sequence #(alu_item);
  `uvm_object_utils(illegal_seq)
  int unsigned count = 200;

  function new(string name = "illegal_seq");
    super.new(name);
  endfunction

  virtual task body();
    for (int unsigned i = 0; i < count; i++) begin
      req = alu_item::type_id::create("req");
      start_item(req);
      if (i % 2 == 0) begin
        if (!req.randomize() with { op > LAST_OP; }) `uvm_fatal("RAND", "randomize failed")
      end else begin
        if (!req.randomize()) `uvm_fatal("RAND", "randomize failed")
      end
      finish_item(req);
    end
  endtask
endclass
