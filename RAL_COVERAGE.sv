class ral_coverage extends uvm_subscriber #(bus_seq_item);

  `uvm_component_utils(ral_coverage)

  // Functional coverage model
  covergroup bus_cg with function sample(
    bit wr_en,
    bit rd_en,
    bit [7:0] addr,
    bit [31:0] wdata
  );

    // Operation coverage
    cp_operation: coverpoint {wr_en, rd_en} {
      bins idle  = {2'b00};
      bins read  = {2'b01};
      bins write = {2'b10};
      bins both  = {2'b11};
    }

    // Register address coverage
    cp_address: coverpoint addr {
      bins CTRL_REG       = {8'h00};
      bins STATUS_REG     = {8'h04};
      bins CONFIG_REG     = {8'h08};
      bins IRQ_ENABLE_REG = {8'h0C};
      bins IRQ_STATUS_REG = {8'h10};
      bins DATA_REG       = {8'h14};
      bins invalid_addr   = default;
    }

    // Write data pattern coverage
    cp_write_data: coverpoint wdata
      iff (wr_en && !rd_en) {
      bins all_zero = {32'h00000000};
      bins all_ones = {32'hFFFFFFFF};
      bins alternating = {
        32'hAAAAAAAA,
        32'h55555555
      };
      bins other_data = default;
    }

    // Address and operation cross coverage
    address_operation_cross: cross cp_address, cp_operation;

  endgroup


  function new(string name = "ral_coverage",
               uvm_component parent = null);
    super.new(name, parent);
    bus_cg = new();
  endfunction


  // Sample every transaction received from monitor
  virtual function void write(bus_seq_item t);

    bus_cg.sample(
      t.wr_en,
      t.rd_en,
      t.addr,
      t.wdata
    );

  endfunction


  // Print coverage at end of simulation
  virtual function void report_phase(uvm_phase phase);

    super.report_phase(phase);

    `uvm_info("RAL_COVERAGE",
      $sformatf("Overall Coverage = %0.2f%%",
                bus_cg.get_coverage()),
      UVM_LOW)

    `uvm_info("RAL_COVERAGE",
      $sformatf("Address Coverage = %0.2f%%",
                bus_cg.cp_address.get_coverage()),
      UVM_LOW)

    `uvm_info("RAL_COVERAGE",
      $sformatf("Operation Coverage = %0.2f%%",
                bus_cg.cp_operation.get_coverage()),
      UVM_LOW)

    `uvm_info("RAL_COVERAGE",
      $sformatf("Write Data Coverage = %0.2f%%",
                bus_cg.cp_write_data.get_coverage()),
      UVM_LOW)

    `uvm_info("RAL_COVERAGE",
      $sformatf("Address x Operation Coverage = %0.2f%%",
                bus_cg.address_operation_cross.get_coverage()),
      UVM_LOW)

  endfunction

endclass
