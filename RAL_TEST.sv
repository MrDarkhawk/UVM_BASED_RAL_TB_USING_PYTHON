class ral_test extends uvm_test;

  `uvm_component_utils(ral_test)

  my_env env;
  int pass_count = 0;
  int fail_count = 0;
  
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    env = my_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);

    uvm_status_e status;
    uvm_reg_data_t rdata;

    phase.raise_objection(this);

    wait(env.agent.driver.vif.rst_n == 1'b1);

    // Write CTRL_REG
    env.reg_model.ctrl_reg.write(
      status,
      32'h12345678,
      UVM_FRONTDOOR
    );

    `uvm_info("TEST", "CTRL_REG Write Completed", UVM_MEDIUM)

    // Read CTRL_REG
    env.reg_model.ctrl_reg.read(
      status,
      rdata,
      UVM_FRONTDOOR
    );

    `uvm_info("TEST",
      $sformatf("CTRL_REG Read Data = %08h", rdata),
      UVM_MEDIUM)

    // Compare
    if (rdata == 32'h12345678)
      `uvm_info("TEST", "CTRL_REG TEST PASS", UVM_LOW)
    else
      `uvm_error("TEST", "CTRL_REG TEST FAIL")

    // Read STATUS_REG
    env.reg_model.status_reg.read(
      status,
      rdata,
      UVM_FRONTDOOR
    );

    `uvm_info("TEST",
      $sformatf("STATUS_REG Read Data = %08h", rdata),
      UVM_MEDIUM)

    if (rdata == 32'h12345678) begin
      pass_count++;
      `uvm_info("RAL", "CTRL_REG PASS", UVM_LOW)
    end
    else begin
      fail_count++;
      `uvm_error("RAL", "CTRL_REG FAIL")
    end
    
    phase.drop_objection(this);

  endtask

endclass : ral_test

class ral_smoke_test extends uvm_test;

  `uvm_component_utils(ral_smoke_test)

  my_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = my_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);

    ral_smoke_vseq seq;

    phase.raise_objection(this);

    wait(env.agent.driver.vif.rst_n == 1'b1);

    seq = ral_smoke_vseq::type_id::create("seq");
    seq.start(env.vseqr);

    phase.drop_objection(this);

  endtask

endclass : ral_smoke_test

class ral_random_test extends uvm_test;

  `uvm_component_utils(ral_random_test)

  my_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = my_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);

    ral_random_vseq seq;

    phase.raise_objection(this);

    wait(env.agent.driver.vif.rst_n == 1'b1);

    seq = ral_random_vseq::type_id::create("seq");
    seq.start(env.vseqr);

    phase.drop_objection(this);

  endtask

endclass : ral_random_test

class ral_stress_test extends uvm_test;

  `uvm_component_utils(ral_stress_test)

  my_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = my_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);

    ral_stress_vseq seq;

    phase.raise_objection(this);

    wait(env.agent.driver.vif.rst_n == 1'b1);

    seq = ral_stress_vseq::type_id::create("seq");
    seq.start(env.vseqr);

    phase.drop_objection(this);

  endtask

endclass : ral_stress_test


class ral_extended_test extends uvm_test;

  `uvm_component_utils(ral_extended_test)

  my_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    env = my_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);

    ral_extended_vseq seq;

    phase.raise_objection(this);

    // Wait for DUT reset to complete
    wait(env.agent.driver.vif.rst_n == 1'b1);

    // Initialize RAL mirror to specified reset values
    env.reg_model.reset();

    seq = ral_extended_vseq::type_id::create("seq");

    `uvm_info("TEST", "Starting ral_extended_test", UVM_MEDIUM)

    seq.start(env.vseqr);

    `uvm_info("TEST", "Completed ral_extended_test", UVM_MEDIUM)

    phase.drop_objection(this);

  endtask

endclass : ral_extended_test
