class random_seq extends uvm_sequence #(axi_lite_item);
  `uvm_object_utils(random_seq)

  rand int unsigned num_ops;
  constraint c_num_ops { num_ops inside {[10:30]}; }

  function new(string name = "random_seq");
    super.new(name);
  endfunction

  task body();
    axi_lite_item req;
    if (!randomize())
      `uvm_error(get_type_name(), "Failed to randomize num_ops")

    repeat (num_ops) begin
      req = axi_lite_item::type_id::create($sformatf("rand_%0d", num_ops));
      start_item(req);
      void'(req.randomize() with {
        addr inside {32'h0, 32'h4, 32'h8};
        op dist {AXI_WRITE := 5, AXI_READ := 5};
        abuse_kind == ABUSE_NONE;
      });
      finish_item(req);
    end
  endtask
endclass
