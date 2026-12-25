// Drives requests, and separately decides when results are taken.
// Signals change on the falling edge so they are stable at the rising edge.
class alu_driver extends uvm_driver #(alu_item);
  `uvm_component_utils(alu_driver)

  virtual alu_if vif;
  int unsigned   ready_pct = 100;  // chance per cycle that out_ready is high

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "virtual interface not set")
    void'(uvm_config_db#(int unsigned)::get(this, "", "ready_pct", ready_pct));
  endfunction

  virtual task run_phase(uvm_phase phase);
    vif.in_valid  = 1'b0;
    vif.out_ready = 1'b0;
    fork
      drive_requests();
      drive_ready();
    join
  endtask

  task drive_requests();
    wait (vif.rst_n === 1'b1);
    @(negedge vif.clk);
    forever begin
      seq_item_port.get_next_item(req);
      repeat (req.gap) @(negedge vif.clk);
      vif.in_valid = 1'b1;
      vif.op       = req.op;
      vif.a        = req.a;
      vif.b        = req.b;
      do @(posedge vif.clk); while (!vif.in_ready);
      @(negedge vif.clk);
      vif.in_valid = 1'b0;
      seq_item_port.item_done();
    end
  endtask

  task drive_ready();
    forever begin
      @(negedge vif.clk);
      vif.out_ready = ($urandom_range(99) < ready_pct);
    end
  endtask
endclass
