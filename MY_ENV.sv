class my_env extends uvm_env;

  `uvm_component_utils(my_env)

  bus_agent agent;

  my_reg_block reg_model;
  my_adapter adapter;
  ral_virtual_sequencer vseqr;

  ral_coverage coverage;
  
  uvm_reg_predictor #(bus_seq_item) predictor;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    
    vseqr = ral_virtual_sequencer::type_id::create("vseqr", this);
    agent = bus_agent::type_id::create("agent", this);

    reg_model = my_reg_block::type_id::create("reg_model");
    reg_model.build();

    adapter = my_adapter::type_id::create("adapter");

    predictor = uvm_reg_predictor #(bus_seq_item)::type_id::create("predictor", this);

    coverage = ral_coverage::type_id::create("ral_coverage",this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    // Connect RAL to bus sequencer
    reg_model.default_map.set_sequencer(agent.sequencer,adapter);

    // Explicit prediction
    predictor.map     = reg_model.default_map;
    predictor.adapter = adapter;

    agent.monitor.ap.connect(predictor.bus_in);
    
    agent.monitor.ap.connect(coverage.analysis_export);
    
    vseqr.bus_sqr   = agent.sequencer;
    vseqr.reg_model = reg_model;
  endfunction

endclass
