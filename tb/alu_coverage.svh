// Functional coverage, counted by hand so that it works in every simulator.
class alu_coverage extends uvm_subscriber #(alu_item);
  `uvm_component_utils(alu_coverage)

  bit                    required;  // set by tests that must reach 100%
  protected int unsigned hits[string];

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    op_e e;
    super.build_phase(phase);
    void'(uvm_config_db#(bit)::get(this, "", "coverage_required", required));

    for (int o = 0; o <= int'(LAST_OP); o++) begin
      e = op_e'(o);
      hits[{e.name(), " result zero"}]     = 0;
      hits[{e.name(), " result non-zero"}] = 0;
      if (e inside {OP_SLL, OP_SRL, OP_ROL, OP_ROR})
        for (int n = 0; n < 8; n++) hits[$sformatf("%s by %0d", e.name(), n)] = 0;
      if (e inside {OP_ADD, OP_SUB})
        for (int f = 0; f < 4; f++)
          hits[$sformatf("%s carry=%0d overflow=%0d", e.name(), f / 2, f % 2)] = 0;
    end
  endfunction

  virtual function void write(alu_item t);
    string name = t.op_name();
    if (t.op > LAST_OP) return;
    hit({name, (t.result == 0) ? " result zero" : " result non-zero"});
    if (t.op inside {OP_SLL, OP_SRL, OP_ROL, OP_ROR}) hit($sformatf("%s by %0d", name, t.b % 8));
    if (t.op inside {OP_ADD, OP_SUB})
      hit($sformatf("%s carry=%0d overflow=%0d", name, t.flags.carry, t.flags.overflow));
  endfunction

  protected function void hit(string bin);
    if (!hits.exists(bin)) `uvm_error("COV", {"unexpected bin: ", bin})
    else hits[bin]++;
  endfunction

  virtual function void report_phase(uvm_phase phase);
    int unsigned covered = 0;
    foreach (hits[bin]) begin
      if (hits[bin] > 0) covered++;
      else if (required) `uvm_error("COV", {"never tested: ", bin})
    end
    `uvm_info("COV", $sformatf("%0d of %0d coverage bins hit", covered, hits.size()), UVM_LOW)
  endfunction
endclass
