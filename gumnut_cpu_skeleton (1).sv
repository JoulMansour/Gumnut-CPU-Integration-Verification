// gumnut_cpu.sv  (LAB5 SKELETON - to be completed by the student)
//
// Top-level CPU: instantiate gumnut_core + inst_mem + data_mem and wire
// them together.  Refer to gumnut_arch_lab5.png for the block layout.
// DO NOT modify this port list; only fill in the body.

module gumnut_cpu (
    input  logic        clk_i,
    input  logic        rst_i,
    input  logic [7:0]  port_dat_i,
    output logic        int_ack,
    output logic [7:0]  port_adr_o,
    output logic [7:0]  port_data_o,
    output logic        port_we_o
);

    // ========================================================================
    //  YOUR WORK STARTS HERE
    // ========================================================================
    //
    // 1) Internal wires
    logic [11:0] inst_adr_e;
    logic [17:0] inst_dat_e;
    logic        inst_ack_e;
    logic        inst_cyc_e;
    logic        inst_stb_e;
    
    logic [7:0]  data_adr_e;
    logic [7:0]  data_dat_e;  // Data from memory -> core
    logic [7:0]  data_e;      // Data from core -> memory
    logic        data_ack_e;
    logic        data_we_e;
    logic        data_stb_e;
    logic        data_cyc_e;

    // 2) inst_mem instance
    inst_mem u_inst_mem (
        .clk_i (clk_i),
        .cyc_i (inst_cyc_e),
        .stb_i (inst_stb_e),
        .adr_i (inst_adr_e),
        .ack_o (inst_ack_e),
        .dat_o (inst_dat_e)
    );

    // 3) data_mem instance
    data_mem u_data_mem (
        .clk_i (clk_i),
        .cyc_i (data_cyc_e),
        .stb_i (data_stb_e),
        .we_i  (data_we_e),
        .adr_i (data_adr_e),
        .dat_i (data_e),       // Core's output data goes INTO memory's dat_i
        .dat_o (data_dat_e),   // Memory's output data goes OUT to Core's data_dat_i
        .ack_o (data_ack_e)
    );

    // 4) gumnut_core instance
    gumnut_core u_gumnut_core (
        .clk_i       (clk_i),
        .rst_i       (rst_i),
        .int_req     (1'b0),       // Tied to 0 as instructed
        .int_ack     (int_ack),

        // Instruction memory interface
        .inst_adr_o  (inst_adr_e),
        .inst_cyc_o  (inst_cyc_e),
        .inst_stb_o  (inst_stb_e),
        .inst_ack_i  (inst_ack_e),
        .inst_data_i (inst_dat_e),

        // Data memory interface
        .data_adr_o  (data_adr_e),
        .data_cyc_o  (data_cyc_e),
        .data_stb_o  (data_stb_e),
        .data_we_o   (data_we_e),
        .data_dat_o  (data_e),
        .data_ack_i  (data_ack_e),
        .data_dat_i  (data_dat_e),

        // I/O ports
        .port_dat_i  (port_dat_i),
        .port_adr_o  (port_adr_o),
        .port_data_o (port_data_o),
        .port_we_o   (port_we_o)
    );

    // ========================================================================
    //  YOUR WORK ENDS HERE
    // ========================================================================

endmodule
