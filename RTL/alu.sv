//----------------------------------------------------------------------------
//ALU - RTL 
//----------------------------------------------------------------------------

import risc_pkg::*;  //import RISC-V package for opcode and ALU operation definitions

module alu(

//operands
  input logic [31:0] alu_a,                //first operand
  input logic [31:0] alu_b,                //second operand

  //operation selector
  input alu_op_t alu_op,              //ALU operation selector

  //result output
  output logic [31:0] alu_res        //result of ALU operation
);


//-------------------------------------------------------------
// internal signed versions for arithmetic comparison/shift
//-------------------------------------------------------------
logic signed [31:0] signed_a;      //signed version of first operand
logic signed [31:0] signed_b;      //signed version of second operand

assign signed_a = alu_a;          //assign first operand to signed version
assign signed_b = alu_b;          //assign second operand to signed version


//-------------------------------------------------------------
// ALU operation logic
//-------------------------------------------------------------
always_comb begin
  //default assignment before case to avoid latches

  alu_res = 32'd0;  //default result is zero

  case (alu_op)
    ADD:  alu_res = alu_a + alu_b;                 //addition
    SUB:  alu_res = alu_a - alu_b;                 //subtraction

    SLL:  alu_res = alu_a << alu_b[4:0];           //logical left shift
    SLT:  alu_res = (signed_a < signed_b) ? 32'd1 : 32'd0; //set less than (signed)
    SLTU: alu_res = (alu_a < alu_b) ? 32'd1 : 32'd0;       //set less than (unsigned)
    SRL:  alu_res = alu_a >> alu_b[4:0];           //logical right shift
    SRA:  alu_res = signed_a >>> signed_b[4:0];    //arithmetic right shift

    XOR:  alu_res = alu_a ^ alu_b;                 //bitwise XOR
    OR:   alu_res = alu_a | alu_b;                 //bitwise OR
    AND:  alu_res = alu_a & alu_b;                 //bitwise AND
    default: alu_res = 32'd0;                      //default case, result is zero
  endcase
end
endmodule