class bus_driver extends uvm_driver #(bus_seq_item);

  `uvm_component_utils(bus_driver)

  virtual bus_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual bus_if)::get(
          this, "", "vif", vif))
      `uvm_fatal("DRV", "Interface not found")
  endfunction

  task run_phase(uvm_phase phase);

    bus_seq_item req;

    vif.wr_en <= 0;
    vif.rd_en <= 0;

    forever begin
      seq_item_port.get_next_item(req);

      @(negedge vif.clk);

      vif.addr  <= req.addr;
      vif.wdata <= req.wdata;
      vif.wr_en <= req.wr_en;
      vif.rd_en <= req.rd_en;

      @(posedge vif.clk);

      if (req.rd_en)
        req.rdata = vif.rdata;

      @(negedge vif.clk);

      vif.wr_en <= 0;
      vif.rd_en <= 0;

      seq_item_port.item_done();
    end

  endtask

endclass
