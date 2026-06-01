module control (
    input logic clk,
    input logic rst
);
  logic [4:0] rs1, rs2, rsd;
  logic [2:0] op_type;
  logic [1:0] op_class;
  logic [3:0] op;
  logic [11:0] imm12;
  logic [19:0] imm20;

  logic [31:0] pc_reg;
  logic [31:0] next_pc;

  logic [31:0] inst_out_word;
  logic ebreak_ecall;

  always @(posedge clk) begin
    if (rst) begin
      pc_reg <= 32'h0000_0000;
    end else begin
      pc_reg <= next_pc;
    end
  end

  mem insts (
      .clk     (clk),
      .write   (1'b0),
      .in_word (32'd0),
      .addr    (pc_reg),
      .mask    (4'b0000),
      .out_word(inst_out_word)
  );

  decoder d (
      .inst    (inst_out_word),
      .op_type (op_type),
      .op_class(op_class),
      .op      (op),
      .rs2     (rs2),
      .rs1     (rs1),
      .rsd     (rsd),
      .imm12   (imm12),
      .imm20   (imm20)
  );

  data da (
      .clk         (clk),
      .rs1         (rs1),
      .rs2         (rs2),
      .rsd         (rsd),
      .op_type     (op_type),
      .op_class    (op_class),
      .op          (op),
      .imm12       (imm12),
      .imm20       (imm20),
      .in_pc       (pc_reg),
      .out_pc      (next_pc),
      .ebreak_ecall(ebreak_ecall)
  );
endmodule
