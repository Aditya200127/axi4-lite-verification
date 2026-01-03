`timescale 1ns/1ps
import axi_lite_pkg::*;

module axi_lite_master_bfm(
  input  logic              clk,
  input  logic              rst_n,

  // AW
  output logic [ADDR_W-1:0] m_awaddr,
  output logic              m_awvalid,
  input  logic              m_awready,

  // W
  output logic [DATA_W-1:0] m_wdata,
  output logic [STRB_W-1:0] m_wstrb,
  output logic              m_wvalid,
  input  logic              m_wready,

  // B
  input  logic [1:0]        m_bresp,
  input  logic              m_bvalid,
  output logic              m_bready,

  // AR
  output logic [ADDR_W-1:0] m_araddr,
  output logic              m_arvalid,
  input  logic              m_arready,

  // R
  input  logic [DATA_W-1:0] m_rdata,
  input  logic [1:0]        m_rresp,
  input  logic              m_rvalid,
  output logic              m_rready
);

  // Default idle
  initial begin
    m_awaddr  = '0; m_awvalid = 0;
    m_wdata   = '0; m_wstrb   = '0; m_wvalid = 0;
    m_bready  = 0;
    m_araddr  = '0; m_arvalid = 0;
    m_rready  = 0;
  end

  task automatic axi_write(input logic [ADDR_W-1:0] addr,
                           input logic [DATA_W-1:0] data,
                           input logic [STRB_W-1:0] strb = '1,
                           output logic [1:0] resp);
    // Drive AW
    @(posedge clk);
    m_awaddr  <= addr;
    m_awvalid <= 1'b1;
    // Wait for AW handshake
    while (!(m_awvalid && m_awready)) @(posedge clk);
    m_awvalid <= 1'b0;

    // Drive W
    m_wdata  <= data;
    m_wstrb  <= strb;
    m_wvalid <= 1'b1;
    while (!(m_wvalid && m_wready)) @(posedge clk);
    m_wvalid <= 1'b0;

    // Accept B
    m_bready <= 1'b1;
    while (!m_bvalid) @(posedge clk);
    resp = m_bresp;
    @(posedge clk);
    m_bready <= 1'b0;
  endtask

  task automatic axi_read(input logic [ADDR_W-1:0] addr,
                          output logic [DATA_W-1:0] data,
                          output logic [1:0] resp);
    @(posedge clk);
    m_araddr  <= addr;
    m_arvalid <= 1'b1;
    while (!(m_arvalid && m_arready)) @(posedge clk);
    m_arvalid <= 1'b0;

    // Accept R
    m_rready <= 1'b1;
    while (!m_rvalid) @(posedge clk);
    data = m_rdata;
    resp = m_rresp;
    @(posedge clk);
    m_rready <= 1'b0;
  endtask

endmodule
