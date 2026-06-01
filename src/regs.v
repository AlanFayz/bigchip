module regs (
    input               clk,
    input               reg_write,
    input        [ 4:0] rs1,
    input        [ 4:0] rs2,
    input        [ 4:0] rd,
    input        [31:0] rd_data,
    output logic [31:0] rs1_data,
    output logic [31:0] rs2_data
);

  logic [31:0] registers[32];

  assign rs1_data = (rs1 == 5'd0) ? 32'h0 : registers[rs1];
  assign rs2_data = (rs2 == 5'd0) ? 32'h0 : registers[rs2];

  always @(posedge clk) begin
    if (reg_write && (rd != 5'd0)) begin
      registers[rd] <= rd_data;
    end
  end
endmodule







