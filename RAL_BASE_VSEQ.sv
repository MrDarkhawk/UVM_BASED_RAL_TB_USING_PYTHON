class ral_base_vseq extends uvm_sequence;

  `uvm_object_utils(ral_base_vseq)
  `uvm_declare_p_sequencer(ral_virtual_sequencer)

  function new(string name = "ral_base_vseq");
    super.new(name);
  endfunction

endclass

class ral_smoke_vseq extends ral_base_vseq;

  `uvm_object_utils(ral_smoke_vseq)

  uvm_status_e status;
  uvm_reg_data_t read_data;

  function new(string name = "ral_smoke_vseq");
    super.new(name);
  endfunction

  task body();
  
    `uvm_info("SMOKE", "Starting RAL smoke sequence", UVM_MEDIUM)
    
    // CTRL_REG write and read
    p_sequencer.reg_model.ctrl_reg.write(status, 32'h12345678, UVM_FRONTDOOR);
    
    p_sequencer.reg_model.ctrl_reg.read(status, read_data, UVM_FRONTDOOR);
    
    if (read_data == 32'h12345678)
      `uvm_info("SMOKE", "CTRL_REG PASS", UVM_LOW)
    else
      `uvm_error("SMOKE", $sformatf("CTRL_REG mismatch: actual=%08h expected=12345678",read_data))
    
    // STATUS_REG write and read
    p_sequencer.reg_model.status_reg.write(status, 32'hA5A5A5A5, UVM_FRONTDOOR);
    
    p_sequencer.reg_model.status_reg.read(status, read_data, UVM_FRONTDOOR);
    
    if (read_data == 32'hA5A5A5A5)
      `uvm_info("SMOKE", "STATUS_REG PASS", UVM_LOW)
    else
      `uvm_error("SMOKE", $sformatf("STATUS_REG mismatch: actual=%08h expected=A5A5A5A5",read_data))
    
    `uvm_info("SMOKE", "RAL smoke sequence completed", UVM_MEDIUM)
  
  endtask
  
endclass
      
class ral_random_vseq extends ral_base_vseq;

  `uvm_object_utils(ral_random_vseq)

  uvm_status_e status;
  uvm_reg_data_t write_data;
  uvm_reg_data_t read_data;

  function new(string name = "ral_random_vseq");
    super.new(name);
  endfunction

  task body();

    repeat (20) begin

      if (!std::randomize(write_data))
        `uvm_fatal("RAND", "Data randomization failed")

      if ($urandom_range(0, 1) == 0) begin

        p_sequencer.reg_model.ctrl_reg.write(status, write_data, UVM_FRONTDOOR);

        p_sequencer.reg_model.ctrl_reg.read(status, read_data, UVM_FRONTDOOR);

        if (read_data !== write_data)
          `uvm_error("RANDOM",$sformatf("CTRL_REG mismatch: expected=%08h actual=%08h",write_data, read_data))
      end
      else begin
        p_sequencer.reg_model.status_reg.write(status, write_data,UVM_FRONTDOOR);

        p_sequencer.reg_model.status_reg.read(status, read_data, UVM_FRONTDOOR);

        if (read_data !== write_data)
          `uvm_error("RANDOM",$sformatf("STATUS_REG mismatch: expected=%08h actual=%08h",write_data, read_data))
      end
    end

    `uvm_info("RANDOM", "20 random register operations completed", UVM_MEDIUM)

  endtask

endclass

          
class ral_stress_vseq extends ral_base_vseq;

  `uvm_object_utils(ral_stress_vseq)

  uvm_status_e status;
  uvm_reg_data_t read_data;

  function new(string name = "ral_stress_vseq");
    super.new(name);
  endfunction

  task body();

    uvm_reg_data_t patterns[5] = '{
      32'h00000000,
      32'hFFFFFFFF,
      32'hAAAAAAAA,
      32'h55555555,
      32'h12345678
    };

    repeat (10) begin

      foreach (patterns[i]) begin

        p_sequencer.reg_model.ctrl_reg.write(status, patterns[i], UVM_FRONTDOOR);

        p_sequencer.reg_model.ctrl_reg.read(status, read_data, UVM_FRONTDOOR);

        if (read_data !== patterns[i])
          `uvm_error("STRESS",$sformatf("CTRL_REG mismatch: expected=%08h actual=%08h",patterns[i], read_data))

        p_sequencer.reg_model.status_reg.write(status, patterns[i], UVM_FRONTDOOR);

        p_sequencer.reg_model.status_reg.read(status, read_data, UVM_FRONTDOOR);

        if (read_data !== patterns[i])
          `uvm_error("STRESS",$sformatf("STATUS_REG mismatch: expected=%08h actual=%08h",patterns[i], read_data))

      end

    end

    `uvm_info("STRESS", "Stress sequence completed", UVM_MEDIUM)

  endtask

endclass
          
          
class ral_extended_vseq extends ral_base_vseq;

  `uvm_object_utils(ral_extended_vseq)

  uvm_status_e status;
  uvm_reg_data_t read_data;

  function new(string name = "ral_extended_vseq");
    super.new(name);
  endfunction

  task body();

    `uvm_info("EXTENDED", "Starting six-register RAL test", UVM_MEDIUM)

    // 1. CTRL_REG RW test
    p_sequencer.reg_model.ctrl_reg.write(
      status, 32'h12345678, UVM_FRONTDOOR
    );

    p_sequencer.reg_model.ctrl_reg.read(
      status, read_data, UVM_FRONTDOOR
    );

    if (read_data == 32'h12345678)
      `uvm_info("EXTENDED", "CTRL_REG PASS", UVM_LOW)
    else
      `uvm_error("EXTENDED",
        $sformatf("CTRL_REG expected=12345678 actual=%08h", read_data))


    // 2. STATUS_REG RO test
    // It is automatically updated by CTRL_REG write.
    p_sequencer.reg_model.status_reg.read(
      status, read_data, UVM_FRONTDOOR
    );

    if (read_data == (32'h12345678 ^ 32'hA5A50000))
      `uvm_info("EXTENDED", "STATUS_REG RO PASS", UVM_LOW)
    else
      `uvm_error("EXTENDED",
        $sformatf("STATUS_REG mismatch actual=%08h", read_data))


    // 3. CONFIG_REG RW test
    p_sequencer.reg_model.config_reg.write(
      status, 32'hCAFEBABE, UVM_FRONTDOOR
    );

    p_sequencer.reg_model.config_reg.read(
      status, read_data, UVM_FRONTDOOR
    );

    if (read_data == 32'hCAFEBABE)
      `uvm_info("EXTENDED", "CONFIG_REG PASS", UVM_LOW)
    else
      `uvm_error("EXTENDED",
        $sformatf("CONFIG_REG mismatch actual=%08h", read_data))


    // 4. IRQ_ENABLE_REG RW test
    p_sequencer.reg_model.irq_enable_reg.write(
      status, 32'h0000000F, UVM_FRONTDOOR
    );

    p_sequencer.reg_model.irq_enable_reg.read(
      status, read_data, UVM_FRONTDOOR
    );

    if (read_data == 32'h0000000F)
      `uvm_info("EXTENDED", "IRQ_ENABLE_REG PASS", UVM_LOW)
    else
      `uvm_error("EXTENDED",
        $sformatf("IRQ_ENABLE_REG mismatch actual=%08h", read_data))


    // 5. DATA_REG RW test
    // Writing 0xF also sets the lower four IRQ status bits.
    p_sequencer.reg_model.data_reg.write(
      status, 32'h0000000F, UVM_FRONTDOOR
    );

    p_sequencer.reg_model.data_reg.read(
      status, read_data, UVM_FRONTDOOR
    );

    if (read_data == 32'h0000000F)
      `uvm_info("EXTENDED", "DATA_REG PASS", UVM_LOW)
    else
      `uvm_error("EXTENDED",
        $sformatf("DATA_REG mismatch actual=%08h", read_data))


    // 6. IRQ_STATUS_REG W1C test
    p_sequencer.reg_model.irq_status_reg.read(
      status, read_data, UVM_FRONTDOOR
    );

    if (read_data == 32'h0000000F)
      `uvm_info("EXTENDED", "IRQ_STATUS SET PASS", UVM_LOW)
    else
      `uvm_error("EXTENDED",
        $sformatf("IRQ_STATUS expected=0000000F actual=%08h", read_data))

    // Clear bits 0 and 2 by writing 1.
    p_sequencer.reg_model.irq_status_reg.write(
      status, 32'h00000005, UVM_FRONTDOOR
    );

    p_sequencer.reg_model.irq_status_reg.read(
      status, read_data, UVM_FRONTDOOR
    );

    if (read_data == 32'h0000000A)
      `uvm_info("EXTENDED", "IRQ_STATUS W1C PASS", UVM_LOW)
    else
      `uvm_error("EXTENDED",
        $sformatf("IRQ_STATUS W1C expected=0000000A actual=%08h",
                  read_data))

    `uvm_info("EXTENDED", "Six-register test completed", UVM_MEDIUM)

  endtask

endclass


