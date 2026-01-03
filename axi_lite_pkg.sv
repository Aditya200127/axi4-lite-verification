package axi_lite_pkg;
  parameter int ADDR_W = 12;          // 4KB address space
  parameter int DATA_W = 32;
  parameter int STRB_W = DATA_W/8;

  typedef struct packed {
    logic [ADDR_W-1:0] addr;
    logic [2:0]        prot;
  } axi_aw_t;

  typedef struct packed {
    logic [DATA_W-1:0] data;
    logic [STRB_W-1:0] strb;
  } axi_w_t;

  typedef struct packed {
    logic [1:0] resp; // OKAY=00, SLVERR=10
  } axi_b_t;

  typedef struct packed {
    logic [ADDR_W-1:0] addr;
    logic [2:0]        prot;
  } axi_ar_t;

  typedef struct packed {
    logic [DATA_W-1:0] data;
    logic [1:0]        resp;
  } axi_r_t;

  // Simple function for write-strobe masking
  function automatic logic [DATA_W-1:0] apply_strb(
      input logic [DATA_W-1:0] oldv,
      input logic [DATA_W-1:0] newv,
      input logic [STRB_W-1:0] strb
  );
    logic [DATA_W-1:0] out;
    out = oldv;
    for (int i=0;i<STRB_W;i++) begin
      if (strb[i]) out[i*8 +: 8] = newv[i*8 +: 8];
    end
    return out;
  endfunction
endpackage
