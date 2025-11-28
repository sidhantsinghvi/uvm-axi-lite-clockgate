class basic_seq extends uvm_sequence #(axi_lite_item);
  `uvm_object_utils(basic_seq)

  function new(string name = "basic_seq");
    super.new(name);
  endfunction

  task body();
    axi_lite_item req;

    req = axi_lite_item::type_id::create("wr0");
    start_item(req);
    req.op   = AXI_WRITE;
    req.addr = 32'h0;
    req.data = 32'h10;
    req.strb = 4'hF;
    finish_item(req);

    req = axi_lite_item::type_id::create("wr1");
    start_item(req);
    req.op   = AXI_WRITE;
    req.addr = 32'h4;
    req.data = 32'h4;
    req.strb = 4'hF;
    finish_item(req);

    req = axi_lite_item::type_id::create("rd2");
    start_item(req);
    req.op   = AXI_READ;
    req.addr = 32'h8;
    finish_item(req);

    req = axi_lite_item::type_id::create("rd0");
    start_item(req);
    req.op   = AXI_READ;
    req.addr = 32'h0;
    finish_item(req);
  endtask
endclass
