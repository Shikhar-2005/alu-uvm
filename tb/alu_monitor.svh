// Watches both handshakes and publishes each finished operation.
class alu_monitor extends uvm_monitor;
  `uvm_component_utils(alu_monitor)

  virtual alu_if                vif;
  uvm_analysis_port #(alu_item) done_ap;
  int unsigned                  accepted;
  int unsigned                  completed;
  int unsigned                  stalled_cycles;
  protected alu_item            in_flight[$];

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    done_ap = new("done_ap", this);
    if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "virtual interface not set")
  endfunction

  virtual task run_phase(uvm_phase phase);
    alu_item it;
    forever begin
      // Sample just before the rising edge, after all inputs have settled.
      @(negedge vif.clk);
      #4;
      if (vif.rst_n !== 1'b1) continue;

      if (vif.out_valid && !vif.out_ready) stalled_cycles++;

      if (vif.out_valid && vif.out_ready) begin
        if (in_flight.size() == 0) begin
          `uvm_error("MON", "result without a request")
        end else begin
          it         = in_flight.pop_front();
          it.result  = vif.result;
          it.flags   = vif.flags;
          it.illegal = vif.illegal;
          completed++;
          done_ap.write(it);
        end
      end

      if (vif.in_valid && vif.in_ready) begin
        it    = alu_item::type_id::create("it");
        it.op = vif.op;
        it.a  = vif.a;
        it.b  = vif.b;
        accepted++;
        in_flight.push_back(it);
      end
    end
  endtask

  virtual function void check_phase(uvm_phase phase);
    if (in_flight.size() != 0)
      `uvm_error("MON", $sformatf("%0d request(s) never got a result", in_flight.size()))
  endfunction
endclass
