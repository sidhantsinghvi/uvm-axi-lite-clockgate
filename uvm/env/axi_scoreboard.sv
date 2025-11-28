class axi_scoreboard extends uvm_component;
  `uvm_component_utils(axi_scoreboard)

  uvm_analysis_imp #(axi_lite_item, axi_scoreboard) analysis_export;
  virtual axi_lite_if vif;
  axi_env_cfg cfg;

  bit [31:0] exp_reg0;
  bit [31:0] exp_reg1;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    analysis_export = new("analysis_export", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(axi_env_cfg)::get(this, "", "cfg", cfg))
      `uvm_fatal(get_type_name(), "axi_env_cfg not provided")
    vif = cfg.drv_vif;
  endfunction

  virtual function void write(axi_lite_item t);
    if (!vif.rst_n) begin
      exp_reg0 = '0;
      exp_reg1 = '0;
      return;
    end

    case (t.op)
      AXI_WRITE: begin
        case (t.addr[3:2])
          2'b00: if (t.strb[0]) exp_reg0 = t.data;
          2'b01: if (t.strb[0]) exp_reg1 = t.data;
          default: ;
        endcase
      end
      AXI_READ: begin
        bit [31:0] exp;
        case (t.addr[3:2])
          2'b00: exp = exp_reg0;
          2'b01: exp = exp_reg1;
          2'b10: exp = exp_reg0 + exp_reg1;
          default: exp = 32'hDEAD_BEEF;
        endcase
        if (t.data !== exp)
          `uvm_error(get_type_name(), $sformatf("Read mismatch addr %0h exp %0h got %0h", t.addr, exp, t.data))
      end
    endcase

    if (t.obs_reg2 !== (t.obs_reg0 + t.obs_reg1)) begin
      `uvm_error(get_type_name(), $sformatf("reg2 mismatch obs: %0h + %0h != %0h",
                  t.obs_reg0, t.obs_reg1, t.obs_reg2))
    end
  endfunction
endclass
