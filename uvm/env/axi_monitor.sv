typedef struct packed {
  bit [31:0] addr;
  int        latency;
} aw_info_t;

typedef aw_info_t ar_info_t;

class axi_monitor extends uvm_component;
  `uvm_component_utils(axi_monitor)

  virtual axi_lite_if vif;
  axi_env_cfg          cfg;

  uvm_analysis_port #(axi_lite_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(axi_env_cfg)::get(this, "", "cfg", cfg))
      `uvm_fatal(get_type_name(), "axi_env_cfg not found")
    vif = cfg.drv_vif;
  endfunction

  task run_phase(uvm_phase phase);
    aw_info_t aw_fifo[$];
    ar_info_t ar_fifo[$];
    int aw_wait = 0;
    int w_wait  = 0;
    int ar_wait = 0;
    int r_wait  = 0;
    bit aw_tracking = 0;
    bit w_tracking  = 0;
    bit ar_tracking = 0;
    bit r_tracking  = 0;

    forever begin
      @(posedge vif.clk);
      if (!vif.rst_n) begin
        aw_fifo.delete();
        ar_fifo.delete();
        aw_tracking = 0;
        w_tracking  = 0;
        ar_tracking = 0;
        r_tracking  = 0;
        aw_wait     = 0;
        w_wait      = 0;
        ar_wait     = 0;
        r_wait      = 0;
        continue;
      end

      if (vif.awvalid && !aw_tracking) begin
        aw_tracking = 1;
        aw_wait     = 0;
      end
      if (aw_tracking && !(vif.awvalid && vif.awready))
        aw_wait++;
      if (vif.awvalid && vif.awready) begin
        aw_info_t info;
        info.addr    = vif.awaddr;
        info.latency = aw_wait;
        aw_fifo.push_back(info);
        aw_tracking = 0;
      end

      if (vif.wvalid && !w_tracking) begin
        w_tracking = 1;
        w_wait     = 0;
      end
      if (w_tracking && !(vif.wvalid && vif.wready))
        w_wait++;
      if (vif.wvalid && vif.wready) begin
        axi_lite_item tx = axi_lite_item::type_id::create("wr_tx", this);
        tx.op   = AXI_WRITE;
        tx.addr = aw_fifo.size() ? aw_fifo.pop_front().addr : 32'hXXXX_XXXX;
        tx.data = vif.wdata;
        tx.strb = vif.wstrb;
        tx.latency_cycles = w_wait;
        tx.abuse_kind = ABUSE_NONE;
        tx.obs_reg0 = vif.reg0;
        tx.obs_reg1 = vif.reg1;
        tx.obs_reg2 = vif.reg2;
        ap.write(tx);
        w_tracking = 0;
      end

      if (vif.arvalid && !ar_tracking) begin
        ar_tracking = 1;
        ar_wait     = 0;
      end
      if (ar_tracking && !(vif.arvalid && vif.arready))
        ar_wait++;
      if (vif.arvalid && vif.arready) begin
        ar_info_t info;
        info.addr    = vif.araddr;
        info.latency = ar_wait;
        ar_fifo.push_back(info);
        ar_tracking = 0;
      end

      if (vif.rvalid && !r_tracking) begin
        r_tracking = 1;
        r_wait     = 0;
      end
      if (r_tracking && !(vif.rvalid && vif.rready))
        r_wait++;
      if (vif.rvalid && vif.rready) begin
        axi_lite_item tx = axi_lite_item::type_id::create("rd_tx", this);
        tx.op   = AXI_READ;
        tx.addr = ar_fifo.size() ? ar_fifo.pop_front().addr : 32'hXXXX_XXXX;
        tx.data = vif.rdata;
        tx.latency_cycles = r_wait;
        tx.obs_reg0 = vif.reg0;
        tx.obs_reg1 = vif.reg1;
        tx.obs_reg2 = vif.reg2;
        ap.write(tx);
        r_tracking = 0;
      end
    end
  endtask
endclass
