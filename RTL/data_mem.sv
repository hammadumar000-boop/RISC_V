//-----------------------------------------------------------------------------
// DATA MEMORY - RTL (parameterised)
//-----------------------------------------------------------------------------
import risc_pkg::*;


module data_memory #(
  parameter ADDR_WIDTH = 6,        //address bits (2^6 = 64 bytes)
  parameter DATA_WIDTH = 8         //data width per memory cell 
)(
  input logic         clk,                     //clock signal
  input logic         dmem_req,                //read/write enable       
  input logic         dmem_wr_en,              //write enable
  input mem_size_t    dmem_data_size,          //size of data to be read/written
  input logic [31:0]  dmem_addr,               //byte address (word - aligned)
  input logic [31:0]  dmem_wr_data,            //data to be written to memory
  input logic         dmem_zero_extend,        //zero extend for load instructions

  output logic [31:0] dmem_rd_data             //data read from memory
);


//---------------------------------------------------------------------
 // RAM declaration
//----------------------------------------------------------------------
 logic [DATA_WIDTH-1:0] mem [0:2**ADDR_WIDTH-1];

 //---------------------------------------------------------------------
 // write logic
 //---------------------------------------------------------------------
 always_ff @ (posedge clk) begin 
  if (dmem_req && dmem_wr_en) begin
    case (dmem_data_size)
    BYTE: mem[dmem_addr] <= dmem_wr_data[7:0];
    HALF_WORD: {mem[dmem_addr + 1], mem[dmem_addr]} <= dmem_wr_data[15:0];
    WORD: {mem[dmem_addr + 3], mem[dmem_addr + 2], mem[dmem_addr + 1], mem[dmem_addr]} <= dmem_wr_data[31:0];
    endcase
  end
end

//---------------------------------------------------------------------
 // read logic
 //---------------------------------------------------------------------
 always_comb begin 
  if(dmem_req && !dmem_wr_en) begin
    case (dmem_data_size)
    BYTE: dmem_rd_data = dmem_zero_extend ? {24'b0, mem[dmem_addr]} :                                  //LBU
     {{24{mem[dmem_addr][7]}}, mem[dmem_addr]};                                                             //LB


    HALF_WORD: dmem_rd_data = dmem_zero_extend ? {16'b0, mem[dmem_addr + 1], mem[dmem_addr]} :       //LHU
     {{16{mem[dmem_addr + 1][7]}}, {mem[dmem_addr + 1], mem[dmem_addr]}};                                   //LH


    WORD: dmem_rd_data = {mem[dmem_addr + 3], mem[dmem_addr + 2], mem[dmem_addr + 1], mem[dmem_addr]};       //LW
    default: dmem_rd_data = 32'd0;
    endcase

  end
  else begin
    dmem_rd_data = 32'd0;
  end
end
endmodule