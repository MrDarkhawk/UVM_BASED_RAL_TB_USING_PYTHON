class ral_virtual_sequencer extends uvm_sequencer;

  `uvm_component_utils(ral_virtual_sequencer)

  bus_sequencer bus_sqr;
  my_reg_block  reg_model;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

endclass
