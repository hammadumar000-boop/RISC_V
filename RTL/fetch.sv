//------------------------------------------------------------
// fetch - RTL (refined)
//------------------------------------------------------------



module fetch(
  input logic  clk,
  input logic  reset_n,

  input  logic [31:0] pc,                //program counter input
  output logic  imem_req,                //instruction memory request 


  output logic [31:0] imem_addr,        //address to instruction memory
  input logic  [31:0] imem_data,        //data read from memory
  output logic [31:0] instruction       //decoded instruction
);


//-------------------------------------------------------------
// internal request register
//-------------------------------------------------------------
logic req_reg;

always_ff @ (posedge clk or negedge reset_n) begin
  if (!reset_n) begin
    req_reg <= 1'b0;
  end else begin
    req_reg <= 1'b1;     //start fetchhing instructions after reset 
  end
end
 
assign imem_req = req_reg;
assign imem_addr = pc;
assign instruction = imem_data;

endmodule