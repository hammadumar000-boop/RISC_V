//-----------------------------------------------------------------------
// BRANCH CONTROL UNIT - RTL 
//-----------------------------------------------------------------------

import risc_pkg::*;

module branch_control(

//operands to compare
  input logic [31:0] opr_a,          //data from source register 1
  input logic [31:0] opr_b,          //data from source register 2

  //branch instruction info
  input logic is_b_type,
  input logic [2:0] funct3,          //funct3 field from instruction

  //result
  output logic branch_taken          //branch taken signal
);


//signed interpretations
logic signed [31:0] a_signed, b_signed;      //signed versions of operands
assign a_signed = opr_a;          //assign first operand to signed version
assign b_signed = opr_b;          //assign second operand to signed version

logic taken;  //internal signal to determine if branch is taken

always_comb begin
  
  taken = 1'b0;  //default to not taken

  case (funct3)
  B_BEQ: taken = (opr_a == opr_b);  //branch if equal
  B_BNE: taken = (opr_a != opr_b);  //branch if not equal
  B_BLT: taken = (a_signed < b_signed);  //branch if less than (signed)
  B_BGE: taken = (a_signed >= b_signed); //branch if greater than or equal (signed)
  B_BLTU: taken = (opr_a < opr_b);  //branch if less than (unsigned)
  B_BGEU: taken = (opr_a >= opr_b); //branch if greater than or equal (unsigned)
  endcase
end

assign branch_taken = is_b_type & taken;  //branch taken if it's a B-type instruction and the condition is met

endmodule