class bus_monitor extends uvm_monitor;

  `uvm_component_utils(bus_monitor)

  virtual bus_if vif;

  uvm_analysis_port #(bus_seq_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual bus_if)::get(
          this, "", "vif", vif))
      `uvm_fatal("MON", "Interface not found")
  endfunction

  task run_phase(uvm_phase phase);

    bus_seq_item tr;

    forever begin
      @(posedge vif.clk);

      if (vif.wr_en || vif.rd_en) begin

        tr = bus_seq_item::type_id::create("tr");

        tr.wr_en = vif.wr_en;
        tr.rd_en = vif.rd_en;
        tr.addr  = vif.addr;
        tr.wdata = vif.wdata;
        tr.rdata = vif.rdata;

        ap.write(tr);

      end
    end

  endtask

endclass
