// gumnut_core.sv  (LAB5 SKELETON - completed)

module gumnut_core (
    input   logic           clk_i,
    input   logic           int_req,        // interrupt request (tied off in LAB5)
    input   logic           rst_i,
    input   logic   [7:0]   port_dat_i,

    // Imem inputs
    input   logic   [17:0]  inst_data_i,
    input   logic           inst_ack_i,

    // Datamem inputs
    input   logic           data_ack_i,
    input   logic   [7:0]   data_dat_i,

    // Outputs to data_mem
    output  logic   [7:0]   data_adr_o,
    output  logic           data_cyc_o,
    output  logic   [7:0]   data_dat_o,
    output  logic           data_stb_o,
    output  logic           data_we_o,

    // Outputs to inst_mem
    output  logic   [11:0]  inst_adr_o,
    output  logic           inst_cyc_o,
    output  logic           inst_stb_o,

    // Interrupt acknowledge
    output  logic           int_ack,

    // External port interface
    output  logic   [7:0]   port_adr_o,
    output  logic   [7:0]   port_data_o,
    output  logic           port_we_o
);

    // ========================================================================
    //  1) Clock divider (Divide clk_i by 3)
    // ========================================================================
    logic       clkEn;
    logic [1:0] clk_div_cnt;

    always_ff @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            clk_div_cnt <= 2'b00;
            clkEn       <= 1'b0;
        end else begin
            if (clk_div_cnt == 2'b10) begin
                clk_div_cnt <= 2'b00;
                clkEn       <= 1'b1;
            end else begin
                clk_div_cnt <= clk_div_cnt + 2'b01;
                clkEn       <= 1'b0;
            end
        end
    end

    // ========================================================================
    //  2) Internal wires declarations
    // ========================================================================
    
    // Control-unit outputs (_c)
    logic       RegWrt_c;
    logic [1:0] RegMux_c;
    logic [3:0] ALUOp_c;   
    logic       ALUEn_c;
    logic       ALUFR_c;
    logic       op2_c;     
    logic       DPMux_c;
    logic       Port_we_c;
    logic       PCEn_c;
    logic [3:0] PCoper_c;  
    logic       reti_c;

    // Datapath signals (_e)
    logic [7:0]  data_dat_e;
    logic [7:0]  port_dat_e;
    logic [6:0]  op_e;
    logic [3:0]  func_e;
    logic [2:0]  count_e;
    logic        Z_flag, C_flag;
    logic        ccC_e, ccZ_e;
    logic [11:0] PC_e;
    logic [7:0]  addr_e_8bit; // Lower 8 bits for data memory
    logic [11:0] addr_e;      // Full 12 bits from IR
    logic [7:0]  disp_e;
    logic [7:0]  rsr2_e;      // Data from register file to be written out
    logic [7:0]  res_e;       // ALU result

    // ========================================================================
    //  3) Sub-module instances
    // ========================================================================
    
    // Control Unit
    control_unit u_control_unit (
        .clk_i      (clk_i), 
        .clkEn_i    (clkEn),
        .rst_i      (rst_i),
        .op_i       (op_e),
        .func_i     (func_e[2:0]), // Sliced to match 3-bit input
        .count_i    (count_e),
        .inst_ack_i (inst_ack_i),
        .data_ack_i (data_ack_i),
        .int_req    (1'b0),        // Tied off per lab instructions
        
        .op2_o      (op2_c),
        .ALUOp_o    (ALUOp_c),
        .ALUFR_o    (ALUFR_c),
        .ALUEn_o    (ALUEn_c),
        .RegWrt_o   (RegWrt_c),
        .RegMux_o   (RegMux_c),
        .reti_o     (reti_c),
        .DPMux_o    (DPMux_c),
        
        .PCEn_o     (PCEn_c),
        .PCoper_o   (PCoper_c),
        .ret_o      (),            // Unused
        
        .stb_o      (inst_stb_o),
        .cyc_o      (inst_cyc_o),
        
        .port_we_o  (Port_we_c),
        .data_we_o  (data_we_o),
        .data_stb_o (data_stb_o),
        .data_cyc_o (data_cyc_o),
        .int_ack    (int_ack)
    );

    // Processor Unit
    processor_unit u_processor_unit (
        .clk_i       (clk_i),
        .clkEn_i     (clkEn),
        .rst_i       (rst_i),
        
        .data_dat_i  (data_dat_e),
        .port_dat_i  (port_dat_e),
        .RegMux_i    (RegMux_c),
        
        .inst_ack_i  (inst_ack_i),
        .inst_dat_i  (inst_data_i),
        
        .RegWrt_i    (RegWrt_c),
        .op2_i       (op2_c),
        .DPMux_i     (DPMux_c),
        .ALUOp_i     (ALUOp_c),
        
        .intz_i      (ccZ_e),
        .intc_i      (ccC_e),
        .we          (ALUFR_c),
        .we_i        (reti_c),     // Assuming reti_c triggers interrupt flag restore
        .ALUEn_c     (ALUEn_c),
        
        .op_o        (op_e),
        .func_o      (func_e),
        .addr_o      (addr_e),
        .disp_o      (disp_e),
        
        .c_o         (C_flag),
        .z_o         (Z_flag),
        .rsr2_o      (rsr2_e),
        .res_o       (res_e),
        .count_o     (count_e)
    );

    // PC Unit
    pc_unit u_pc_unit (
        .clk_i      (clk_i),
        .clkEn_i    (clkEn),
        .rst        (rst_i),
        
        .PCoper_i   (PCoper_c),
        .PCEn_c     (PCEn_c),
        .int_c      (1'b0),        // Interrupt write tied off for Lab 5
        .carry_i    (C_flag),
        .zero_i     (Z_flag),
        .disp_o     (disp_e),      // Named _o but is an input
        .addr_o     (addr_e),      // Named _o but is an input
        
        .ccC_e      (ccC_e),
        .ccZ_e      (ccZ_e),
        .PC_o       (PC_e)
    );

    // ========================================================================
    //  4) Output port-flops
    // ========================================================================
    assign addr_e_8bit = addr_e[7:0]; // Slice for 8-bit memory/port addresses

    always_ff @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            port_we_o   <= 1'b0;
            port_adr_o  <= 8'b0;
            port_data_o <= 8'b0;
        end else if (clkEn) begin
            port_we_o <= Port_we_c;
            if (Port_we_c) begin
                port_adr_o  <= addr_e_8bit;
                port_data_o <= rsr2_e;
            end
        end
    end

    // ========================================================================
    //  5) Input port-flops
    // ========================================================================
    always_ff @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            data_dat_e <= 8'b0;
            port_dat_e <= 8'b0;
        end else if (clkEn) begin
            data_dat_e <= data_dat_i;
            port_dat_e <= port_dat_i;
        end
    end

    // ========================================================================
    //  6) Combinational tie-offs
    // ========================================================================
    assign inst_adr_o = PC_e;
    assign data_adr_o = addr_e_8bit; 
    assign data_dat_o = rsr2_e; // Data from register file to memory

endmodule
