//----------------------------------------------------------------------------------
// Register file - RTL
//----------------------------------------------------------------------------------

module register_file(
  input logic clk,                       //clock signal
  input logic reset_n,                   //active low reset signal

  // read register addresses
  input logic [4:0] rs1_addr,            //source register 1 address
  input logic [4:0] rs2_addr,            //source register 2 address

  //write port
  input logic [4:0] rd_addr,             //destination register address
  input logic [31:0] wr_data,            //data to be written to destination register
  input logic rf_wr_en,              //register write enable signal


  //read data outputs
  output logic [31:0] rs1_data,          //data read from source register 1
  output logic [31:0] rs2_data           //data read from source register 2
);

//-------------------------------------------------------------
// 32 x 32-bit register file declaration
//-------------------------------------------------------------
logic [31:0] regs [31:0];            //32 registers, each 32 bits wide


//-------------------------------------------------------------
// Read and write logic
//-------------------------------------------------------------

always_ff @ (posedge clk or negedge reset_n) begin
  if (!reset_n) begin
    // Reset all registers to zero on reset
    for (int i = 0; i < 32; i++) begin
      regs[i] <= 32'd0;
    end
  end else if (rf_wr_en && (rd_addr != 5'd0)) begin
    // Write data to the destination register if write enable is high and rd_addr is not zero
    regs[rd_addr] <= wr_data;
  end
end

//-------------------------------------------------------------
// Read data from source registers
//-------------------------------------------------------------
assign rs1_data = regs[rs1_addr]; // Read data from source register 1
assign rs2_data = regs[rs2_addr]; // Read data from source register 2

endmodule