class my_reg extends uvm_reg;

  `uvm_object_utils(my_reg)

  rand uvm_reg_field data;
  string access = "RW";
  uvm_reg_data_t reset_value = 32'h0;
  
  function new(string name = "my_reg");
    super.new(name, 32, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();

    data = uvm_reg_field::type_id::create("data");

    data.configure(
      this,
      32,             // Width
      0,              // LSB
      access,         // Access
      0,              // Volatile
      reset_value,    // Reset
      1,              // Has reset
      1,              // Randomizable
      0               // Individually accessible
    );

  endfunction

endclass
