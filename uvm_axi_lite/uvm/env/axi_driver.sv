class axi_driver extends uvm_driver #(axi_lite_item);
  `uvm_component_utils(axi_driver)

  virtual axi_lite_if vif;
  axi_env_cfg          cfg;
  uvm_analysis_port #(axi_lite_item) stim_ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    stim_ap = new("stim_ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(axi_env_cfg)::get(this, "", "cfg", cfg)) begin
      `uvm_fatal(get_type_name(), "axi_env_cfg not found")
    end
    vif = cfg.drv_vif;
  endfunction

  task run_phase(uvm_phase phase);
    axi_lite_item req;
    reset_bus();
    forever begin
      seq_item_port.get_next_item(req);
      @(posedge vif.clk iff vif.rst_n);
      case (req.op)
        AXI_WRITE: drive_write(req);
        AXI_READ:  drive_read(req);
      endcase
      axi_lite_item stim = axi_lite_item::type_id::create("stim_clone");
      stim.copy(req);
      stim_ap.write(stim);
      seq_item_port.item_done();
    end
  endtask

  task reset_bus();
    vif.awaddr  <= '0;
    vif.awvalid <= 1'b0;
    vif.wdata   <= '0;
    vif.wstrb   <= 4'h0;
    vif.wvalid  <= 1'b0;
    vif.bready  <= 1'b1;
    vif.araddr  <= '0;
    vif.arvalid <= 1'b0;
    vif.rready  <= 1'b1;
  endtask

  task automatic drive_write(axi_lite_item req);
    int aw_lat = 0;
    int w_lat  = 0;

    if (req.abuse_kind == ABUSE_ILLEGAL_ADDR)
      req.addr = 32'hFFFF_FFFC;

    // Address phase
    vif.awaddr  <= req.addr;
    vif.awvalid <= 1'b1;

    do begin
      @(posedge vif.clk);
      aw_lat++;
      if (req.abuse_kind == ABUSE_EARLY_VALID_DROP && aw_lat == 1) begin
        vif.awvalid <= 1'b0;
      end else if (req.abuse_kind == ABUSE_EARLY_VALID_DROP && aw_lat == 2) begin
        vif.awvalid <= 1'b1;
      end
    end while (!(vif.awvalid && vif.awready && vif.rst_n));
    @(posedge vif.clk);
    vif.awvalid <= 1'b0;

    if (req.abuse_kind == ABUSE_RESET_DURING_WRITE && cfg.reset_event != null)
      cfg.reset_event.trigger();

    // Data phase
    vif.wdata  <= req.data;
    vif.wstrb  <= req.strb;
    vif.wvalid <= 1'b1;
    do begin
      @(posedge vif.clk);
      w_lat++;
    end while (!(vif.wvalid && vif.wready && vif.rst_n));
    @(posedge vif.clk);
    vif.wvalid <= 1'b0;

    // Response phase
    if (req.abuse_kind == ABUSE_STALL_READY) begin
      vif.bready <= 1'b0;
      repeat (3) @(posedge vif.clk);
    end
    vif.bready <= 1'b1;
    @(posedge vif.clk iff (vif.bvalid && vif.bready));
    vif.bready <= 1'b1;
  endtask

  task automatic drive_read(axi_lite_item req);
    if (req.abuse_kind == ABUSE_ILLEGAL_ADDR)
      req.addr = 32'hFFFF_FFFC;

    vif.araddr  <= req.addr;
    vif.arvalid <= 1'b1;

    do begin
      @(posedge vif.clk);
    end while (!(vif.arvalid && vif.arready && vif.rst_n));
    @(posedge vif.clk);
    vif.arvalid <= 1'b0;

    if (req.abuse_kind == ABUSE_STALL_READY) begin
      vif.rready <= 1'b0;
      repeat (3) @(posedge vif.clk);
    end
    vif.rready <= 1'b1;
    @(posedge vif.clk iff (vif.rvalid && vif.rready));
  endtask
endclass
