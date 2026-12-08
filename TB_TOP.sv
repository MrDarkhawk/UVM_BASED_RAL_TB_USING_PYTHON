module tb_top;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  
 `include "bus_if.sv"
  
  `include "bus_seq_item.sv"
  `include "bus_sequencer.sv"
  `include "bus_driver.sv"
  `include "bus_monitor.sv"
  `include "bus_agent.sv"

  `include "my_reg.sv"
  `include "my_reg_block.sv"
  `include "my_adapter.sv"
   
  `include "ral_virtual_sequencer.sv"
  `include "ral_coverage.sv"
  `include "my_env.sv"
  `include "ral_base_vseq.sv"
  `include "ral_test.sv"
  
  
  bit clk = 0;

  always #5 clk = ~clk;

  bus_if vif(clk);

  ral_dut dut (
    .clk      (clk),
    .rst_n    (vif.rst_n),
    .wr_en    (vif.wr_en),
    .rd_en    (vif.rd_en),
    .addr     (vif.addr),
    .wdata    (vif.wdata),
    .rdata    (vif.rdata)
  );

  initial begin

    vif.rst_n = 0;
    vif.wr_en = 0;
    vif.rd_en = 0;

    repeat (5) @(negedge clk);

    vif.rst_n = 1;

  end

  initial begin
    uvm_config_db#(virtual bus_if)::set(null,"*","vif",vif);
    run_test();
  end
  
  initial begin 
    $dumpfile("dump.vcd"); 
    $dumpvars;
  end
  
endmodule


















