class axi_env extends uvm_env;
  `uvm_component_utils(axi_env)

  axi_env_cfg   cfg;
  axi_agent     agent;
  axi_scoreboard scb;
  axi_coverage   cov;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(axi_env_cfg)::get(this, "", "cfg", cfg))
      `uvm_fatal(get_type_name(), "axi_env_cfg required")

    agent = axi_agent    ::type_id::create("agent", this);
    scb   = axi_scoreboard::type_id::create("scb", this);
    if (cfg.enable_coverage)
      cov = axi_coverage::type_id::create("cov", this);

    uvm_config_db#(axi_env_cfg)::set(this, "agent", "cfg", cfg);
    uvm_config_db#(axi_env_cfg)::set(this, "scb",   "cfg", cfg);
    if (cov != null)
      uvm_config_db#(axi_env_cfg)::set(this, "cov", "cfg", cfg);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agent.ap.connect(scb.analysis_export);
    if (cov != null) begin
      agent.ap.connect(cov.obs_export);
      agent.drv.stim_ap.connect(cov.stim_export);
    end
  endfunction
endclass
