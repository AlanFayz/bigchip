typedef enum logic [2:0] {
  TYPE_R,
  TYPE_I,
  TYPE_S,
  TYPE_B,
  TYPE_U,
  TYPE_J
} inst_type_e;

typedef enum logic [1:0] {
  ARITHMETIC,
  MEMORY,
  CONTROL,
  OTHER
} inst_class_e;

typedef enum logic [3:0] {
  ADD,
  SUB,
  SLL,
  SLT,
  SLTU,
  XOR,
  SRL,
  SRA,
  OR,
  AND
} inst_arithmetic_e;

typedef enum logic [3:0] {
  LB,
  LBU,
  LH,
  LHU,
  LW,
  SB,
  SH,
  SW
} inst_memory_e;

typedef enum logic [3:0] {
  BEQ,
  BNE,
  BLT,
  BLTU,
  BGE,
  BGEU,
  JAL,
  JALR
} inst_control_e;

typedef enum logic [3:0] {
  AUIPC,
  LUI,
  EBREAK_ECALL
} inst_other_e;

module decoder (
    input [31 : 0] inst,
    output logic [2 : 0] op_type,
    output logic [1 : 0] op_class,
    output logic [3 : 0] op,
    output [4 : 0] rs2,
    output [4 : 0] rs1,
    output [4 : 0] rsd,
    output logic [11 : 0] imm12,
    output logic [19 : 0] imm20
);
  wire [6 : 0] opcode = inst[6:0];
  wire [2 : 0] funct3 = inst[14:12];
  wire [6 : 0] funct7 = inst[31:25];

  assign rs2 = inst[24:20];
  assign rs1 = inst[19:15];
  assign rsd = inst[11:7];

  always_comb begin
    op_type  = 3'b0;
    op_class = 2'b0;
    op       = 4'b0;

    imm12    = inst[31:20];
    imm20    = inst[31:12];

    case (opcode)
      7'b0110011: begin  // ARITHMETIC_R
        op_type  = TYPE_R;
        op_class = ARITHMETIC;

        case (funct3)
          3'b000: begin
            if (funct7 == 0) op = ADD;
            else op = SUB;
          end
          3'b111:  op = AND;
          3'b110:  op = OR;
          3'b100:  op = XOR;
          3'b001:  op = SLL;
          3'b101: begin
            if (funct7 == 0) op = SRL;
            else op = SRA;
          end
          3'b010:  op = SLT;
          3'b011:  op = SLTU;
          default: op = 0;
        endcase
      end

      7'b0010011: begin  // ARITHMETIC_I
        op_type  = TYPE_I;
        op_class = ARITHMETIC;

        case (funct3)
          3'b000:  op = ADD;
          3'b111:  op = AND;
          3'b110:  op = OR;
          3'b100:  op = XOR;
          3'b010:  op = SLT;
          3'b011:  op = SLTU;
          3'b001:  op = SLL;
          3'b101: begin
            if (funct7 == 0) op = SRL;
            else op = SRA;
          end
          default: op = 0;
        endcase
      end

      7'b0000011: begin  // MEMORY_I
        op_type  = TYPE_I;
        op_class = MEMORY;

        case (funct3)
          3'b000:  op = LB;
          3'b100:  op = LBU;
          3'b001:  op = LH;
          3'b101:  op = LHU;
          3'b010:  op = LW;
          default: op = 0;
        endcase
      end

      7'b0100011: begin  // MEMORY_S
        op_type  = TYPE_S;
        op_class = MEMORY;
        imm12    = {inst[31:25], inst[11:7]};

        case (funct3)
          3'b000:  op = SB;
          3'b001:  op = SH;
          3'b010:  op = SW;
          default: op = 0;
        endcase
      end

      7'b1100011: begin  // CONTROL_B
        op_type  = TYPE_B;
        op_class = CONTROL;
        imm12    = {inst[31], inst[7], inst[30:25], inst[11:8]};

        case (funct3)
          3'b000:  op = BEQ;
          3'b001:  op = BNE;
          3'b100:  op = BLT;
          3'b110:  op = BLTU;
          3'b101:  op = BGE;
          3'b111:  op = BGEU;
          default: op = 0;
        endcase
      end

      7'b1101111: begin  // CONTROL_J
        op_type  = TYPE_J;
        op_class = CONTROL;
        op       = JAL;
        imm20    = {inst[31], inst[19:12], inst[20], inst[30:21]};
      end

      7'b1100111: begin  // CONTROL_I
        op_type  = TYPE_I;
        op_class = CONTROL;
        op       = JALR;
      end

      7'b0010111: begin  // AUIPC
        op_type  = TYPE_U;
        op_class = OTHER;
        op       = AUIPC;
      end

      7'b0110111: begin  // LUI
        op_type  = TYPE_U;
        op_class = OTHER;
        op       = LUI;
      end

      7'b1110011: begin  // EBREAK/ECALL
        op_type  = TYPE_I;
        op_class = OTHER;
        op       = EBREAK_ECALL;
      end

      default: begin
      end
    endcase
  end
endmodule
