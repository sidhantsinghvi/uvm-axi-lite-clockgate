class abuse_seq extends uvm_sequence #(axi_lite_item);
  `uvm_object_utils(abuse_seq)

  function new(string name = "abuse_seq");
    super.new(name);
  endfunction

  task body();
    send_abuse(ABUSE_EARLY_VALID_DROP, AXI_WRITE, 32'h0, 32'hAA55_AA55);
    send_abuse(ABUSE_STALL_READY, AXI_WRITE, 32'h4, 32'h1122_3344);
    send_abuse(ABUSE_RESET_DURING_WRITE, AXI_WRITE, 32'h0, 32'h1);
    send_abuse(ABUSE_ILLEGAL_ADDR, AXI_READ, 32'h100, 32'h0);
  endtask

  task automatic send_abuse(axi_abuse_e abuse, axi_op_e op, bit [31:0] addr, bit [31:0] data);
    axi_lite_item req = axi_lite_item::type_id::create($sformatf("abuse_%0d", abuse));
    start_item(req);
    req.op         = op;
    req.addr       = addr;
    req.data       = data;
    req.abuse_kind = abuse;
    req.strb       = 4'hF;
    finish_item(req);
  endtask
endclass
