class my_reg_block extends uvm_reg_block;

  `uvm_object_utils(my_reg_block)
  
  rand my_reg ctrl_reg;
  rand my_reg status_reg;
  rand my_reg config_reg;
  rand my_reg irq_enable_reg;
  rand my_reg irq_status_reg;
  rand my_reg data_reg;

  function new(string name = "my_reg_block");
    super.new(name, UVM_NO_COVERAGE);
  endfunction
    
  virtual function void build();
    
    // CTRL_REG: RW
    ctrl_reg = my_reg::type_id::create("ctrl_reg");
    ctrl_reg.configure(this);
    ctrl_reg.access = "RW";
    ctrl_reg.reset_value = 32'h00000000;
    ctrl_reg.build();
    
    // STATUS_REG: RO
    status_reg = my_reg::type_id::create("status_reg");
    status_reg.configure(this);
    status_reg.access = "RO";
    status_reg.reset_value = 32'h00000000;
    status_reg.build();
    
    // CONFIG_REG: RW
    config_reg = my_reg::type_id::create("config_reg");
    config_reg.configure(this);
    config_reg.access = "RW";
    config_reg.reset_value = 32'h00000001;
    config_reg.build();
    
    // IRQ_ENABLE_REG: RW
    irq_enable_reg = my_reg::type_id::create("irq_enable_reg");
    irq_enable_reg.configure(this);
    irq_enable_reg.access = "RW";
    irq_enable_reg.reset_value = 32'h00000000;
    irq_enable_reg.build();
    
    // IRQ_STATUS_REG: W1C
    irq_status_reg = my_reg::type_id::create("irq_status_reg");
    irq_status_reg.configure(this);
    irq_status_reg.access = "W1C";
    irq_status_reg.reset_value = 32'h00000000;
    irq_status_reg.build();
    
    // DATA_REG: RW
    data_reg = my_reg::type_id::create("data_reg");
    data_reg.configure(this);
    data_reg.access = "RW";
    data_reg.reset_value = 32'h00000000;
    data_reg.build();
    
    // Address map
    default_map = create_map("default_map",0,4,UVM_LITTLE_ENDIAN);
    
    default_map.add_reg(ctrl_reg,       'h00, "RW");
    default_map.add_reg(status_reg,     'h04, "RO");
    default_map.add_reg(config_reg,     'h08, "RW");
    default_map.add_reg(irq_enable_reg, 'h0C, "RW");
    default_map.add_reg(irq_status_reg, 'h10, "RW");
    default_map.add_reg(data_reg,       'h14, "RW");
    
    lock_model();
  
  endfunction

endclass
