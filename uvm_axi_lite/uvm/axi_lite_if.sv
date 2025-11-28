interface axi_lite_if #(parameter ADDR_WIDTH = 32, DATA_WIDTH = 32) (input logic clk, input logic rst_n);
  // Write address channel
  logic [ADDR_WIDTH-1:0] awaddr;
  logic                  awvalid;
  logic                  awready;
  // Write data channel
  logic [DATA_WIDTH-1:0] wdata;
  logic [(DATA_WIDTH/8)-1:0] wstrb;
  logic                      wvalid;
  logic                      wready;
  // Write response channel
  logic [1:0] bresp;
  logic       bvalid;
  logic       bready;
  // Read address channel
  logic [ADDR_WIDTH-1:0] araddr;
  logic                  arvalid;
  logic                  arready;
  // Read data channel
  logic [DATA_WIDTH-1:0] rdata;
  logic [1:0]            rresp;
  logic                  rvalid;
  logic                  rready;

  logic                  gated_clk;
  logic [DATA_WIDTH-1:0] reg0;
  logic [DATA_WIDTH-1:0] reg1;
  logic [DATA_WIDTH-1:0] reg2;

  modport dut (
    input  clk, rst_n,
    input  awaddr, awvalid, wdata, wstrb, wvalid, bready,
    input  araddr, arvalid, rready,
    output awready, wready, bresp, bvalid,
    output arready, rdata, rresp, rvalid,
    output gated_clk, reg0, reg1, reg2
  );

  modport drv (
    input  clk, rst_n, awready, wready, bvalid, bresp,
    input  arready, rvalid, rdata, rresp, gated_clk,
    output awaddr, awvalid, wdata, wstrb, wvalid, bready,
    output araddr, arvalid, rready
  );

  modport mon (
    input clk, rst_n,
    input awaddr, awvalid, awready,
    input wdata, wstrb, wvalid, wready,
    input bresp, bvalid, bready,
    input araddr, arvalid, arready,
    input rdata, rresp, rvalid, rready,
    input gated_clk, reg0, reg1, reg2
  );
endinterface
