class my_adapter extends uvm_reg_adapter;

  `uvm_object_utils(my_adapter)

  function new(string name = "my_adapter");
    super.new(name);

    supports_byte_enable = 0;
    provides_responses   = 0;
  endfunction

  virtual function uvm_sequence_item reg2bus(
    const ref uvm_reg_bus_op rw
  );

    bus_seq_item item;

    item = bus_seq_item::type_id::create("item");

    item.addr  = rw.addr;
    item.wdata = rw.data;
    item.wr_en = (rw.kind == UVM_WRITE);
    item.rd_en = (rw.kind == UVM_READ);

    return item;

  endfunction

  virtual function void bus2reg(
    uvm_sequence_item bus_item,
    ref uvm_reg_bus_op rw
  );

    bus_seq_item item;

    if (!$cast(item, bus_item))
      `uvm_fatal("ADAPTER", "Bus item cast failed")

    rw.addr   = item.addr;
    // rw.data   = item.rdata;
    rw.data = item.wr_en ? item.wdata : item.rdata;
    rw.kind   = item.wr_en ? UVM_WRITE : UVM_READ;
    rw.status = UVM_IS_OK;

  endfunction

endclass
