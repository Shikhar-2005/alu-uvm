// Agent (sequencer, driver, monitor) connected to the checkers.
class alu_agent extends uvm_agent;
  `uvm_component_utils(alu_agent)

  uvm_sequencer #(alu_item) sequencer;
  alu_driver                driver;
  alu_monitor               monitor;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    monitor = alu_monitor::type_id::create("monitor", this);
    if (get_is_active() == UVM_ACTIVE) begin
      sequencer = uvm_sequencer#(alu_item)::type_id::create("sequencer", this);
      driver    = alu_driver::type_id::create("driver", this);
    end
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    if (get_is_active() == UVM_ACTIVE)
      driver.seq_item_port.connect(sequencer.seq_item_export);
  endfunction
endclass

class alu_env extends uvm_env;
  `uvm_component_utils(alu_env)

  alu_agent      agent;
  alu_scoreboard scoreboard;
  alu_coverage   coverage;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agent      = alu_agent::type_id::create("agent", this);
    scoreboard = alu_scoreboard::type_id::create("scoreboard", this);
    coverage   = alu_coverage::type_id::create("coverage", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    agent.monitor.done_ap.connect(scoreboard.analysis_export);
    agent.monitor.done_ap.connect(coverage.analysis_export);
  endfunction
endclass
