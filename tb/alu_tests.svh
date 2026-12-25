// Base test: runs one sequence, waits for the last result, prints a verdict.
class alu_base_test extends uvm_test;
  `uvm_component_utils(alu_base_test)

  alu_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = alu_env::type_id::create("env", this);
  endfunction

  virtual task run_sequences();
  endtask

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    run_sequences();
    fork
      wait (env.agent.monitor.completed == env.agent.monitor.accepted);
      #10us `uvm_error("TEST", "timed out waiting for the last result")
    join_any
    disable fork;
    phase.drop_objection(this);
  endtask

  virtual function void final_phase(uvm_phase phase);
    uvm_report_server server = uvm_report_server::get_server();
    int errors = server.get_severity_count(UVM_ERROR) + server.get_severity_count(UVM_FATAL);
    if (errors == 0) $display("TEST PASSED: %s", get_type_name());
    else             $display("TEST FAILED: %s (%0d errors)", get_type_name(), errors);
  endfunction
endclass

// Random operations, results always taken at once.
class alu_random_test extends alu_base_test;
  `uvm_component_utils(alu_random_test)
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  virtual task run_sequences();
    random_seq seq = random_seq::type_id::create("seq");
    seq.start(env.agent.sequencer);
  endtask
endclass

// Every operation with every pair of corner values, plus random operations.
// This is the test that must reach every coverage bin.
class alu_corner_test extends alu_base_test;
  `uvm_component_utils(alu_corner_test)
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  virtual function void build_phase(uvm_phase phase);
    uvm_config_db#(bit)::set(this, "env.coverage", "coverage_required", 1'b1);
    super.build_phase(phase);
  endfunction
  virtual task run_sequences();
    corner_seq corners = corner_seq::type_id::create("corners");
    random_seq randoms = random_seq::type_id::create("randoms");
    corners.start(env.agent.sequencer);
    randoms.start(env.agent.sequencer);
  endtask
endclass

// Results are taken only 30% of the time, so the ALU has to hold them.
class alu_backpressure_test extends alu_random_test;
  `uvm_component_utils(alu_backpressure_test)
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  virtual function void build_phase(uvm_phase phase);
    uvm_config_db#(int unsigned)::set(this, "env.agent.driver", "ready_pct", 30);
    super.build_phase(phase);
  endfunction
  virtual function void check_phase(uvm_phase phase);
    if (env.agent.monitor.stalled_cycles == 0)
      `uvm_error("TEST", "backpressure never happened")
  endfunction
endclass

// Unused opcodes must raise `illegal` and must not disturb the next operation.
class alu_illegal_test extends alu_base_test;
  `uvm_component_utils(alu_illegal_test)
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  virtual task run_sequences();
    illegal_seq seq = illegal_seq::type_id::create("seq");
    seq.start(env.agent.sequencer);
  endtask
endclass
