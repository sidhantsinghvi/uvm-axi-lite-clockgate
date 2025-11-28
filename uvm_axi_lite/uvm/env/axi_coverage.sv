`uvm_analysis_imp_decl(_obs)
`uvm_analysis_imp_decl(_stim)

class axi_coverage extends uvm_component;
  `uvm_component_utils(axi_coverage)

  uvm_analysis_imp_obs  #(axi_lite_item, axi_coverage) obs_export;
  uvm_analysis_imp_stim #(axi_lite_item, axi_coverage) stim_export;
  virtual axi_lite_if vif;
  axi_env_cfg cfg;
  axi_lite_item last_obs;
  axi_abuse_e   last_abuse;

  covergroup cg_trans;
    coverpoint last_obs.op;
    coverpoint last_obs.addr[3:2] {
      bins reg0 = {2'b00};
      bins reg1 = {2'b01};
      bins reg2 = {2'b10};
      bins others = default;
    }
    coverpoint last_obs.latency_cycles {
      bins no_wait = {0};
      bins backpressure = {[1:15]};
    }
    coverpoint last_obs.data[1:0];
    cross last_obs.op, last_obs.addr[3:2];
  endgroup

  covergroup cg_abuse;
    coverpoint int'(last_abuse) {
      bins none   = {ABUSE_NONE};
      bins early  = {ABUSE_EARLY_VALID_DROP};
      bins stall  = {ABUSE_STALL_READY};
      bins rst    = {ABUSE_RESET_DURING_WRITE};
      bins ill    = {ABUSE_ILLEGAL_ADDR};
    }
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    obs_export  = new("obs_export", this);
    stim_export = new("stim_export", this);
    last_obs    = axi_lite_item::type_id::create("last_obs");
    cg_trans    = new();
    cg_abuse    = new();
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(axi_env_cfg)::get(this, "", "cfg", cfg))
      `uvm_fatal(get_type_name(), "axi_env_cfg missing")
    vif = cfg.drv_vif;
  endfunction

  function void write_obs(axi_lite_item t);
    if (!cfg.enable_coverage)
      return;
    last_obs.copy(t);
    cg_trans.sample();
  endfunction

  function void write_stim(axi_lite_item t);
    if (!cfg.enable_coverage)
      return;
    last_abuse = t.abuse_kind;
    cg_abuse.sample();
  endfunction
endclass
