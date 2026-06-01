module data (
    input  logic        clk,
    input  logic [ 4:0] rs1,
    input  logic [ 4:0] rs2,
    input  logic [ 4:0] rsd,
    input  logic [ 2:0] op_type,
    input  logic [ 1:0] op_class,
    input  logic [ 3:0] op,
    input  logic [11:0] imm12,
    input  logic [19:0] imm20,
    input  logic [31:0] in_pc,
    output logic [31:0] out_pc,
    output logic        ebreak_ecall
);
  logic        reg_write;
  logic        mem_write;

  logic [31:0] rd_data;
  logic [31:0] rs1_data;
  logic [31:0] rs2_data;
  logic [31:0] mem_in_word;
  logic [31:0] mem_addr;

  logic [31:0] data0;
  logic [31:0] data1;
  logic [31:0] data2;
  logic [31:0] res;

  logic [31:0] mem_out_word;
  logic [ 3:0] mem_mask;

  logic [31:0] aligned_lb;
  logic [31:0] aligned_lh;

  regs r (
      .clk      (clk),
      .reg_write(reg_write),
      .rs1      (rs1),
      .rs2      (rs2),
      .rd       (rsd),
      .rd_data  (rd_data),
      .rs1_data (rs1_data),
      .rs2_data (rs2_data)
  );

  mem m (
      .clk     (clk),
      .write   (mem_write),
      .in_word (mem_in_word),
      .addr    (mem_addr),
      .mask    (mem_mask),
      .out_word(mem_out_word)
  );

  always_comb begin
    data0 = 32'd0;
    data1 = 32'd0;
    data2 = 32'd0;

    case (op_type)
      TYPE_R: begin
        data0 = rs1_data;
        data1 = rs2_data;
      end
      TYPE_I: begin
        data0 = rs1_data;
        data1 = {{20{imm12[11]}}, imm12};
      end
      TYPE_U: begin
        data0 = {imm20, 12'd0};
      end
      TYPE_J: begin
        data0 = {{11{imm20[19]}}, imm20, 1'b0};
      end
      TYPE_S: begin
        data0 = rs1_data;
        data1 = {{20{imm12[11]}}, imm12};
        data2 = rs2_data;
      end
      TYPE_B: begin
        data0 = rs1_data;
        data1 = rs2_data;
        data2 = {{19{imm12[11]}}, imm12, 1'b0};
      end
      default: $finish;
    endcase
  end

  assign mem_addr    = data0 + data1;
  assign aligned_lb  = (mem_out_word >> (mem_addr[1:0] * 8)) & 32'hFF;
  assign aligned_lh  = (mem_out_word >> (mem_addr[1] * 16)) & 32'hFFFF;
  assign rd_data     = res;
  assign mem_in_word = res;

  always_comb begin
    res          = 32'd0;
    reg_write    = 1'b0;
    mem_write    = 1'b0;
    mem_mask     = 4'b1111;
    out_pc       = in_pc + 32'd4;
    ebreak_ecall = 0;

    case (op_class)
      ARITHMETIC: begin
        reg_write = 1'b1;
        case (op)
          ADD: res = data0 + data1;
          SUB: res = data0 - data1;
          AND: res = data0 & data1;
          OR: res = data0 | data1;
          XOR: res = data0 ^ data1;
          SLL: res = data0 << data1[4:0];
          SRL: res = data0 >> data1[4:0];
          SRA: res = $signed(data0) >>> data1[4:0];
          SLTU: res = (data0 < data1) ? 32'd1 : 32'd0;
          SLT: res = ($signed(data0) < $signed(data1)) ? 32'd1 : 32'd0;
          default: $finish;
        endcase
      end
      MEMORY: begin
        case (op)
          LB: begin
            res       = {{24{aligned_lb[7]}}, aligned_lb[7:0]};
            reg_write = 1'b1;
          end
          LBU: begin
            res       = {24'd0, aligned_lb[7:0]};
            reg_write = 1'b1;
          end
          LH: begin
            res       = {{16{aligned_lh[15]}}, aligned_lh[15:0]};
            reg_write = 1'b1;
          end
          LHU: begin
            res       = {16'd0, aligned_lh[15:0]};
            reg_write = 1'b1;
          end
          LW: begin
            res       = mem_out_word;
            reg_write = 1'b1;
          end
          SB: begin
            mem_write = 1'b1;
            mem_mask  = 4'b0001 << mem_addr[1:0];
            res       = data2 << (mem_addr[1:0] * 8);
          end
          SH: begin
            mem_write = 1'b1;
            mem_mask  = 4'b0011 << (mem_addr[1] * 2);
            res       = data2 << (mem_addr[1] * 16);
          end
          SW: begin
            mem_write = 1'b1;
            mem_mask  = 4'b1111;
            res       = data2;
          end
          default: $finish;
        endcase
      end
      CONTROL: begin
        case (op)
          BEQ: if (data0 == data1) out_pc = in_pc + data2;
          BNE: if (data0 != data1) out_pc = in_pc + data2;
          BLT: if ($signed(data0) < $signed(data1)) out_pc = in_pc + data2;
          BLTU: if (data0 < data1) out_pc = in_pc + data2;
          BGE: if ($signed(data0) >= $signed(data1)) out_pc = in_pc + data2;
          BGEU: if (data0 >= data1) out_pc = in_pc + data2;
          JAL: begin
            res = in_pc + 32'd4;
            reg_write = 1'b1;
            out_pc = in_pc + data0;
          end
          JALR: begin
            res = in_pc + 4;
            reg_write = 1'b1;
            out_pc = data0 + data1;
          end
          default: $finish;
        endcase
      end
      OTHER: begin
        case (op)
          AUIPC: begin
            res = in_pc + data0;
            reg_write = 1'b1;
          end
          LUI: begin
            res = data0;
            reg_write = 1'b1;
          end
          EBREAK_ECALL: begin  // For now just treat it as stop
            ebreak_ecall = 1'b1;
          end
          default: $finish;
        endcase
      end
      default: $finish;
    endcase
  end
endmodule
