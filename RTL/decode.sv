//---------------------------------------------------------------------------------
// Decode - RTL (refined)
//---------------------------------------------------------------------------------

import risc_pkg::*;

module decode(
  

  input  logic [31:0] instruction,        //instruction to be decoded from IF stage

// decoded fields 
  output logic [4:0] rs1_addr,           //source register 1 address
  output logic [4:0] rs2_addr,           //source register 2 address
  output logic [4:0] rd_addr,            //destination register address
  output logic [31:0] immediate,         // finalimmediate value
  output logic [6:0] opcode,             //opcode field
  output logic [2:0] funct3,             //funct3 field
  output logic [6:0] funct7,             //funct7 field
  output logic r_type,
  output logic i_type,
  output logic s_type,
  output logic b_type,
  output logic u_type,
  output logic j_type
);

//-----------------------------------------------------------------
// internal signals
//-----------------------------------------------------------------


logic [31:0] imm_i_type;
logic [31:0] imm_s_type;
logic [31:0] imm_b_type;
logic [31:0] imm_u_type;
logic [31:0] imm_j_type;

//-----------------------------------------------------------------
// extract base fields from instruction
//-----------------------------------------------------------------

assign opcode = instruction[6:0];            //extract opcode from instruction
assign rd_addr = instruction[11:7];          //read destination register address from instruction
assign funct3 = instruction[14:12];          //extract funct3 from instruction    
assign rs1_addr = instruction[19:15];        //extract source register 1 address from instruction
assign rs2_addr = instruction[24:20];        //extract source register 2 address from instruction
assign funct7 = instruction[31:25];          //extract funct7 from instruction


//-----------------------------------------------------------------
// immediate value extraction for various instruction types
//-----------------------------------------------------------------

assign imm_i_type = {{20{instruction[31]}}, instruction[31:20]};  //sign-extend immediate for I-type
assign imm_s_type = {{21{instruction[31]}}, instruction[30:25], instruction[11:7]};  //sign-extend immediate for S-type
assign imm_b_type = {{20{instruction[31]}}, instruction[7], instruction[30:25], instruction[11:8], 1'b0};  //sign-extend immediate for B-type
assign imm_u_type = {instruction[31:12], 12'b0};  //immediate for U-type
assign imm_j_type = {{12{instruction[31]}}, instruction[19:12], instruction[20], instruction[30:21], 1'b0};  //sign-extend immediate for J-type   

//-----------------------------------------------------------------
// instruction type detection (by opcode)
//-----------------------------------------------------------------

always_comb begin 
  r_type = 1'b0;
  i_type = 1'b0;
  s_type = 1'b0;
  b_type = 1'b0;
  u_type = 1'b0;
  j_type = 1'b0;

  case (opcode)
OPCODE_R_TYPE: r_type = 1'b1;
OPCODE_I_LOAD,
OPCODE_I_ALU,
OPCODE_I_JALR: i_type = 1'b1;
OPCODE_S_TYPE: s_type = 1'b1;
OPCODE_B_TYPE: b_type = 1'b1;
OPCODE_LUI,
OPCODE_AUIPC: u_type = 1'b1;
OPCODE_JAL: j_type = 1'b1;
  endcase
end


//-----------------------------------------------------------------
// final immediate value selection based on instruction type
//-----------------------------------------------------------------

assign immediate = (r_type) ? 32'b0 :
                   (i_type) ? imm_i_type :
                   (s_type) ? imm_s_type :
                   (b_type) ? imm_b_type :
                   (u_type) ? imm_u_type :
                              imm_j_type;

endmodule